//! Whole-task functions: one call gives the complete answer of a common task as one record.

use crate::network::{Limit, NOT_NEGATIVE, POSITIVE, all_finite, check_all, result_ok, warning};
use crate::{
    Error, Measured, Series, Uncertain, UncertainError, divider_best_pair, e_series_above,
    led_resistor, parallel, power_from_current, propagate, voltage_divider, wire_resistance,
};

/// The answer of [`led_resistor_from_e_series`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct LedResistorChoice {
    /// The exact resistor (ohm) for the wanted current.
    pub exact_ohm: f64,
    /// The selected series value (ohm): the smallest value that is at least `exact_ohm`.
    pub resistor_ohm: f64,
    /// The current (ampere) with the selected resistor.
    pub real_current_a: f64,
    /// The heat (watt) in the resistor at the real current.
    pub resistor_power_w: f64,
    /// The power (watt) of all LEDs together.
    pub led_power_w: f64,
    /// The power (watt) from the supply.
    pub supply_power_w: f64,
    /// The LED power over the supply power.
    pub efficiency: f64,
}

/// The answer of [`divider_from_e_series`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct DividerChoice {
    /// The resistor (ohm) from the input to the output.
    pub r_top: f64,
    /// The resistor (ohm) from the output to ground.
    pub r_bottom: f64,
    /// The output voltage (volt) of the selected pair, without a load.
    pub real_v_out: f64,
    /// The error of `real_v_out` in percent of the wanted output: `100 (real_v_out / v_out - 1)`.
    pub error_percent: f64,
    /// The current (ampere) through both resistors: `v_in / (r_top + r_bottom)`.
    pub current_a: f64,
    /// The heat (watt) in `r_top`.
    pub power_top_w: f64,
    /// The heat (watt) in `r_bottom`.
    pub power_bottom_w: f64,
    /// The resistance (ohm) that a load sees: `r_top` in parallel with `r_bottom`.
    pub source_resistance_ohm: f64,
}

/// The circuit of [`wire_voltage_drop`].
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WireCircuit {
    /// Direct current, or one phase with a resistive load: go and return conductor.
    TwoWire,
    /// Balanced three phases, resistive load, `v_supply` between the lines.
    ThreePhase,
}

impl WireCircuit {
    fn k(self) -> f64 {
        match self {
            Self::TwoWire => 2.0,
            Self::ThreePhase => libm::sqrt(3.0),
        }
    }
    fn loss_factor(self) -> f64 {
        match self {
            Self::TwoWire => 2.0,
            Self::ThreePhase => 3.0,
        }
    }
}

/// The answer of [`wire_voltage_drop`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct WireVoltageDrop {
    /// The resistance (ohm) of one conductor.
    pub resistance_ohm: f64,
    /// The voltage drop (volt): `k I R`, with `k` = 2 or the square root of 3.
    pub drop_v: f64,
    /// The drop in percent of `v_supply`.
    pub drop_percent: f64,
    /// The voltage (volt) at the load: `v_supply` less the drop.
    pub load_voltage_v: f64,
    /// The loss (watt) in the conductors: `2 I^2 R` or `3 I^2 R`.
    pub loss_w: f64,
}

