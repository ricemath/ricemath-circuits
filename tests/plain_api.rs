//! The plain calls and their results do not change: `tests/data/plain_api.tsv` has each call and its result.
//! `{:?}` of a float is the shortest text that gives the same bits. The gate runs this test on x86-64 and on
//! ARM64, so the file also proves the same bits on both. After a wanted change run it with `WRITE_PINS=1`.

use core::fmt::Debug;
use ricemath_circuits::*;
use std::collections::BTreeMap;

/// The call as text, and its result. A buffer that the call fills is a part of the result.
macro_rules! pins {
    ($($call:expr;)+) => { [$((stringify!($call), text(&$call))),+] };
}

fn text(value: &impl Debug) -> String {
    format!("{value:?}")
}

/// Runs a call that fills `out`, and returns both.
fn with<T: Clone, R>(out: &[T], call: impl FnOnce(&mut [T]) -> R) -> (R, Vec<T>) {
    let mut out = out.to_vec();
    (call(&mut out), out)
}

fn table(text: &str) -> BTreeMap<String, String> {
    text.lines()
        .filter_map(|line| line.split_once('\t'))
        .map(|(call, result)| (call.to_string(), result.to_string()))
        .collect()
}

/// The calls of `old` that are absent or have another result in `new`. A new call is not a change.
fn changes(old: &str, new: &str) -> Vec<String> {
    let new = table(new);
    table(old)
        .into_iter()
        .filter(|(call, result)| new.get(call) != Some(result))
        .map(|(call, result)| format!("{call}: was {result}, is {:?}", new.get(&call)))
        .collect()
}

fn network_calls() -> Vec<(&'static str, String)> {
    pins! {
        ohms_law_voltage(0.0371, 1234.567);
        ohms_law_current(5.123, 1234.567);
        ohms_law_resistance(5.123, 0.0371);
        power_from_voltage(5.123, 1234.567);
        power_from_current(0.0371, 1234.567);
        series(&[1.1, 2.27, 3.333]);
        parallel(&[1.1, 2.27, 3.333]);
        parallel(&[4700.3, 10000.7]);
        parallel_exact(&[1200, 3300, 4700]);
        capacitors_series(&[1.1e-6, 2.27e-6, 3.333e-6]);
        capacitors_parallel(&[1.1e-6, 2.27e-6, 3.333e-6]);
        voltage_divider(5.123, 1234.567, 2345.678);
        current_divider(0.0371, 1234.567, 2345.678);
        voltage_divider_loaded(5.123, 1234.567, 2345.678, 4700.3);
        wheatstone_voltage(5.123, 101.7, 202.3, 303.9, 404.1);
        wheatstone_unknown(101.7, 202.3, 303.9);
        delta_to_wye(101.7, 202.3, 303.9);
        wye_to_delta(101.7, 202.3, 303.9);
        voltage_divider(3.3, 0.1, 1.0e12);
        parallel(&[f64::MIN_POSITIVE, 1.0]);
    }
    .to_vec()
}

fn reactance_calls() -> Vec<(&'static str, String)> {
    pins! {
        reactance_capacitor(1234.5, 1.37e-7);
        reactance_inductor(1234.5, 1.37e-3);
        impedance_rlc_series(1234.5, 47.3, 1.37e-3, 1.37e-7);
        impedance_rlc_parallel(1234.5, 4713.3, 1.37e-3, 1.37e-7);
        rc_time_constant(4713.3, 1.37e-7);
        rl_time_constant(1.37e-3, 47.3);
        rc_charge_voltage(5.123, 4713.3, 1.37e-7, 7.7e-4);
        rc_discharge_voltage(5.123, 4713.3, 1.37e-7, 7.7e-4);
        rc_time_to_voltage(5.123, 4713.3, 1.37e-7, 3.31);
        rc_cutoff_hz(4713.3, 1.37e-7);
        rl_cutoff_hz(47.3, 1.37e-3);
        rc_lowpass_gain(1234.5, 4713.3, 1.37e-7);
        rc_highpass_gain(1234.5, 4713.3, 1.37e-7);
        rc_lowpass_phase_rad(1234.5, 4713.3, 1.37e-7);
        rc_highpass_phase_rad(1234.5, 4713.3, 1.37e-7);
        lc_resonance_hz(1.37e-3, 1.37e-7);
        quality_factor_series(47.3, 1.37e-3, 1.37e-7);
        quality_factor_parallel(4713.3, 1.37e-3, 1.37e-7);
        bandwidth_hz(1234.5, 12.7);
        capacitor_energy_j(1.37e-7, 5.123);
        inductor_energy_j(1.37e-3, 0.0371);
        rc_pair_for_cutoff(1234.5, Series::E24, 1.0e-9, 1.0e-6);
        rc_lowpass_gain(1.0e-300, 4713.3, 1.37e-7);
    }
    .to_vec()
}

