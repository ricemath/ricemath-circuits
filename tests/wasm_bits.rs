//! Writes the bits of the native results of each `fn` row of the reference files to
//! `target/wasm-bits/native.tsv`. `wasm/js/test/replay.mjs` makes the same calls through the WebAssembly
//! file and compares the bits as text, with no tolerance. Columns: file, row (line number), function,
//! status (`ok` or `error`), and the bits of each output (16 hex digits per f64, `NaN` for a NaN).
#![allow(clippy::too_many_lines)]

use ricemath_circuits::*;
use std::fmt::Write as _;
use std::path::PathBuf;

/// The reference files whose `fn` rows are dumped. replay.mjs requires the same list.
const FILES: [(&str, &str); 1] = [("reactance", include_str!("data/reactance.tsv"))];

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
    let mut out = String::from(
        "# file\trow\tfunction\tstatus\tbits; written by tests/wasm_bits.rs\n",
    );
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
