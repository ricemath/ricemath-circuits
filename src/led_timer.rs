//! LED resistor, 555 timer, operational amplifier, decibel, converter and battery formulas.
// The core functions share one signature (`&[f64; N]`), also for N = 1.

#![expect(
    clippy::trivially_copy_pass_by_ref,
    reason = "one-output callbacks must match the shared propagation signature taking a reference to an array"
)]

use crate::network::{
    Limit, NOT_NEGATIVE, POSITIVE, PropagatedSet, all_finite, check_all, one, result_ok, warning,
};
use crate::series::nearest_e_series;
use crate::{Error, Measured, Propagated, Series, Uncertain, UncertainError, propagate};
use core::f64::consts::{LN_2, LN_10};

/// Makes the plain function (with the given docs) and the `_u` and `_propagate` forms of a function with one output.
macro_rules! single {
    ($plain:ident, $u:ident, $p:ident, $core:ident, $grad:ident, $n:literal,
     [$($arg:ident),+], $names:ident, $limits:ident, [$($ex:literal),+]) => {
        #[doc = concat!("[`", stringify!($plain), "`] for measured inputs, in the same order. The gradient is exact.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, ", stringify!($u), "};\nlet r = ", stringify!($u), "(", $(concat!("Measured::exact(", $ex, "),")),+, ").unwrap();\nassert!(r.value.is_finite() && r.std_dev == 0.0);\n```")]
        pub fn $u($($arg: Measured<f64>),+) -> Result<Uncertain<f64>, UncertainError> {
            $p(&[$($arg.value()),+], &[$($arg.std_dev()),+], None).map(|p| p.output)
        }

        #[doc = concat!("[`", stringify!($plain), "`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::", stringify!($p), "(&[", $($ex, ","),+, "], &[0.0; ", $n, "], None).unwrap();\nassert!(p.gradient.iter().all(|g| g.is_finite()));\n```")]
        pub fn $p(
            values: &[f64; $n],
            std_devs: &[f64; $n],
            correlation: Option<&[[f64; $n]; $n]>,
        ) -> Result<Propagated<f64, $n>, UncertainError> {
            one($core, $grad, &$names, &$limits, values, std_devs, correlation)
        }
    };
}

const FINITE: Limit = (f64::NEG_INFINITY, false);

// ---- LED resistor -------------------------------------------------------------------------------------------

const LED: [&str; 3] = ["v_supply", "v_forward", "current_a"];
const LED_L: [Limit; 3] = [FINITE, NOT_NEGATIVE, POSITIVE];

fn led_drop(v: &[f64; 3]) -> Result<f64, Error> {
    if v[0] > v[1] {
        Ok(v[0] - v[1])
    } else {
        Err(Error::invalid("v_supply", "must be above v_forward"))
    }
}
fn led_core(v: &[f64; 3]) -> Result<f64, Error> {
    let [_, _, x2] = *v;
    result_ok(led_drop(v)? / x2)
}
fn led_grad(v: &[f64; 3]) -> [f64; 3] {
    let [x0, x1, x2] = *v;
    let r = (x0 - x1) / x2;
    [1.0 / x2, -1.0 / x2, -r / x2]
}
fn ledp_core(v: &[f64; 3]) -> Result<f64, Error> {
    let [_, _, x2] = *v;
    result_ok(led_drop(v)? * x2)
}
fn ledp_grad(v: &[f64; 3]) -> [f64; 3] {
    let [x0, x1, x2] = *v;
    [x2, -x2, x0 - x1]
}

/// The series resistor `(v_supply - v_forward) / current_a` (ohm) of an LED.
///
/// Units: volt, volt, ampere. Valid range: all finite; `v_forward` not negative; `current_a` above 0;
/// `v_supply` above `v_forward`. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let r = ricemath_circuits::led_resistor(5.0, 2.0, 0.02).unwrap();
/// assert!((r - 150.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#led_resistor`.
/// <!-- bib:end -->
pub fn led_resistor(v_supply: f64, v_forward: f64, current_a: f64) -> Result<f64, Error> {
    check_all(&[v_supply, v_forward, current_a], &LED, &LED_L)?;
    led_core(&[v_supply, v_forward, current_a])
}