fn led_timer_calls() -> Vec<(&'static str, String)> {
    pins! {
        led_resistor(5.123, 2.07, 0.0173);
        led_resistor_power_w(5.123, 2.07, 0.0173);
        timer_555_astable(1234.5, 4713.3, 1.37e-7);
        timer_555_monostable(4713.3, 1.37e-7);
        timer_555_parts(1234.5, 0.63, Series::E24, 1.37e-7);
        opamp_gain_inverting(4713.3, 1234.5);
        opamp_gain_noninverting(4713.3, 1234.5);
        opamp_output_difference(10.7, 0.0123, 0.0101);
        opamp_bandwidth_hz(1.0e6, 11.7);
        db_from_power_ratio(12.7);
        db_from_amplitude_ratio(12.7);
        power_ratio_from_db(12.7);
        amplitude_ratio_from_db(12.7);
        dbm_from_watt(0.0173);
        watt_from_dbm(12.7);
        adc_code(1.2345, 3.3, 12);
        adc_voltage(1536, 3.3, 12);
        battery_life_h(2.7, 0.0173);
        led_resistor(f64::MAX, 1.0, 1.0e-300);
    }
    .to_vec()
}

fn wire_series_calls() -> Vec<(&'static str, String)> {
    pins! {
        wire_resistance(12.7, 2.57e-6, 1.68e-8);
        awg_diameter_mm(17);
        awg_diameter_mm(-3);
        awg_area_mm2(17);
        awg_from_diameter_mm(1.234);
        tolerance(4713.3, 5.3);
        nearest_e_series(4321.5, Series::E24);
        nearest_e_series(4321.5, Series::E96);
        e_series_below(4321.5, Series::E12);
        e_series_above(4321.5, Series::E48);
        is_e_series(4.7, Series::E24);
        is_e_series(4.71, Series::E24);
        e_series_values(Series::E6);
        series_tolerance_percent(Series::E24);
        series_tolerance_percent(Series::E3);
        resistor_best_pair(4321.5, Series::E24);
        divider_best_pair(0.4321, Series::E24, 1000.5, 100_000.5);
        led_resistor_from_e_series(5.123, 2.07, 0.0173, 2, Series::E24);
        divider_from_e_series(5.123, 3.31, Series::E24, 1000.5, 100_000.5);
        wire_voltage_drop(2.7, 12.7, 1.5, 1.68e-8, 12.7, WireCircuit::TwoWire);
        wire_voltage_drop(2.7, 12.7, 1.5, 1.68e-8, 400.3, WireCircuit::ThreePhase);
        identity(0.1);
        Color::Violet.digit();
        Color::Gold.digit();
        Color::from_digit(7);
        Color::from_digit(10);
        identity(-0.0);
        resistor_from_mark("4K7");
        resistor_from_mark("R47");
        capacitor_from_mark("104");
        capacitor_from_mark("4n7");
        resistor_from_colors(&[Color::Yellow, Color::Violet, Color::Red, Color::Gold]);
        resistor_from_colors(&[Color::Brown, Color::Black, Color::Black, Color::Red, Color::Brown, Color::Red]);
        with(&[Color::Black; 4], |out| resistor_color_code(4700.0, 5.0, 4, out));
        with(&[Color::Black; 5], |out| resistor_color_code(4.7e3, 1.0, 5, out));
    }
    .to_vec()
}

fn calls() -> String {
    let mut out = String::new();
    let all = [
        network_calls(),
        reactance_calls(),
        led_timer_calls(),
        wire_series_calls(),
    ];
    for (call, result) in all.concat() {
        let call: Vec<&str> = call.split_whitespace().collect();
        out += &(call.join(" ") + "\t" + &result + "\n");
    }
    out
}

/// The pins at the time of the build.
const PINS: &str = include_str!("data/plain_api.tsv");

#[test]
fn the_plain_calls_and_their_bits_are_unchanged() {
    if std::env::var_os("WRITE_PINS").is_some() {
        let path = concat!(env!("CARGO_MANIFEST_DIR"), "/tests/data/plain_api.tsv");
        std::fs::write(path, calls()).unwrap();
        return;
    }
    let changed = changes(PINS, &calls());
    assert!(changed.is_empty(), "{}", changed.join("\n"));
}

#[test]
fn a_changed_or_absent_call_is_named() {
    assert_eq!(
        changes("f(1.0)\t2.0\n", "f(1.0)\t2.0\ng(1.0)\t3.0\n"),
        [""; 0]
    );
    for new in ["f(1.0)\t2.0000000000000004\n", ""] {
        assert!(changes("f(1.0)\t2.0\n", new)[0].starts_with("f(1.0): was 2.0"));
    }
}

#[test]
fn the_version_of_libm_is_exact() {
    let cargo = include_str!("../Cargo.toml");
    assert!(
        cargo.contains("\"=0.2.16\""),
        "libm needs `=0.2.16` in Cargo.toml"
    );
}
