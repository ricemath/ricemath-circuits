//! Prints one line per function: name, number of cases, largest relative error against the fixtures.
//! Run by `tools/validation_report.py`, which writes `docs/validation-report.json`.
#![expect(clippy::wildcard_imports, reason = "example uses the whole public API")]
#![expect(clippy::float_cmp, reason = "exact values are compared on purpose")]
#![expect(clippy::expect_used, reason = "a failure stops the program on purpose")]
#![expect(clippy::indexing_slicing, reason = "numeric code with checked lengths")]
#![expect(clippy::panic, reason = "a failure stops the program on purpose")]
#![expect(
    clippy::print_stdout,
    reason = "the program writes its report to the output"
)]
#![expect(clippy::unwrap_used, reason = "a failure stops the program on purpose")]
use ricemath_circuits::*;
use std::collections::BTreeMap;

const LED: &str = include_str!("../tests/data/led_timer.tsv");
const REACT: &str = include_str!("../tests/data/reactance.tsv");
const ESERIES: &str = include_str!("../tests/data/e_series.tsv");

type Out = Result<Vec<f64>, Error>;

fn z(i: Impedance) -> Vec<f64> {
    vec![i.real, i.imag, i.magnitude, i.phase_rad]
}

fn astable(t: Astable555) -> Vec<f64> {
    vec![
        t.time_high_s,
        t.time_low_s,
        t.period_s,
        t.frequency_hz,
        t.duty,
    ]
}

fn eval(name: &str, v: &[f64]) -> Out {
    Ok(match name {
        "led_resistor" => vec![led_resistor(v[0], v[1], v[2])?],
        "led_resistor_power_w" => vec![led_resistor_power_w(v[0], v[1], v[2])?],
        "timer_555_astable" => astable(timer_555_astable(v[0], v[1], v[2])?),
        "timer_555_monostable" => vec![timer_555_monostable(v[0], v[1])?],
        "opamp_gain_inverting" => vec![opamp_gain_inverting(v[0], v[1])?],
        "opamp_gain_noninverting" => vec![opamp_gain_noninverting(v[0], v[1])?],
        "opamp_output_difference" => vec![opamp_output_difference(v[0], v[1], v[2])?],
        "opamp_bandwidth_hz" => vec![opamp_bandwidth_hz(v[0], v[1])?],
        "db_from_power_ratio" => vec![db_from_power_ratio(v[0])?],
        "db_from_amplitude_ratio" => vec![db_from_amplitude_ratio(v[0])?],
        "power_ratio_from_db" => vec![power_ratio_from_db(v[0])?],
        "amplitude_ratio_from_db" => vec![amplitude_ratio_from_db(v[0])?],
        "dbm_from_watt" => vec![dbm_from_watt(v[0])?],
        "watt_from_dbm" => vec![watt_from_dbm(v[0])?],
        "battery_life_h" => vec![battery_life_h(v[0], v[1])?],
        "reactance_capacitor" => vec![reactance_capacitor(v[0], v[1])?],
        "reactance_inductor" => vec![reactance_inductor(v[0], v[1])?],
        "impedance_rlc_series" => z(impedance_rlc_series(v[0], v[1], v[2], v[3])?),
        "impedance_rlc_parallel" => z(impedance_rlc_parallel(v[0], v[1], v[2], v[3])?),
        "rc_time_constant" => vec![rc_time_constant(v[0], v[1])?],
        "rl_time_constant" => vec![rl_time_constant(v[0], v[1])?],
        "rc_charge_voltage" => vec![rc_charge_voltage(v[0], v[1], v[2], v[3])?],
        "rc_discharge_voltage" => vec![rc_discharge_voltage(v[0], v[1], v[2], v[3])?],
        "rc_time_to_voltage" => vec![rc_time_to_voltage(v[0], v[1], v[2], v[3])?],
        "rc_cutoff_hz" => vec![rc_cutoff_hz(v[0], v[1])?],
        "rl_cutoff_hz" => vec![rl_cutoff_hz(v[0], v[1])?],
        "rc_lowpass_gain" => vec![rc_lowpass_gain(v[0], v[1], v[2])?],
        "rc_highpass_gain" => vec![rc_highpass_gain(v[0], v[1], v[2])?],
        "rc_lowpass_phase_rad" => vec![rc_lowpass_phase_rad(v[0], v[1], v[2])?],
        "rc_highpass_phase_rad" => vec![rc_highpass_phase_rad(v[0], v[1], v[2])?],
        "lc_resonance_hz" => vec![lc_resonance_hz(v[0], v[1])?],
        "quality_factor_series" => vec![quality_factor_series(v[0], v[1], v[2])?],
        "quality_factor_parallel" => vec![quality_factor_parallel(v[0], v[1], v[2])?],
        "bandwidth_hz" => vec![bandwidth_hz(v[0], v[1])?],
        "capacitor_energy_j" => vec![capacitor_energy_j(v[0], v[1])?],
        "inductor_energy_j" => vec![inductor_energy_j(v[0], v[1])?],
        _ => panic!("function {name}"),
    })
}

fn nums(s: &str) -> Vec<f64> {
    s.split_whitespace().map(|x| x.parse().unwrap()).collect()
}

fn rel(got: f64, want: f64) -> f64 {
    if got == want {
        0.0
    } else {
        (got - want).abs() / want.abs().max(f64::MIN_POSITIVE)
    }
}

fn note(map: &mut BTreeMap<String, (u64, f64)>, name: &str, err: f64) {
    let e = map.entry(name.to_string()).or_insert((0, 0.0));
    e.0 += 1;
    e.1 = e.1.max(err);
}

fn series_of(name: &str) -> Series {
    match name {
        "E3" => Series::E3,
        "E6" => Series::E6,
        "E12" => Series::E12,
        "E24" => Series::E24,
        "E48" => Series::E48,
        "E96" => Series::E96,
        _ => Series::E192,
    }
}

fn main() {
    let mut map = BTreeMap::new();
    for line in LED.lines().chain(REACT.lines()) {
        let f: Vec<&str> = line.split('\t').collect();
        if f[0] != "fn" {
            continue;
        }
        let want = nums(f[3]);
        let got = eval(f[1], &nums(f[2])).expect("fixture input is valid");
        let err = got
            .iter()
            .zip(&want)
            .map(|(g, w)| rel(*g, *w))
            .fold(0.0, f64::max);
        note(&mut map, f[1], err);
    }
    for line in ESERIES.lines().filter(|l| l.starts_with("case\t")) {
        let f: Vec<&str> = line.split('\t').collect();
        let (s, v) = (series_of(f[1]), f[2].parse::<f64>().unwrap());
        let pairs = [
            ("e_series_below", e_series_below(v, s).unwrap(), f[3]),
            ("e_series_above", e_series_above(v, s).unwrap(), f[4]),
            ("nearest_e_series", nearest_e_series(v, s).unwrap(), f[5]),
        ];
        for (name, got, want) in pairs {
            note(&mut map, name, rel(got, want.parse().unwrap()));
        }
    }
    for (name, (cases, err)) in map {
        println!("{name} {cases} {err:e}");
    }
}
