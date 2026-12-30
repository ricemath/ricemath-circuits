//! Property tests with a fixed seed: laws, symmetry and round trips. A failure gives the seed case.

use ricemath_circuits::*;

const CASES: u32 = 2000;

/// The xorshift64 generator. Each test has its own fixed seed.
struct Random(u64);

impl Random {
    /// A number in `low..high`.
    fn number(&mut self, low: f64, high: f64) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        let top = u32::try_from(self.0 >> 32).unwrap();
        low + (high - low) * f64::from(top) / 4_294_967_296.0
    }
}

/// Runs a law with `N` random numbers in the given limits.
fn law<const N: usize>(seed: u64, limits: [(f64, f64); N], check: impl Fn([f64; N])) {
    law_cases(CASES, seed, limits, check);
}

/// The same with a number of cases. The searches over pairs of parts take milliseconds each, so they use fewer.
fn law_cases<const N: usize>(
    cases: u32,
    seed: u64,
    limits: [(f64, f64); N],
    check: impl Fn([f64; N]),
) {
    let mut random = Random(seed);
    for _ in 0..cases {
        check(limits.map(|(low, high)| random.number(low, high)));
    }
}

fn close(what: &str, got: f64, want: f64, tolerance: f64) {
    assert!(
        (got - want).abs() <= tolerance * want.abs(),
        "{what}: {got:e}, not {want:e}"
    );
}

// The tolerances below are a few hundred units in the last place (2.2e-16): the formulas have a
// handful of operations, and a `libm` function has an error of at most one unit in the last place.

#[test]
fn network_ohms_law_and_star_delta_round_trips() {
    law(13, [(1.0e-3, 10.0), (1.0, 1.0e6)], |[i, r]| {
        let v = ohms_law_voltage(i, r).unwrap();
        close("current", ohms_law_current(v, r).unwrap(), i, 1e-14);
        close("resistance", ohms_law_resistance(v, i).unwrap(), r, 1e-14);
        close(
            "power",
            power_from_voltage(v, r).unwrap(),
            power_from_current(i, r).unwrap(),
            1e-13,
        );
    });
    law(
        14,
        [(1.0, 1.0e6), (1.0, 1.0e6), (1.0, 1.0e6)],
        |[a, b, c]| {
            let wye = delta_to_wye(a, b, c).unwrap();
            let back = wye_to_delta(wye[0], wye[1], wye[2]).unwrap();
            for (got, want) in back.iter().zip([a, b, c]) {
                close("delta", *got, want, 1e-12);
            }
        },
    );
}

#[test]
fn network_parallel_and_series_are_symmetric() {
    law(
        15,
        [(1.0, 1.0e6), (1.0, 1.0e6), (1.0, 1.0e6)],
        |[a, b, c]| {
            close(
                "parallel order",
                parallel(&[a, b, c]).unwrap(),
                parallel(&[c, a, b]).unwrap(),
                1e-14,
            );
            close(
                "series order",
                series(&[a, b, c]).unwrap(),
                series(&[c, b, a]).unwrap(),
                1e-14,
            );
            close(
                "two parallel",
                parallel(&[a, b]).unwrap(),
                a * b / (a + b),
                1e-14,
            );
            close("series sum", series(&[a, b, c]).unwrap(), a + b + c, 1e-14);
            // The parallel value is below each part.
            assert!(parallel(&[a, b, c]).unwrap() < a.min(b).min(c));
            // Capacitors are the dual of resistors.
            close(
                "capacitors",
                capacitors_series(&[a, b]).unwrap(),
                parallel(&[a, b]).unwrap(),
                1e-14,
            );
            close(
                "capacitors sum",
                capacitors_parallel(&[a, b]).unwrap(),
                a + b,
                1e-14,
            );
        },
    );
    law(
        16,
        [(1.0, 1.0e6), (1.0, 1.0e6), (1.0, 100.0)],
        |[top, bottom, v]| {
            // Scale law: the divider ratio does not change when both resistors scale.
            let one = voltage_divider(v, top, bottom).unwrap();
            let scaled = voltage_divider(v, 8.0 * top, 8.0 * bottom).unwrap();
            close("scaled divider", scaled, one, 1e-14);
            // A load only lowers the output.
            assert!(voltage_divider_loaded(v, top, bottom, 1000.0).unwrap() < one);
        },
    );
}