/// The resistor for LEDs in series, taken from an E series, and the real operating point.
///
/// Units: volt, volt, ampere, count. With `v_total = leds_in_series * v_forward`, the exact value is
/// `led_resistor(v_supply, v_total, current_a)`; the resistor is the smallest value of `series` that is at
/// least the exact value (so the real current is not above the wanted one; a series value within 1e-12 of the
/// exact value is taken). Valid range: as [`led_resistor`]; `leds_in_series` 1 to 1000; `v_total` below
/// `v_supply`.
///
/// Take a resistor with a power rating of at least two times `resistor_power_w`; this is a habit, not a number
/// from a source. There is no `_u` form, because the selected value is a step. For the current with the selected
/// resistor and its tolerance, use `ohms_law_current_u` with `tolerance`.
///
/// # Errors
/// `Error::Invalid` naming the argument. `v_forward` (one LED) or `leds_in_series` when the supply voltage is
/// too low.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, led_resistor_from_e_series};
/// let c = led_resistor_from_e_series(12.0, 3.2, 0.02, 1, Series::E12).unwrap();
/// assert_eq!(c.resistor_ohm, 470.0);
/// assert!((c.real_current_a - 0.0187234042553).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/whole_task.md#led_resistor_from_e_series`.
/// <!-- bib:end -->
pub fn led_resistor_from_e_series(
    v_supply: f64,
    v_forward: f64,
    current_a: f64,
    leds_in_series: u32,
    series: Series,
) -> Result<LedResistorChoice, Error> {
    if !(1..=1000).contains(&leds_in_series) {
        return Err(Error::invalid("leds_in_series", "must be from 1 to 1000"));
    }
    check_all(
        &[v_supply, v_forward, current_a],
        &["v_supply", "v_forward", "current_a"],
        &[(f64::NEG_INFINITY, false), NOT_NEGATIVE, POSITIVE],
    )?;
    let v_total = f64::from(leds_in_series) * v_forward;
    if v_total.partial_cmp(&v_supply) != Some(core::cmp::Ordering::Less) {
        return Err(if leds_in_series == 1 {
            Error::invalid(
                "v_forward",
                "is not below v_supply: the supply voltage is too low",
            )
        } else {
            Error::invalid(
                "leds_in_series",
                "gives a total forward voltage not below v_supply: the supply voltage is too low",
            )
        });
    }
    let exact_ohm = led_resistor(v_supply, v_total, current_a)?;
    let resistor_ohm = e_series_above(exact_ohm * (1.0 - 1e-12), series)?; // exact-ok: tolerance for a series value, not a source number
    let drop = v_supply - v_total;
    let real_current_a = result_ok(drop / resistor_ohm)?;
    let resistor_power_w = result_ok(drop * real_current_a)?;
    let led_power_w = result_ok(v_total * real_current_a)?;
    let supply_power_w = result_ok(v_supply * real_current_a)?;
    let efficiency = result_ok(v_total / v_supply)?;
    Ok(LedResistorChoice {
        exact_ohm,
        resistor_ohm,
        real_current_a,
        resistor_power_w,
        led_power_w,
        supply_power_w,
        efficiency,
    })
}

/// The two resistors of a voltage divider, taken from an E series, and the real result.
///
/// Units: volt, volt, series, ohm, ohm. Valid range: `v_in` above 0; `v_out` above 0 and below `v_in`;
/// `0 < total_min <= total_max <= 1e15`, all finite. [`divider_best_pair`] with the ratio `v_out / v_in`
/// selects `r_top` (input to output) and `r_bottom` (output to ground) so that the sum is in the range.
/// The fields are: `real_v_out` ([`voltage_divider`]), `error_percent = 100 (real_v_out / v_out - 1)`,
/// `current_a = v_in / (r_top + r_bottom)`, `power_top_w` and `power_bottom_w` ([`power_from_current`]) and
/// `source_resistance_ohm = r_top r_bottom / (r_top + r_bottom)` ([`parallel`]): the resistance that a load sees.
///
/// The result is without a load. A load of ten times `source_resistance_ohm` lowers the output by about 9 %;
/// use `voltage_divider_loaded` for the exact value. A divider is not a power supply.
///
/// There is no `_u` form, because the selected pair is a step function of the ratio. For a measured input use
/// `voltage_divider_u` with the selected resistors and the standard deviation of their tolerance (`tolerance`).
///
/// # Errors
/// `Error::Invalid` naming the argument. `total_min` when no pair has a total in the range, as in
/// [`divider_best_pair`].
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, divider_from_e_series};
/// let d = divider_from_e_series(12.0, 5.0, Series::E12, 10_000.0, 50_000.0).unwrap();
/// assert_eq!((d.r_top, d.r_bottom), (6800.0, 4700.0));
/// assert!((d.real_v_out - 4.904_347_826_09).abs() < 1e-9);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/whole_task.md#divider_from_e_series`.
/// <!-- bib:end -->
pub fn divider_from_e_series(
    v_in: f64,
    v_out: f64,
    series: Series,
    total_min: f64,
    total_max: f64,
) -> Result<DividerChoice, Error> {
    if !(v_in.is_finite() && v_in > 0.0) {
        return Err(Error::invalid("v_in", "must be finite and above 0"));
    }
    if !(v_out.is_finite() && v_out > 0.0 && v_out < v_in) {
        return Err(Error::invalid(
            "v_out",
            "must be finite, above 0 and below v_in",
        ));
    }
    let (r_top, r_bottom) = divider_best_pair(v_out / v_in, series, total_min, total_max)?;
    let real_v_out = voltage_divider(v_in, r_top, r_bottom)?;
    let current_a = result_ok(v_in / (r_top + r_bottom))?;
    Ok(DividerChoice {
        r_top,
        r_bottom,
        real_v_out,
        error_percent: result_ok(100.0 * (real_v_out / v_out - 1.0))?,
        current_a,
        power_top_w: power_from_current(current_a, r_top)?,
        power_bottom_w: power_from_current(current_a, r_bottom)?,
        source_resistance_ohm: parallel(&[r_top, r_bottom])?,
    })
}