single!(
    led_resistor,
    led_resistor_u,
    led_resistor_propagate,
    led_core,
    led_grad,
    3,
    [v_supply, v_forward, current_a],
    LED,
    LED_L,
    ["5.0", "2.0", "0.02"]
);

/// The power `(v_supply - v_forward) * current_a` (watt) that the LED resistor turns into heat.
///
/// Units and valid range: as [`led_resistor`].
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let p = ricemath_circuits::led_resistor_power_w(5.0, 2.0, 0.02).unwrap();
/// assert!((p - 0.06).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#led_resistor_power_w`.
/// <!-- bib:end -->
pub fn led_resistor_power_w(v_supply: f64, v_forward: f64, current_a: f64) -> Result<f64, Error> {
    check_all(&[v_supply, v_forward, current_a], &LED, &LED_L)?;
    ledp_core(&[v_supply, v_forward, current_a])
}

single!(
    led_resistor_power_w,
    led_resistor_power_w_u,
    led_resistor_power_w_propagate,
    ledp_core,
    ledp_grad,
    3,
    [v_supply, v_forward, current_a],
    LED,
    LED_L,
    ["5.0", "2.0", "0.02"]
);

// ---- 555 timer ----------------------------------------------------------------------------------------------

/// The times of a 555 timer in astable mode.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Astable555 {
    /// Time of the high output (second): `ln 2 (ra + rb) c`.
    pub time_high_s: f64,
    /// Time of the low output (second): `ln 2 rb c`.
    pub time_low_s: f64,
    /// The period (second): the sum of the two times.
    pub period_s: f64,
    /// The frequency (hertz): one over the period.
    pub frequency_hz: f64,
    /// The duty: time high over the period, above 1/2.
    pub duty: f64,
}

const AST: [&str; 3] = ["ra", "rb", "c"];
const AST_L: [Limit; 3] = [POSITIVE, POSITIVE, POSITIVE];

fn ast_out(v: &[f64; 3]) -> [f64; 5] {
    let [ra, rb, c] = *v;
    let high = LN_2 * (ra + rb) * c;
    let low = LN_2 * rb * c;
    let period = high + low;
    [high, low, period, 1.0 / period, high / period]
}

fn ast_jac(v: &[f64; 3]) -> [[f64; 3]; 5] {
    let [ra, rb, c] = *v;
    let t = ra + 2.0 * rb;
    let period = LN_2 * t * c;
    let dp = [LN_2 * c, 2.0 * LN_2 * c, LN_2 * t];
    let [dp0, dp1, dp2] = dp;
    let dd = [rb / (t * t), -ra / (t * t), 0.0];
    [
        [LN_2 * c, LN_2 * c, LN_2 * (ra + rb)],
        [0.0, LN_2 * c, LN_2 * rb],
        dp,
        [
            -dp0 / (period * period),
            -dp1 / (period * period),
            -dp2 / (period * period),
        ],
        dd,
    ]
}

fn ast_checked(
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<PropagatedSet<5, 3>, UncertainError> {
    propagate::check(std_devs, correlation, &AST)?;
    check_all(values, &AST, &AST_L)?;
    let out = ast_out(values);
    for x in out {
        result_ok(x)?;
    }
    let jac = ast_jac(values);
    for row in &jac {
        all_finite(row)?;
    }
    let warn = warning(values, std_devs, &AST, &AST_L);
    let mut outputs = [Uncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: warn,
    }; 5];
    for ((output, value), row) in outputs.iter_mut().zip(out).zip(&jac) {
        output.value = value;
        output.std_dev = propagate::std_dev(row, std_devs, correlation)?;
    }
    Ok(PropagatedSet {
        outputs,
        jacobian: jac,
    })
}