#[test]
fn reactance_charge_curve_and_filter_laws() {
    law(
        21,
        [(1.0, 1.0e6), (1.0e-9, 1.0e-3), (0.1, 3.0), (1.0, 100.0)],
        |[r, c, k, v]| {
            let tau = rc_time_constant(r, c).unwrap();
            let up = rc_charge_voltage(v, r, c, k * tau).unwrap();
            close(
                "time to voltage",
                rc_time_to_voltage(v, r, c, up).unwrap(),
                k * tau,
                1e-11,
            );
            let down = rc_discharge_voltage(v, r, c, k * tau).unwrap();
            close("charge and discharge", up + down, v, 1e-14);
        },
    );
    law(
        22,
        [(1.0, 1.0e6), (1.0e-9, 1.0e-3), (0.01, 100.0)],
        |[r, c, ratio]| {
            let f = ratio * rc_cutoff_hz(r, c).unwrap();
            let low = rc_lowpass_gain(f, r, c).unwrap();
            let high = rc_highpass_gain(f, r, c).unwrap();
            close("gains", low * low + high * high, 1.0, 1e-13);
            let sum = rc_lowpass_phase_rad(f, r, c).unwrap().abs()
                + rc_highpass_phase_rad(f, r, c).unwrap().abs();
            close("phases", sum, core::f64::consts::FRAC_PI_2, 1e-12);
        },
    );
    law(23, [(1.0e-6, 1.0e-1), (1.0e-9, 1.0e-3)], |[l, c]| {
        let f = lc_resonance_hz(l, c).unwrap();
        close(
            "inductance scale",
            lc_resonance_hz(4.0 * l, c).unwrap(),
            f / 2.0,
            1e-14,
        );
        close("symmetry", lc_resonance_hz(c, l).unwrap(), f, 1e-14);
        // At resonance the two reactances are equal.
        close(
            "reactances",
            reactance_inductor(f, l).unwrap(),
            reactance_capacitor(f, c).unwrap(),
            1e-12,
        );
    });
}

#[test]
fn led_timer_decibel_and_converter_laws() {
    law(31, [(1.0e-6, 1.0e6)], |[ratio]| {
        let db = db_from_power_ratio(ratio).unwrap();
        close(
            "power ratio",
            power_ratio_from_db(db).unwrap(),
            ratio,
            1e-12,
        );
        close(
            "amplitude",
            db_from_amplitude_ratio(ratio).unwrap(),
            2.0 * db,
            1e-14,
        );
        close(
            "amplitude back",
            amplitude_ratio_from_db(db_from_amplitude_ratio(ratio).unwrap()).unwrap(),
            ratio,
            1e-12,
        );
    });
    law(32, [(1.0e-6, 10.0)], |[watt]| {
        close(
            "dbm",
            watt_from_dbm(dbm_from_watt(watt).unwrap()).unwrap(),
            watt,
            1e-12,
        );
    });
    law(33, [(0.0, 3.3), (1.0, 5.0)], |[v, extra]| {
        // The code of a voltage gives a voltage within one step below it.
        let reference = 3.3 + extra;
        let code = adc_code(v, reference, 12).unwrap();
        let back = adc_voltage(code, reference, 12).unwrap();
        let step = reference / 4096.0;
        assert!(
            back <= v + 1e-12 * step && v - back <= step * (1.0 + 1e-9),
            "adc {v} {back}"
        );
    });
    law(
        34,
        [(100.0, 1.0e6), (1.0e-9, 1.0e-6), (0.51, 0.99)],
        |[f, c, duty]| {
            let (ra, rb) = timer_555_parts(f, duty, Series::E24, c).unwrap();
            let timer = timer_555_astable(ra, rb, c).unwrap();
            assert!(timer.duty > 0.5 && timer.duty < 1.0);
            close(
                "period",
                timer.period_s,
                timer.time_high_s + timer.time_low_s,
                1e-14,
            );
            close("frequency", timer.frequency_hz * timer.period_s, 1.0, 1e-14);
        },
    );
}

