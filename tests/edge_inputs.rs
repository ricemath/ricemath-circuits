//! Edge inputs: NaN, infinity, -0.0, the smallest and the largest numbers in each argument of each plain function,
//! and wrong lengths. The result is an error or a value without NaN, never a panic. The message names the function.

use core::fmt::Debug;
use core::panic::AssertUnwindSafe;
use ricemath_circuits::*;
use std::panic::catch_unwind;

const SPECIAL: [f64; 12] = [
    f64::NAN,
    f64::INFINITY,
    f64::NEG_INFINITY,
    0.0,
    -0.0,
    5.0e-324,
    -5.0e-324,
    f64::MIN_POSITIVE,
    f64::MAX,
    f64::MIN,
    1.0,
    -1.0,
];

/// Runs the call; a panic gives the name of the function. `nan_ok` is true for a function whose
/// documentation says that NaN is a permitted input or result.
fn run<R: Debug, E: Debug>(
    name: &str,
    a: &[f64],
    nan_ok: bool,
    call: impl FnOnce() -> Result<R, E>,
) {
    let result = catch_unwind(AssertUnwindSafe(call));
    let result = result.unwrap_or_else(|_| panic!("panic in {name}{a:?}"));
    if let Ok(value) = result {
        if nan_ok {
            return;
        }
        assert!(
            !a.iter().any(|x| x.is_nan()),
            "{name}{a:?}: NaN was accepted"
        );
        let text = format!("{value:?}");
        assert!(!text.contains("NaN"), "{name}{a:?} gave {text}");
    }
}

/// Puts each special value in each argument, alone and in two arguments at the same time.
fn sweep_with<const N: usize, R: Debug, E: Debug>(
    name: &str,
    good: [f64; N],
    nan_ok: bool,
    call: impl Fn([f64; N]) -> Result<R, E>,
) {
    assert!(call(good).is_ok(), "{name}: the good input fails");
    for i in 0..N {
        for j in i..N {
            for x in SPECIAL {
                for y in SPECIAL {
                    let mut a = good;
                    a[j] = y;
                    a[i] = x;
                    run(name, &a, nan_ok, || call(a));
                }
            }
        }
    }
}

macro_rules! sweeps {
    ($($name:ident($($a:ident = $good:expr),+) => $call:expr;)+) => {
        $(sweep_with(stringify!($name), [$($good),+], false, |[$($a),+]| $call);)+
    };
}

#[test]
fn network_functions() {
    sweeps! {
        // name(argument = good value, ...) => call;
        ohms_law_voltage(a = 0.5, b = 220.3) => ohms_law_voltage(a, b);
        ohms_law_current(a = 5.5, b = 220.3) => ohms_law_current(a, b);
        ohms_law_resistance(a = 5.5, b = 0.0123) => ohms_law_resistance(a, b);
        power_from_voltage(a = 5.5, b = 220.3) => power_from_voltage(a, b);
        power_from_current(a = 0.0123, b = 220.3) => power_from_current(a, b);
        series(a = 1.5, b = 2.5, c = 3.5) => series(&[a, b, c]);
        parallel(a = 1.5, b = 2.5, c = 3.5) => parallel(&[a, b, c]);
        capacitors_series(a = 1.5e-6, b = 2.5e-6, c = 3.5e-6) => capacitors_series(&[a, b, c]);
        capacitors_parallel(a = 1.5e-6, b = 2.5e-6, c = 3.5e-6) => capacitors_parallel(&[a, b, c]);
        voltage_divider(a = 5.5, b = 1234.5, c = 2345.6) => voltage_divider(a, b, c);
        current_divider(a = 0.5, b = 1234.5, c = 2345.6) => current_divider(a, b, c);
        voltage_divider_loaded(a = 5.5, b = 1234.5, c = 2345.6, d = 4700.1)
            => voltage_divider_loaded(a, b, c, d);
        wheatstone_voltage(a = 5.5, b = 100.1, c = 200.2, d = 300.3, e = 400.4)
            => wheatstone_voltage(a, b, c, d, e);
        wheatstone_unknown(a = 100.1, b = 200.2, c = 300.3) => wheatstone_unknown(a, b, c);
        delta_to_wye(a = 100.1, b = 200.2, c = 300.3) => delta_to_wye(a, b, c);
        wye_to_delta(a = 100.1, b = 200.2, c = 300.3) => wye_to_delta(a, b, c);
    }
}