const WIRE: [&str; 5] = [
    "current_a",
    "length_m",
    "area_mm2",
    "resistivity_ohm_m",
    "v_supply",
];
const WIRE_L: [Limit; 5] = [NOT_NEGATIVE, NOT_NEGATIVE, POSITIVE, POSITIVE, POSITIVE];

fn wire_out(v: &[f64; 5], circuit: WireCircuit) -> Result<[f64; 5], Error> {
    let [cur, len, area_mm2, rho, vsup] = *v;
    let res = wire_resistance(len, area_mm2 * 1e-6, rho)?; // exact-ok: mm2 to m2 unit factor
    let drop = circuit.k() * cur * res;
    if !drop.is_finite() || drop >= vsup {
        return Err(Error::invalid(
            "length_m",
            "gives area_mm2 voltage drop that is not less than v_supply",
        ));
    }
    let out = [
        res,
        drop,
        100.0 * drop / vsup,
        vsup - drop,
        circuit.loss_factor() * cur * cur * res,
    ];
    for x in out {
        result_ok(x)?;
    }
    Ok(out)
}

fn wire_jac(v: &[f64; 5], circuit: WireCircuit) -> [[f64; 5]; 5] {
    let [cur, len, area_mm2, rho, vsup] = *v;
    let kk = circuit.k();
    let mm = circuit.loss_factor();
    let area = area_mm2 * 1e-6; // exact-ok: mm2 to m2 unit factor
    let res = rho * len / area;
    let dr = [0.0, rho / area * 1.0, -res / area_mm2, len / area, 0.0];
    let mut dd = [0.0; 5];
    let mut dl = [0.0; 5];
    for ((d, l), r) in dd
        .iter_mut()
        .zip(dl.iter_mut())
        .zip(dr.iter())
        .skip(1)
        .take(3)
    {
        *d = kk * cur * r;
        *l = mm * cur * cur * r;
    }
    dd[0] = kk * res;
    dl[0] = 2.0 * mm * cur * res;
    let drop = kk * cur * res;
    let mut dp = [0.0; 5];
    for (p, d) in dp.iter_mut().zip(dd.iter()).take(4) {
        *p = 100.0 * d / vsup;
    }
    dp[4] = -100.0 * drop / (vsup * vsup);
    let mut dv = [0.0; 5];
    for (v, d) in dv.iter_mut().zip(dd.iter()).take(4) {
        *v = -d;
    }
    dv[4] = 1.0;
    [dr, dd, dp, dv, dl]
}