fn to_astable(o: [f64; 5]) -> Astable555 {
    let [time_high_s, time_low_s, period_s, frequency_hz, duty] = o;
    Astable555 {
        time_high_s,
        time_low_s,
        period_s,
        frequency_hz,
        duty,
    }
}

/// The times, frequency and duty of a 555 timer in astable mode. The factor is `ln 2`.
///
/// Units: ohm, ohm, farad. Valid range: `ra`, `rb` and `c` finite and above 0. The results must be finite.
/// The duty is always above 1/2.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let t = ricemath_circuits::timer_555_astable(1000.0, 10_000.0, 1e-6).unwrap();
/// assert!((t.period_s - 0.021 * core::f64::consts::LN_2).abs() < 1e-15);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Texas Instruments (2026), xx555 Precision Timers, data sheet SLFS022K, section 6.3.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#timer_555_astable`.
/// <!-- bib:end -->
pub fn timer_555_astable(ra: f64, rb: f64, c: f64) -> Result<Astable555, Error> {
    check_all(&[ra, rb, c], &AST, &AST_L)?;
    let out = ast_out(&[ra, rb, c]);
    for x in out {
        result_ok(x)?;
    }
    Ok(to_astable(out))
}

/// [`timer_555_astable`] for measured inputs: the five results in the order of [`Astable555`].
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, timer_555_astable_u};
/// let r = timer_555_astable_u(Measured::exact(1e3), Measured::exact(1e4), Measured::exact(1e-6)).unwrap();
/// assert_eq!(r[0].std_dev, 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `timer_555_astable`.
/// <!-- bib:end -->
pub fn timer_555_astable_u(
    ra: Measured<f64>,
    rb: Measured<f64>,
    c: Measured<f64>,
) -> Result<[Uncertain<f64>; 5], UncertainError> {
    timer_555_astable_propagate(
        &[ra.value(), rb.value(), c.value()],
        &[ra.std_dev(), rb.std_dev(), c.std_dev()],
        None,
    )
    .map(|p| p.outputs)
}