#[test]
fn reactance_functions() {
    sweeps! {
        reactance_capacitor(a = 1234.5, b = 1.5e-7) => reactance_capacitor(a, b);
        reactance_inductor(a = 1234.5, b = 1.5e-3) => reactance_inductor(a, b);
        impedance_rlc_series(a = 1234.5, b = 47.1, c = 1.5e-3, d = 1.5e-7)
            => impedance_rlc_series(a, b, c, d);
        impedance_rlc_parallel(a = 1234.5, b = 47.1, c = 1.5e-3, d = 1.5e-7)
            => impedance_rlc_parallel(a, b, c, d);
        rc_time_constant(a = 4700.1, b = 1.5e-7) => rc_time_constant(a, b);
        rl_time_constant(a = 1.5e-3, b = 47.1) => rl_time_constant(a, b);
        rc_charge_voltage(a = 5.5, b = 4700.1, c = 1.5e-7, d = 1.0e-3)
            => rc_charge_voltage(a, b, c, d);
        rc_discharge_voltage(a = 5.5, b = 4700.1, c = 1.5e-7, d = 1.0e-3)
            => rc_discharge_voltage(a, b, c, d);
        rc_time_to_voltage(a = 5.5, b = 4700.1, c = 1.5e-7, d = 3.3)
            => rc_time_to_voltage(a, b, c, d);
        rc_cutoff_hz(a = 4700.1, b = 1.5e-7) => rc_cutoff_hz(a, b);
        rl_cutoff_hz(a = 47.1, b = 1.5e-3) => rl_cutoff_hz(a, b);
        rc_lowpass_gain(a = 1234.5, b = 4700.1, c = 1.5e-7) => rc_lowpass_gain(a, b, c);
        rc_highpass_gain(a = 1234.5, b = 4700.1, c = 1.5e-7) => rc_highpass_gain(a, b, c);
        rc_lowpass_phase_rad(a = 1234.5, b = 4700.1, c = 1.5e-7) => rc_lowpass_phase_rad(a, b, c);
        rc_highpass_phase_rad(a = 1234.5, b = 4700.1, c = 1.5e-7) => rc_highpass_phase_rad(a, b, c);
        lc_resonance_hz(a = 1.5e-3, b = 1.5e-7) => lc_resonance_hz(a, b);
        quality_factor_series(a = 47.1, b = 1.5e-3, c = 1.5e-7) => quality_factor_series(a, b, c);
        quality_factor_parallel(a = 4700.1, b = 1.5e-3, c = 1.5e-7)
            => quality_factor_parallel(a, b, c);
        bandwidth_hz(a = 1234.5, b = 12.5) => bandwidth_hz(a, b);
        capacitor_energy_j(a = 1.5e-7, b = 5.5) => capacitor_energy_j(a, b);
        inductor_energy_j(a = 1.5e-3, b = 0.5) => inductor_energy_j(a, b);
        rc_pair_for_cutoff(a = 1234.5, b = 1.0e-9, c = 1.0e-6)
            => rc_pair_for_cutoff(a, Series::E24, b, c);
    }
}