#[test]
fn wire_gauge_round_trip_and_area_order() {
    for gauge in -3..=40 {
        let diameter = awg_diameter_mm(gauge).unwrap();
        close(
            "gauge",
            awg_from_diameter_mm(diameter).unwrap(),
            f64::from(gauge),
            1e-9,
        );
        // A higher gauge number is a thinner wire.
        assert!(awg_area_mm2(gauge + 1).unwrap() < awg_area_mm2(gauge).unwrap());
        close(
            "area",
            awg_area_mm2(gauge).unwrap(),
            core::f64::consts::FRAC_PI_4 * diameter * diameter,
            1e-12,
        );
    }
    law(
        41,
        [(1.0, 100.0), (1.0e-7, 1.0e-4), (1.0, 4.0)],
        |[length, area, k]| {
            let one = wire_resistance(length, area, 1.68e-8).unwrap();
            close(
                "length scale",
                wire_resistance(k * length, area, 1.68e-8).unwrap(),
                k * one,
                1e-14,
            );
            close(
                "area scale",
                wire_resistance(length, k * area, 1.68e-8).unwrap(),
                one / k,
                1e-14,
            );
        },
    );
}

#[test]
fn e_series_order_and_pair_laws() {
    law(51, [(1.0e-3, 1.0e9)], |[x]| {
        for series in [Series::E6, Series::E12, Series::E24, Series::E96] {
            let below = e_series_below(x, series).unwrap();
            let above = e_series_above(x, series).unwrap();
            let near = nearest_e_series(x, series).unwrap();
            assert!(
                below <= x
                    && x <= above
                    && (near.to_bits() == below.to_bits() || near.to_bits() == above.to_bits()),
                "{x}"
            );
            assert!(
                is_e_series(below, series) && is_e_series(above, series),
                "{x}"
            );
        }
    });
    law_cases(300, 52, [(1.0, 1.0e6)], |[x]| {
        let near = nearest_e_series(x, Series::E24).unwrap();
        let pair = resistor_best_pair(x, Series::E24).unwrap();
        assert!(
            (pair.value - x).abs() <= (near - x).abs() * (1.0 + 1e-12),
            "{x}"
        );
    });
    law_cases(150, 53, [(0.05, 0.95)], |[ratio]| {
        let (top, bottom) = divider_best_pair(ratio, Series::E24, 1.0e3, 1.0e5).unwrap();
        assert!((1.0e3..=1.0e5).contains(&(top + bottom)), "{ratio}");
    });
}

#[test]
fn colour_code_round_trip_and_whole_task_laws() {
    law(61, [(10.0, 99.0), (0.0, 6.0)], |[digits, power]| {
        // A power of ten by repeated products is exact up to 1e6.
        let mut scale = 1.0;
        let mut left = power;
        while left >= 1.0 {
            scale *= 10.0;
            left -= 1.0;
        }
        let value = digits.floor() * scale;
        let mut bands = [Color::Black; 4];
        resistor_color_code(value, 5.0, 4, &mut bands).unwrap();
        let read = resistor_from_colors(&bands).unwrap();
        close("colour value", read.value, value, 1e-14);
        close("colour tolerance", read.tolerance_percent, 5.0, 1e-14);
    });
    law_cases(150, 62, [(3.0, 24.0), (0.1, 0.9)], |[v_in, share]| {
        let choice = divider_from_e_series(v_in, share * v_in, Series::E24, 1.0e3, 1.0e6).unwrap();
        let ratio = choice.r_bottom / (choice.r_top + choice.r_bottom);
        close("divider output", choice.real_v_out, v_in * ratio, 1e-13);
    });
}