/// [`timer_555_astable`] with standard deviations, an optional correlation matrix and the Jacobian.
///
/// # Errors
/// As the `_u` form, and `BadCorrelation`.
///
/// # Examples
/// ```
/// let p = ricemath_circuits::timer_555_astable_propagate(&[1e3, 1e4, 1e-6], &[0.0; 3], None).unwrap();
/// assert!(p.jacobian[4][2] == 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `timer_555_astable`.
/// <!-- bib:end -->
pub fn timer_555_astable_propagate(
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<PropagatedSet<5, 3>, UncertainError> {
    ast_checked(values, std_devs, correlation)
}

const MONO: [&str; 2] = ["r", "c"];
const MONO_L: [Limit; 2] = [POSITIVE, POSITIVE];

fn mono_core(v: &[f64; 2]) -> Result<f64, Error> {
    let [x0, x1] = *v;
    result_ok(libm::log(3.0) * x0 * x1)
}
fn mono_grad(v: &[f64; 2]) -> [f64; 2] {
    let [x0, x1] = *v;
    [libm::log(3.0) * x1, libm::log(3.0) * x0]
}

/// The pulse width `ln 3 r c` (second) of a 555 timer in monostable mode.
///
/// Units: ohm, farad. Valid range: `r` and `c` finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// let t = ricemath_circuits::timer_555_monostable(10_000.0, 1e-6).unwrap();
/// assert!((t - 0.010_986_122_886_681_098).abs() < 1e-15);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Texas Instruments (2026), xx555 Precision Timers, data sheet SLFS022K, section 6.3.1. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#timer_555_monostable`.
/// <!-- bib:end -->
pub fn timer_555_monostable(r: f64, c: f64) -> Result<f64, Error> {
    check_all(&[r, c], &MONO, &MONO_L)?;
    mono_core(&[r, c])
}

single!(
    timer_555_monostable,
    timer_555_monostable_u,
    timer_555_monostable_propagate,
    mono_core,
    mono_grad,
    2,
    [r, c],
    MONO,
    MONO_L,
    ["1e4", "1e-6"]
);

/// Standard values `(ra, rb)` of a 555 astable timer for a frequency and a duty above 1/2.
///
/// The ideal values are `rb = (1 - duty) / (ln 2 f c)` and `ra = (2 duty - 1) / (ln 2 f c)`. Each is replaced by
/// the nearest value (by ratio) of `series`. The result is a step function of the input, so there is no `_u` form.
///
/// Units: hertz, none, series, farad. Valid range: `frequency_hz` and `c` finite and above 0; `duty` above 1/2 and
/// below 1; each ideal value from 1e-12 to 1e15 ohm.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, timer_555_parts};
/// let (ra, rb) = timer_555_parts(1000.0, 0.6, Series::E12, 1e-7).unwrap();
/// assert!(ra > 0.0 && rb > 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Texas Instruments (2026), xx555 Precision Timers, data sheet SLFS022K, section 6.3.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/led_timer.md#timer_555_parts`.
/// <!-- bib:end -->
pub fn timer_555_parts(
    frequency_hz: f64,
    duty: f64,
    series: Series,
    c: f64,
) -> Result<(f64, f64), Error> {
    if !(frequency_hz.is_finite() && frequency_hz > 0.0) {
        return Err(Error::invalid("frequency_hz", "must be finite and above 0"));
    }
    if !(duty.is_finite() && duty > 0.5 && duty < 1.0) {
        return Err(Error::invalid("duty", "must be above 1/2 and below 1"));
    }
    if !(c.is_finite() && c > 0.0) {
        return Err(Error::invalid("c", "must be finite and above 0"));
    }
    let unit = 1.0 / (LN_2 * frequency_hz * c);
    let ra = nearest_e_series((2.0 * duty - 1.0) * unit, series)
        .map_err(|_| Error::invalid("frequency_hz", "gives a resistor outside 1e-12 to 1e15"))?;
    let rb = nearest_e_series((1.0 - duty) * unit, series)
        .map_err(|_| Error::invalid("duty", "gives a resistor outside 1e-12 to 1e15"))?;
    Ok((ra, rb))
}

// ---- Operational amplifier ----------------------------------------------------------------------------------

const INV: [&str; 2] = ["r_f", "r_in"];
const INV_L: [Limit; 2] = [NOT_NEGATIVE, POSITIVE];

fn inv_core(v: &[f64; 2]) -> Result<f64, Error> {
    let [x0, x1] = *v;
    result_ok(-x0 / x1)
}
fn inv_grad(v: &[f64; 2]) -> [f64; 2] {
    let [x0, x1] = *v;
    [-1.0 / x1, x0 / (x1 * x1)]
}
fn non_core(v: &[f64; 2]) -> Result<f64, Error> {
    let [x0, x1] = *v;
    result_ok(1.0 + x0 / x1)
}
fn non_grad(v: &[f64; 2]) -> [f64; 2] {
    let [x0, x1] = *v;
    [1.0 / x1, -x0 / (x1 * x1)]
}
const NON: [&str; 2] = ["r_f", "r_g"];

/// The gain `-r_f / r_in` of an inverting amplifier (no unit).
///
/// Units: ohm, ohm. Valid range: `r_f` finite and not negative; `r_in` finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::opamp_gain_inverting(10_000.0, 1000.0).unwrap(), -10.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#opamp_gain_inverting`.
/// <!-- bib:end -->
pub fn opamp_gain_inverting(r_f: f64, r_in: f64) -> Result<f64, Error> {
    check_all(&[r_f, r_in], &INV, &INV_L)?;
    inv_core(&[r_f, r_in])
}

single!(
    opamp_gain_inverting,
    opamp_gain_inverting_u,
    opamp_gain_inverting_propagate,
    inv_core,
    inv_grad,
    2,
    [r_f, r_in],
    INV,
    INV_L,
    ["1e4", "1e3"]
);

/// The gain `1 + r_f / r_g` of a non-inverting amplifier (no unit).
///
/// Units: ohm, ohm. Valid range: `r_f` finite and not negative; `r_g` finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::opamp_gain_noninverting(9000.0, 1000.0).unwrap(), 10.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#opamp_gain_noninverting`.
/// <!-- bib:end -->
pub fn opamp_gain_noninverting(r_f: f64, r_g: f64) -> Result<f64, Error> {
    check_all(&[r_f, r_g], &NON, &INV_L)?;
    non_core(&[r_f, r_g])
}

single!(
    opamp_gain_noninverting,
    opamp_gain_noninverting_u,
    opamp_gain_noninverting_propagate,
    non_core,
    non_grad,
    2,
    [r_f, r_g],
    NON,
    INV_L,
    ["9e3", "1e3"]
);

const DIFF: [&str; 3] = ["gain", "v_plus", "v_minus"];
const DIFF_L: [Limit; 3] = [FINITE, FINITE, FINITE];

fn diff_core(v: &[f64; 3]) -> Result<f64, Error> {
    let [x0, x1, x2] = *v;
    result_ok(x0 * (x1 - x2))
}
fn diff_grad(v: &[f64; 3]) -> [f64; 3] {
    let [x0, x1, x2] = *v;
    [x1 - x2, x0, -x0]
}

/// The output voltage `gain * (v_plus - v_minus)` (volt) of an amplifier for the voltage between its inputs.
///
/// Units: none, volt, volt. Valid range: all finite. The result must be finite. The function does not clip
/// the result to the supply.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::opamp_output_difference(10.0, 0.5, 0.25).unwrap(), 2.5);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#opamp_output_difference`.
/// <!-- bib:end -->
pub fn opamp_output_difference(gain: f64, v_plus: f64, v_minus: f64) -> Result<f64, Error> {
    check_all(&[gain, v_plus, v_minus], &DIFF, &DIFF_L)?;
    diff_core(&[gain, v_plus, v_minus])
}

single!(
    opamp_output_difference,
    opamp_output_difference_u,
    opamp_output_difference_propagate,
    diff_core,
    diff_grad,
    3,
    [gain, v_plus, v_minus],
    DIFF,
    DIFF_L,
    ["10.0", "0.3", "0.1"]
);

const BW: [&str; 2] = ["gain_bandwidth_hz", "noise_gain"];
const BW_L: [Limit; 2] = [POSITIVE, POSITIVE];

fn bw_core(v: &[f64; 2]) -> Result<f64, Error> {
    let [x0, x1] = *v;
    result_ok(x0 / x1)
}
fn bw_grad(v: &[f64; 2]) -> [f64; 2] {
    let [x0, x1] = *v;
    [1.0 / x1, -x0 / (x1 * x1)]
}

/// The bandwidth `gain_bandwidth_hz / noise_gain` (hertz) of a closed-loop amplifier.
///
/// Units: hertz, none. Valid range: both finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::opamp_bandwidth_hz(1e6, 10.0).unwrap(), 1e5);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#opamp_bandwidth_hz`.
/// <!-- bib:end -->
pub fn opamp_bandwidth_hz(gain_bandwidth_hz: f64, noise_gain: f64) -> Result<f64, Error> {
    check_all(&[gain_bandwidth_hz, noise_gain], &BW, &BW_L)?;
    bw_core(&[gain_bandwidth_hz, noise_gain])
}

single!(
    opamp_bandwidth_hz,
    opamp_bandwidth_hz_u,
    opamp_bandwidth_hz_propagate,
    bw_core,
    bw_grad,
    2,
    [gain_bandwidth_hz, noise_gain],
    BW,
    BW_L,
    ["1e6", "10.0"]
);

// ---- Decibel ------------------------------------------------------------------------------------------------

const RATIO: [&str; 1] = ["ratio"];
const RATIO_L: [Limit; 1] = [POSITIVE];
const WATT: [&str; 1] = ["watt"];
const DB: [&str; 1] = ["db"];
const DBM: [&str; 1] = ["dbm"];
const DB_L: [Limit; 1] = [FINITE];

fn dbp_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(10.0 * libm::log10(x0))
}
fn dbp_grad(v: &[f64; 1]) -> [f64; 1] {
    let [x0] = *v;
    [10.0 / (x0 * LN_10)]
}
fn dba_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(20.0 * libm::log10(x0))
}
fn dba_grad(v: &[f64; 1]) -> [f64; 1] {
    let [x0] = *v;
    [20.0 / (x0 * LN_10)]
}
fn prb_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(libm::pow(10.0, x0 / 10.0))
}
fn prb_grad(v: &[f64; 1]) -> [f64; 1] {
    let [x0] = *v;
    [libm::pow(10.0, x0 / 10.0) * LN_10 / 10.0]
}
fn arb_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(libm::pow(10.0, x0 / 20.0))
}
fn arb_grad(v: &[f64; 1]) -> [f64; 1] {
    let [x0] = *v;
    [libm::pow(10.0, x0 / 20.0) * LN_10 / 20.0]
}
fn dbm_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(10.0 * (libm::log10(x0) + 3.0))
}
fn wdb_core(v: &[f64; 1]) -> Result<f64, Error> {
    let [x0] = *v;
    result_ok(libm::pow(10.0, x0 / 10.0) / 1e3)
}
fn wdb_grad(v: &[f64; 1]) -> [f64; 1] {
    let [x0] = *v;
    [libm::pow(10.0, x0 / 10.0) * LN_10 / 10.0 / 1e3]
}