#[test]
fn led_timer_functions() {
    sweeps! {
        led_resistor(a = 5.5, b = 2.1, c = 0.0123) => led_resistor(a, b, c);
        led_resistor_power_w(a = 5.5, b = 2.1, c = 0.0123) => led_resistor_power_w(a, b, c);
        timer_555_astable(a = 1234.5, b = 4700.1, c = 1.5e-7) => timer_555_astable(a, b, c);
        timer_555_monostable(a = 4700.1, b = 1.5e-7) => timer_555_monostable(a, b);
        timer_555_parts(a = 1234.5, b = 0.6, c = 1.5e-7) => timer_555_parts(a, b, Series::E24, c);
        opamp_gain_inverting(a = 4700.1, b = 1234.5) => opamp_gain_inverting(a, b);
        opamp_gain_noninverting(a = 4700.1, b = 1234.5) => opamp_gain_noninverting(a, b);
        opamp_output_difference(a = 10.5, b = 0.0123, c = 0.0101)
            => opamp_output_difference(a, b, c);
        opamp_bandwidth_hz(a = 1.0e6, b = 11.5) => opamp_bandwidth_hz(a, b);
        db_from_power_ratio(a = 12.5) => db_from_power_ratio(a);
        db_from_amplitude_ratio(a = 12.5) => db_from_amplitude_ratio(a);
        power_ratio_from_db(a = 12.5) => power_ratio_from_db(a);
        amplitude_ratio_from_db(a = 12.5) => amplitude_ratio_from_db(a);
        dbm_from_watt(a = 0.0123) => dbm_from_watt(a);
        watt_from_dbm(a = 12.5) => watt_from_dbm(a);
        adc_code(a = 1.23, b = 3.3) => adc_code(a, b, 12);
        adc_voltage(a = 3.3) => adc_voltage(1234, a, 12);
        battery_life_h(a = 2.5, b = 0.0123) => battery_life_h(a, b);
    }
}

#[test]
fn wire_series_and_whole_task_functions() {
    sweeps! {
        wire_resistance(a = 12.5, b = 2.5e-6, c = 1.68e-8) => wire_resistance(a, b, c);
        awg_from_diameter_mm(a = 1.234) => awg_from_diameter_mm(a);
        tolerance(a = 4700.1, b = 5.5) => tolerance(a, b);
        nearest_e_series(a = 4321.5) => nearest_e_series(a, Series::E24);
        e_series_below(a = 4321.5) => e_series_below(a, Series::E24);
        e_series_above(a = 4321.5) => e_series_above(a, Series::E24);
        resistor_best_pair(a = 4321.5) => resistor_best_pair(a, Series::E24);
        divider_best_pair(a = 0.4321, b = 1000.5, c = 100_000.5)
            => divider_best_pair(a, Series::E24, b, c);
        led_resistor_from_e_series(a = 5.5, b = 2.1, c = 0.0123)
            => led_resistor_from_e_series(a, b, c, 2, Series::E24);
        divider_from_e_series(a = 5.5, b = 3.3, c = 1000.5, d = 100_000.5)
            => divider_from_e_series(a, b, Series::E24, c, d);
        wire_voltage_drop(a = 2.5, b = 12.5, c = 1.5, d = 1.68e-8, e = 12.5)
            => wire_voltage_drop(a, b, c, d, e, WireCircuit::TwoWire);
    }
    // Three phase form of the same function.
    sweep_with(
        "wire_voltage_drop",
        [2.5, 12.5, 1.5, 1.68e-8, 400.5],
        false,
        |[a, b, c, d, e]| wire_voltage_drop(a, b, c, d, e, WireCircuit::ThreePhase),
    );
}

