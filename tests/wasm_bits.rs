//! Writes the bits of the native results of each `fn` row of the reference files to
//! `target/wasm-bits/native.tsv`. `wasm/js/test/replay.mjs` makes the same calls through the WebAssembly
//! file and compares the bits as text, with no tolerance. Columns: file, row (line number), function,
//! status (`ok` or `error`), and the bits of each output (16 hex digits per f64, `NaN` for a NaN).
#![expect(
    clippy::std_instead_of_core,
    reason = "the crate uses the standard library here"
)]

use ricemath_circuits::*;
use std::fmt::Write as _;
use std::path::PathBuf;

/// The reference files whose `fn` rows are dumped. replay.mjs requires the same list.
const FILES: [(&str, &str); 3] = [
    ("reactance", include_str!("data/reactance.tsv")),
    ("led_timer", include_str!("data/led_timer.tsv")),
    ("networks", include_str!("data/networks.tsv")),
];

/// The native call of one function of the reference files, with its outputs in the order of replay.mjs.
/// An unknown name panics, so that no row is dropped without a message.
fn native(name: &str, v: &[f64]) -> Result<Vec<f64>, Error> {
    let z = |i: Impedance| vec![i.real, i.imag, i.magnitude, i.phase_rad];
    match name {
        "reactance_capacitor" => Ok(vec![reactance_capacitor(v[0], v[1])?]),
        "reactance_inductor" => Ok(vec![reactance_inductor(v[0], v[1])?]),
        "impedance_rlc_series" => Ok(z(impedance_rlc_series(v[0], v[1], v[2], v[3])?)),
        "impedance_rlc_parallel" => Ok(z(impedance_rlc_parallel(v[0], v[1], v[2], v[3])?)),
        "rc_time_constant" => Ok(vec![rc_time_constant(v[0], v[1])?]),
        "rl_time_constant" => Ok(vec![rl_time_constant(v[0], v[1])?]),
        "rc_charge_voltage" => Ok(vec![rc_charge_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_discharge_voltage" => Ok(vec![rc_discharge_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_time_to_voltage" => Ok(vec![rc_time_to_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_cutoff_hz" => Ok(vec![rc_cutoff_hz(v[0], v[1])?]),
        "rl_cutoff_hz" => Ok(vec![rl_cutoff_hz(v[0], v[1])?]),
        "rc_lowpass_gain" => Ok(vec![rc_lowpass_gain(v[0], v[1], v[2])?]),
        "rc_highpass_gain" => Ok(vec![rc_highpass_gain(v[0], v[1], v[2])?]),
        "rc_lowpass_phase_rad" => Ok(vec![rc_lowpass_phase_rad(v[0], v[1], v[2])?]),
        "rc_highpass_phase_rad" => Ok(vec![rc_highpass_phase_rad(v[0], v[1], v[2])?]),
        "lc_resonance_hz" => Ok(vec![lc_resonance_hz(v[0], v[1])?]),
        "quality_factor_series" => Ok(vec![quality_factor_series(v[0], v[1], v[2])?]),
        "quality_factor_parallel" => Ok(vec![quality_factor_parallel(v[0], v[1], v[2])?]),
        "bandwidth_hz" => Ok(vec![bandwidth_hz(v[0], v[1])?]),
        "capacitor_energy_j" => Ok(vec![capacitor_energy_j(v[0], v[1])?]),
        "inductor_energy_j" => Ok(vec![inductor_energy_j(v[0], v[1])?]),
        "led_resistor" => Ok(vec![led_resistor(v[0], v[1], v[2])?]),
        "led_resistor_power_w" => Ok(vec![led_resistor_power_w(v[0], v[1], v[2])?]),
        "timer_555_astable" => {
            let a = timer_555_astable(v[0], v[1], v[2])?;
            Ok(vec![
                a.time_high_s,
                a.time_low_s,
                a.period_s,
                a.frequency_hz,
                a.duty,
            ])
        }
        "timer_555_monostable" => Ok(vec![timer_555_monostable(v[0], v[1])?]),
        "opamp_gain_inverting" => Ok(vec![opamp_gain_inverting(v[0], v[1])?]),
        "opamp_gain_noninverting" => Ok(vec![opamp_gain_noninverting(v[0], v[1])?]),
        "opamp_output_difference" => Ok(vec![opamp_output_difference(v[0], v[1], v[2])?]),
        "opamp_bandwidth_hz" => Ok(vec![opamp_bandwidth_hz(v[0], v[1])?]),
        "db_from_power_ratio" => Ok(vec![db_from_power_ratio(v[0])?]),
        "db_from_amplitude_ratio" => Ok(vec![db_from_amplitude_ratio(v[0])?]),
        "power_ratio_from_db" => Ok(vec![power_ratio_from_db(v[0])?]),
        "amplitude_ratio_from_db" => Ok(vec![amplitude_ratio_from_db(v[0])?]),
        "dbm_from_watt" => Ok(vec![dbm_from_watt(v[0])?]),
        "watt_from_dbm" => Ok(vec![watt_from_dbm(v[0])?]),
        "battery_life_h" => Ok(vec![battery_life_h(v[0], v[1])?]),
        "ohms_law_voltage" => Ok(vec![ohms_law_voltage(v[0], v[1])?]),
        "ohms_law_current" => Ok(vec![ohms_law_current(v[0], v[1])?]),
        "ohms_law_resistance" => Ok(vec![ohms_law_resistance(v[0], v[1])?]),
        "power_from_voltage" => Ok(vec![power_from_voltage(v[0], v[1])?]),
        "power_from_current" => Ok(vec![power_from_current(v[0], v[1])?]),
        "voltage_divider" => Ok(vec![voltage_divider(v[0], v[1], v[2])?]),
        "voltage_divider_loaded" => Ok(vec![voltage_divider_loaded(v[0], v[1], v[2], v[3])?]),
        "current_divider" => Ok(vec![current_divider(v[0], v[1], v[2])?]),
        "wheatstone_voltage" => Ok(vec![wheatstone_voltage(v[0], v[1], v[2], v[3], v[4])?]),
        "wheatstone_unknown" => Ok(vec![wheatstone_unknown(v[0], v[1], v[2])?]),
        "delta_to_wye" => Ok(delta_to_wye(v[0], v[1], v[2])?.to_vec()),
        "wye_to_delta" => Ok(wye_to_delta(v[0], v[1], v[2])?.to_vec()),
        _ => panic!("no native call for {name}: add it to native() in tests/wasm_bits.rs"),
    }
}

/// The bits of one output as text: 16 hex digits, or `NaN` (its payload is not part of the promise).
fn bits_text(v: f64) -> String {
    if v.is_nan() {
        "NaN".to_string()
    } else {
        format!("{:016x}", v.to_bits())
    }
}

#[test]
fn native_bits_of_the_fn_rows_are_written() {
    let mut out =
        String::from("# file\trow\tfunction\tstatus\tbits; written by tests/wasm_bits.rs\n");
    let mut count = 0_usize;
    for (file, data) in FILES {
        for (index, line) in data.lines().enumerate() {
            if line.is_empty() || line.starts_with('#') {
                continue;
            }
            let f: Vec<&str> = line.split('\t').collect();
            if f[0] != "fn" {
                continue;
            }
            let inputs: Vec<f64> = f[2]
                .split_whitespace()
                .map(|x| x.parse().expect("input is a number"))
                .collect();
            let row = index + 1;
            match native(f[1], &inputs) {
                Ok(values) => {
                    let bits: Vec<String> = values.iter().map(|v| bits_text(*v)).collect();
                    writeln!(out, "{file}\t{row}\t{}\tok\t{}", f[1], bits.join(" ")).unwrap();
                }
                Err(_) => writeln!(out, "{file}\t{row}\t{}\terror\t", f[1]).unwrap(),
            }
            count += 1;
        }
    }
    assert!(count > 0, "no fn rows were dumped");
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("target")
        .join("wasm-bits");
    std::fs::create_dir_all(&dir).expect("create target/wasm-bits");
    std::fs::write(dir.join("native.tsv"), out).expect("write native.tsv");
}