/// The level `10 log10(ratio)` (decibel) of a power ratio.
///
/// Valid range: `ratio` finite and above 0. A ratio of 1 gives 0 dB; the inverse is [`power_ratio_from_db`].
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::db_from_power_ratio(100.0).unwrap() - 20.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#db_from_power_ratio`.
/// <!-- bib:end -->
pub fn db_from_power_ratio(ratio: f64) -> Result<f64, Error> {
    check_all(&[ratio], &RATIO, &RATIO_L)?;
    dbp_core(&[ratio])
}

single!(
    db_from_power_ratio,
    db_from_power_ratio_u,
    db_from_power_ratio_propagate,
    dbp_core,
    dbp_grad,
    1,
    [ratio],
    RATIO,
    RATIO_L,
    ["100.0"]
);
/// The level `20 log10(ratio)` (decibel) of an amplitude (voltage or current) ratio.
///
/// Valid range: `ratio` finite and above 0. The inverse is [`amplitude_ratio_from_db`].
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::db_from_amplitude_ratio(10.0).unwrap() - 20.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#db_from_amplitude_ratio`.
/// <!-- bib:end -->
pub fn db_from_amplitude_ratio(ratio: f64) -> Result<f64, Error> {
    check_all(&[ratio], &RATIO, &RATIO_L)?;
    dba_core(&[ratio])
}