#[test]
fn whole_number_arguments() {
    for gauge in [0, -1, i32::MIN, i32::MAX, 1, 40, -3] {
        let name = format!("awg_diameter_mm({gauge})");
        run(&name, &[], false, || awg_diameter_mm(gauge));
        let name = format!("awg_area_mm2({gauge})");
        run(&name, &[], false, || awg_area_mm2(gauge));
    }
    for bits in [0, 1, 24, 25, u32::MAX] {
        run("adc_code", &[bits.into()], false, || {
            adc_code(0.5, 1.0, bits)
        });
        for code in [0, 1, u32::MAX] {
            run("adc_voltage", &[code.into()], false, || {
                adc_voltage(code, 1.0, bits)
            });
        }
    }
    for bands in [0, 1, 3, 4, 5, 6, usize::MAX] {
        let mut out = [Color::Black; 6];
        run("resistor_color_code", &[], false, || {
            resistor_color_code(4700.1, 5.0, bands, &mut out)
        });
    }
    for x in SPECIAL {
        for tol in SPECIAL {
            let mut out = [Color::Black; 6];
            run("resistor_color_code", &[x, tol], false, || {
                resistor_color_code(x, tol, 4, &mut out)
            });
        }
    }
    for leds in [0, 1, 1000, 1001, u32::MAX] {
        run("led_resistor_from_e_series", &[], false, || {
            led_resistor_from_e_series(5.5, 2.1, 0.0123, leds, Series::E24)
        });
    }
    let all = [u64::MIN, 1, 2, u64::MAX, u64::MAX - 1];
    for a in all {
        for b in all {
            run("parallel_exact", &[], false, || parallel_exact(&[a, b]));
        }
    }
    for series in [
        Series::E3,
        Series::E6,
        Series::E12,
        Series::E24,
        Series::E48,
        Series::E96,
        Series::E192,
    ] {
        assert!(!e_series_values(series).is_empty(), "e_series_values");
        run("series_tolerance_percent", &[], false, || {
            series_tolerance_percent(series)
        });
        for x in SPECIAL {
            let _ = is_e_series(x, series);
            run("nearest_e_series", &[x], false, || {
                nearest_e_series(x, series)
            });
            run("e_series_below", &[x], false, || e_series_below(x, series));
            run("e_series_above", &[x], false, || e_series_above(x, series));
            run("resistor_best_pair", &[x], false, || {
                resistor_best_pair(x, series)
            });
        }
    }
}

#[test]
fn colour_digit_methods() {
    for digit in [0, 9, 10, 255, u8::MAX - 1] {
        // `Color::from_digit` gives a colour or `None`, and `Color::digit` gives the digit back.
        let back = Color::from_digit(digit).and_then(Color::digit);
        assert!(back.is_none() || back == Some(digit), "from_digit({digit})");
    }
}

#[test]
fn identity_keeps_nan_and_signed_zero() {
    // `identity` returns its input unchanged, NaN included (its documentation says so).
    sweep_with("identity", [1.0], true, |[a]| Ok::<_, ()>(identity(a)));
    assert!(identity(-0.0).is_sign_negative());
}

#[test]
fn empty_and_wrong_length_lists() {
    for n in 0..8 {
        let ones = vec![1.5; n];
        run("series", &[], false, || series(&ones));
        run("parallel", &[], false, || parallel(&ones));
        run("capacitors_series", &[], false, || capacitors_series(&ones));
        run("capacitors_parallel", &[], false, || {
            capacitors_parallel(&ones)
        });
        run("parallel_exact", &[], false, || {
            parallel_exact(&vec![3_u64; n])
        });
        let bands = vec![Color::Brown; n];
        run("resistor_from_colors", &[], false, || {
            resistor_from_colors(&bands)
        });
        for bands in [0, 3, 4, 5] {
            let mut out = vec![Color::Black; n];
            run("resistor_color_code", &[], false, || {
                resistor_color_code(4700.1, 5.0, bands, &mut out)
            });
        }
    }
    for text in [
        "",
        " ",
        "\u{0}",
        "R",
        "k",
        "999999999999999999999R",
        "1e999",
        "NaN",
        "-5R",
        "ÿ",
        "4k7k7",
    ] {
        run("resistor_from_mark", &[], false, || {
            resistor_from_mark(text)
        });
        run("capacitor_from_mark", &[], false, || {
            capacitor_from_mark(text)
        });
    }
}