/// The voltage drop, load voltage and loss of a copper or other wire.
///
/// `length_m` is one way. Units: ampere, metre, square millimetre, ohm metre, volt. Valid range: `current_a`
/// and `length_m` 0 or more; `area_mm2`, `resistivity_ohm_m` and `v_supply` above 0, all finite. The
/// library has no resistivity: the caller gives it for the metal and the temperature. The resistance is
/// `wire_resistance` with `area_mm2 * 1e-6`; the drop is `k I R`, with `k` = 2 ([`WireCircuit::TwoWire`]) or the
/// square root of 3 ([`WireCircuit::ThreePhase`]); the loss is `2 I^2 R` or `3 I^2 R`.
///
/// There is no reactance and no temperature rise. For a gauge number use `awg_area_mm2`. This is no check of
/// the permitted current of a cable.
///
/// # Errors
/// `Error::Invalid` naming the argument, or `length_m` when the drop is not less than `v_supply`.
///
/// # Examples
/// ```
/// use ricemath_circuits::{WireCircuit, wire_voltage_drop};
/// let w = wire_voltage_drop(10.0, 25.0, 2.5, 1.7e-8, 230.0, WireCircuit::TwoWire).unwrap();
/// assert!((w.drop_v - 3.4).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/whole_task.md#wire_voltage_drop`.
/// <!-- bib:end -->
pub fn wire_voltage_drop(
    current_a: f64,
    length_m: f64,
    area_mm2: f64,
    resistivity_ohm_m: f64,
    v_supply: f64,
    circuit: WireCircuit,
) -> Result<WireVoltageDrop, Error> {
    let v = [current_a, length_m, area_mm2, resistivity_ohm_m, v_supply];
    check_all(&v, &WIRE, &WIRE_L)?;
    Ok(to_wire(wire_out(&v, circuit)?))
}

fn to_wire(o: [f64; 5]) -> WireVoltageDrop {
    WireVoltageDrop {
        resistance_ohm: o[0],
        drop_v: o[1],
        drop_percent: o[2],
        load_voltage_v: o[3],
        loss_w: o[4],
    }
}

/// [`wire_voltage_drop`] for measured inputs: the five results in the order of [`WireVoltageDrop`]. The
/// derivatives are exact. The circuit is not measured.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, WireCircuit, wire_voltage_drop_u};
/// let e = Measured::exact;
/// let r = wire_voltage_drop_u(e(10.0), e(25.0), e(2.5), e(1.7e-8), e(230.0), WireCircuit::TwoWire).unwrap();
/// assert_eq!(r[1].std_dev, 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `wire_voltage_drop`.
/// <!-- bib:end -->
pub fn wire_voltage_drop_u(
    current_a: Measured<f64>,
    length_m: Measured<f64>,
    area_mm2: Measured<f64>,
    resistivity_ohm_m: Measured<f64>,
    v_supply: Measured<f64>,
    circuit: WireCircuit,
) -> Result<[Uncertain<f64>; 5], UncertainError> {
    let m = [current_a, length_m, area_mm2, resistivity_ohm_m, v_supply];
    let values = m.map(|x| x.value());
    let std_devs = m.map(|x| x.std_dev());
    propagate::check(&std_devs, None, &WIRE)?;
    check_all(&values, &WIRE, &WIRE_L)?;
    let out = wire_out(&values, circuit)?;
    let jac = wire_jac(&values, circuit);
    for row in &jac {
        all_finite(row)?;
    }
    let warn = warning(&values, &std_devs, &WIRE, &WIRE_L);
    let mut outputs = [Uncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: warn,
    }; 5];
    for ((o, val), row) in outputs.iter_mut().zip(out.iter()).zip(jac.iter()) {
        o.value = *val;
        o.std_dev = propagate::std_dev(row, &std_devs, None)?;
    }
    Ok(outputs)
}

#[rustfmt::skip]
#[path = "generated/whole_task.rs"]
mod forms;
pub use forms::*;