single!(
    db_from_amplitude_ratio,
    db_from_amplitude_ratio_u,
    db_from_amplitude_ratio_propagate,
    dba_core,
    dba_grad,
    1,
    [ratio],
    RATIO,
    RATIO_L,
    ["10.0"]
);
/// The power ratio `10^(db / 10)` of a level in decibel.
///
/// Valid range: `db` finite; the result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::power_ratio_from_db(20.0).unwrap() - 100.0).abs() < 1e-10);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#power_ratio_from_db`.
/// <!-- bib:end -->
pub fn power_ratio_from_db(db: f64) -> Result<f64, Error> {
    check_all(&[db], &DB, &DB_L)?;
    prb_core(&[db])
}

single!(
    power_ratio_from_db,
    power_ratio_from_db_u,
    power_ratio_from_db_propagate,
    prb_core,
    prb_grad,
    1,
    [db],
    DB,
    DB_L,
    ["20.0"]
);
/// The amplitude ratio `10^(db / 20)` of a level in decibel.
///
/// Valid range: `db` finite; the result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::amplitude_ratio_from_db(20.0).unwrap() - 10.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/led_timer.md#amplitude_ratio_from_db`.
/// <!-- bib:end -->
pub fn amplitude_ratio_from_db(db: f64) -> Result<f64, Error> {
    check_all(&[db], &DB, &DB_L)?;
    arb_core(&[db])
}

single!(
    amplitude_ratio_from_db,
    amplitude_ratio_from_db_u,
    amplitude_ratio_from_db_propagate,
    arb_core,
    arb_grad,
    1,
    [db],
    DB,
    DB_L,
    ["20.0"]
);
/// The level `10 log10(watt / 1 mW)` (dBm) of a power in watt.
///
/// Valid range: `watt` finite and above 0. One milliwatt is 0 dBm.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::dbm_from_watt(1.0).unwrap() - 30.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/led_timer.md#dbm_from_watt`.
/// <!-- bib:end -->
pub fn dbm_from_watt(watt: f64) -> Result<f64, Error> {
    check_all(&[watt], &WATT, &RATIO_L)?;
    dbm_core(&[watt])
}

single!(
    dbm_from_watt,
    dbm_from_watt_u,
    dbm_from_watt_propagate,
    dbm_core,
    dbp_grad,
    1,
    [watt],
    WATT,
    RATIO_L,
    ["1.0"]
);
/// The power `1 mW * 10^(dbm / 10)` (watt) of a level in dBm.
///
/// Valid range: `dbm` finite; the result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert!((ricemath_circuits::watt_from_dbm(30.0).unwrap() - 1.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications, section 1.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/led_timer.md#watt_from_dbm`.
/// <!-- bib:end -->
pub fn watt_from_dbm(dbm: f64) -> Result<f64, Error> {
    check_all(&[dbm], &DBM, &DB_L)?;
    wdb_core(&[dbm])
}

single!(
    watt_from_dbm,
    watt_from_dbm_u,
    watt_from_dbm_propagate,
    wdb_core,
    wdb_grad,
    1,
    [dbm],
    DBM,
    DB_L,
    ["30.0"]
);

// ---- Converter and battery ----------------------------------------------------------------------------------

const MAX_BITS: u32 = 24;

fn check_bits(bits: u32) -> Result<f64, Error> {
    if (1..=MAX_BITS).contains(&bits) {
        Ok(f64::from(1_u32 << bits))
    } else {
        Err(Error::invalid("bits", "must be from 1 to 24"))
    }
}

fn check_ref(v_ref: f64) -> Result<(), Error> {
    if v_ref.is_finite() && v_ref > 0.0 {
        Ok(())
    } else {
        Err(Error::invalid("v_ref", "must be finite and above 0"))
    }
}

/// The code of an analog-to-digital converter: `floor(v_in / v_ref * 2^bits)`, at most `2^bits - 1`.
///
/// Units: volt, volt, none. Valid range: `v_ref` finite and above 0; `v_in` finite from 0 to `v_ref`; `bits` from 1
/// to 24. The result is a step function of the input, so there is no `_u` form.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::adc_code(2.5, 5.0, 10).unwrap(), 512);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#adc_code`.
/// <!-- bib:end -->
pub fn adc_code(v_in: f64, v_ref: f64, bits: u32) -> Result<u32, Error> {
    let levels = check_bits(bits)?;
    check_ref(v_ref)?;
    if !(v_in.is_finite() && (0.0..=v_ref).contains(&v_in)) {
        return Err(Error::invalid("v_in", "must be finite, from 0 to v_ref"));
    }
    let code = libm::floor(v_in / v_ref * levels);
    let top = levels - 1.0;
    // `code` is an integer from 0 to 2^24: read it bit by bit, so no cast is needed.
    let mut rest = if code > top { top } else { code };
    let mut out: u32 = 0;
    for bit in (0..=24_u32).rev() {
        let weight = f64::from(1_u32 << bit);
        if rest >= weight {
            rest -= weight;
            out |= 1 << bit;
        }
    }
    Ok(out)
}

fn check_adc(code: u32, v_ref: f64, bits: u32) -> Result<f64, Error> {
    let levels = check_bits(bits)?;
    check_ref(v_ref)?;
    if f64::from(code) >= levels {
        return Err(Error::invalid("code", "must be below 2^bits"));
    }
    Ok(levels)
}

/// The voltage `code / 2^bits * v_ref` (volt) at the lower edge of a converter code.
///
/// Valid range: `v_ref` finite and above 0; `bits` from 1 to 24; `code` below `2^bits`.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::adc_voltage(512, 5.0, 10).unwrap(), 2.5);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#adc_voltage`.
/// <!-- bib:end -->
pub fn adc_voltage(code: u32, v_ref: f64, bits: u32) -> Result<f64, Error> {
    let levels = check_adc(code, v_ref, bits)?;
    result_ok(f64::from(code) / levels * v_ref)
}

/// [`adc_voltage`] for a measured reference voltage.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, adc_voltage_u};
/// let r = adc_voltage_u(512, Measured::new(5.0, 0.01).unwrap(), 10).unwrap();
/// assert!((r.std_dev - 0.005).abs() < 1e-15);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `adc_voltage`.
/// <!-- bib:end -->
pub fn adc_voltage_u(
    code: u32,
    v_ref: Measured<f64>,
    bits: u32,
) -> Result<Uncertain<f64>, UncertainError> {
    adc_voltage_propagate(code, bits, &[v_ref.value()], &[v_ref.std_dev()], None).map(|p| p.output)
}

/// [`adc_voltage`] with the standard deviation of `v_ref`, a correlation matrix (1 by 1) and the gradient.
///
/// # Errors
/// As the `_u` form, and `BadCorrelation`.
///
/// # Examples
/// ```
/// let p = ricemath_circuits::adc_voltage_propagate(512, 10, &[5.0], &[0.0], None).unwrap();
/// assert_eq!(p.gradient[0], 0.5);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `adc_voltage`.
/// <!-- bib:end -->
pub fn adc_voltage_propagate(
    code: u32,
    bits: u32,
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
) -> Result<Propagated<f64, 1>, UncertainError> {
    propagate::check(std_devs, correlation, &["v_ref"])?;
    let [v_ref] = *values;
    let levels = check_adc(code, v_ref, bits)?;
    let value = adc_voltage(code, v_ref, bits)?;
    let gradient = [f64::from(code) / levels];
    let std_dev = propagate::std_dev(&gradient, std_devs, correlation)?;
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev,
            warning: warning(values, std_devs, &["v_ref"], &[POSITIVE]),
        },
        gradient,
    })
}

const BAT: [&str; 2] = ["capacity_ah", "current_a"];

fn bat_core(v: &[f64; 2]) -> Result<f64, Error> {
    let [x0, x1] = *v;
    result_ok(x0 / x1)
}
fn bat_grad(v: &[f64; 2]) -> [f64; 2] {
    let [x0, x1] = *v;
    [1.0 / x1, -x0 / (x1 * x1)]
}

/// The run time `capacity_ah / current_a` (hour) of a battery at a constant current.
///
/// Units: ampere hour, ampere. Valid range: both finite and above 0. The result is an ideal value: it ignores
/// the loss of capacity at high current.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::battery_life_h(2.0, 0.5).unwrap(), 4.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/led_timer.md#battery_life_h`.
/// <!-- bib:end -->
pub fn battery_life_h(capacity_ah: f64, current_a: f64) -> Result<f64, Error> {
    check_all(&[capacity_ah, current_a], &BAT, &BW_L)?;
    bat_core(&[capacity_ah, current_a])
}

single!(
    battery_life_h,
    battery_life_h_u,
    battery_life_h_propagate,
    bat_core,
    bat_grad,
    2,
    [capacity_ah, current_a],
    BAT,
    BW_L,
    ["2.0", "0.5"]
);

#[rustfmt::skip]
#[path = "generated/led_timer.rs"]
mod forms;
pub use forms::*;
