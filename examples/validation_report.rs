//! Prints one line per function: name, number of cases, largest relative error against the fixtures.
//! Run by `tools/validation_report.py`, which writes `docs/validation-report.json`.
use ricemath_circuits::{
    Astable555, Error, Impedance, Series, amplitude_ratio_from_db, bandwidth_hz, battery_life_h,
    capacitor_energy_j, db_from_amplitude_ratio, db_from_power_ratio, dbm_from_watt,
    e_series_above, e_series_below, impedance_rlc_parallel, impedance_rlc_series,
    inductor_energy_j, lc_resonance_hz, led_resistor, led_resistor_power_w, nearest_e_series,
    opamp_bandwidth_hz, opamp_gain_inverting, opamp_gain_noninverting, opamp_output_difference,
    power_ratio_from_db, quality_factor_parallel, quality_factor_series, rc_charge_voltage,
    rc_cutoff_hz, rc_discharge_voltage, rc_highpass_gain, rc_highpass_phase_rad, rc_lowpass_gain,
    rc_lowpass_phase_rad, rc_time_constant, rc_time_to_voltage, reactance_capacitor,
    reactance_inductor, rl_cutoff_hz, rl_time_constant, timer_555_astable, timer_555_monostable,
    watt_from_dbm,
};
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
    let [a, b, c, d] = [
        v.first().copied(),
        v.get(1).copied(),
        v.get(2).copied(),
        v.get(3).copied(),
    ];
    let missing = || Error::NoValue {
        input: "fixture arguments",
    };
    Ok(match name {
        "led_resistor" => vec![led_resistor(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "led_resistor_power_w" => vec![led_resistor_power_w(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "timer_555_astable" => astable(timer_555_astable(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?),
        "timer_555_monostable" => vec![timer_555_monostable(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "opamp_gain_inverting" => vec![opamp_gain_inverting(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "opamp_gain_noninverting" => vec![opamp_gain_noninverting(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "opamp_output_difference" => vec![opamp_output_difference(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "opamp_bandwidth_hz" => vec![opamp_bandwidth_hz(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "db_from_power_ratio" => vec![db_from_power_ratio(a.ok_or_else(missing)?)?],
        "db_from_amplitude_ratio" => vec![db_from_amplitude_ratio(a.ok_or_else(missing)?)?],
        "power_ratio_from_db" => vec![power_ratio_from_db(a.ok_or_else(missing)?)?],
        "amplitude_ratio_from_db" => vec![amplitude_ratio_from_db(a.ok_or_else(missing)?)?],
        "dbm_from_watt" => vec![dbm_from_watt(a.ok_or_else(missing)?)?],
        "watt_from_dbm" => vec![watt_from_dbm(a.ok_or_else(missing)?)?],
        "battery_life_h" => vec![battery_life_h(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "reactance_capacitor" => vec![reactance_capacitor(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "reactance_inductor" => vec![reactance_inductor(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "impedance_rlc_series" => z(impedance_rlc_series(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
            d.ok_or_else(missing)?,
        )?),
        "impedance_rlc_parallel" => z(impedance_rlc_parallel(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
            d.ok_or_else(missing)?,
        )?),
        "rc_time_constant" => vec![rc_time_constant(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "rl_time_constant" => vec![rl_time_constant(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "rc_charge_voltage" => vec![rc_charge_voltage(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
            d.ok_or_else(missing)?,
        )?],
        "rc_discharge_voltage" => vec![rc_discharge_voltage(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
            d.ok_or_else(missing)?,
        )?],
        "rc_time_to_voltage" => vec![rc_time_to_voltage(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
            d.ok_or_else(missing)?,
        )?],
        "rc_cutoff_hz" => vec![rc_cutoff_hz(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "rl_cutoff_hz" => vec![rl_cutoff_hz(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "rc_lowpass_gain" => vec![rc_lowpass_gain(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "rc_highpass_gain" => vec![rc_highpass_gain(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "rc_lowpass_phase_rad" => vec![rc_lowpass_phase_rad(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "rc_highpass_phase_rad" => vec![rc_highpass_phase_rad(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "lc_resonance_hz" => vec![lc_resonance_hz(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "quality_factor_series" => vec![quality_factor_series(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "quality_factor_parallel" => vec![quality_factor_parallel(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
            c.ok_or_else(missing)?,
        )?],
        "bandwidth_hz" => vec![bandwidth_hz(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "capacitor_energy_j" => vec![capacitor_energy_j(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        "inductor_energy_j" => vec![inductor_energy_j(
            a.ok_or_else(missing)?,
            b.ok_or_else(missing)?,
        )?],
        _ => {
            return Err(Error::NoValue {
                input: "fixture function",
            });
        }
    })
}

fn nums(s: &str) -> Result<Vec<f64>, std::num::ParseFloatError> {
    s.split_whitespace().map(str::parse).collect()
}

fn rel(got: f64, want: f64) -> f64 {
    if got.to_bits() == want.to_bits() {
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

fn main() -> Result<(), Box<dyn core::error::Error>> {
    use std::io::Write;
    let mut stdout = std::io::stdout().lock();
    let mut map = BTreeMap::new();
    for line in LED.lines().chain(REACT.lines()) {
        let f: Vec<&str> = line.split('\t').collect();
        let [kind, name, inputs, expected, ..] = f.as_slice() else {
            continue;
        };
        if *kind != "fn" {
            continue;
        }
        let want = nums(expected)?;
        let got = eval(name, &nums(inputs)?)?;
        let err = got
            .iter()
            .zip(&want)
            .map(|(g, w)| rel(*g, *w))
            .fold(0.0, f64::max);
        note(&mut map, name, err);
    }
    for line in ESERIES.lines().filter(|l| l.starts_with("case\t")) {
        let f: Vec<&str> = line.split('\t').collect();
        let [_, name, value, below, above, nearest] = f.as_slice() else {
            return Err("invalid series fixture".into());
        };
        let (s, v) = (series_of(name), value.parse::<f64>()?);
        let pairs = [
            ("e_series_below", e_series_below(v, s)?, *below),
            ("e_series_above", e_series_above(v, s)?, *above),
            ("nearest_e_series", nearest_e_series(v, s)?, *nearest),
        ];
        for (name, got, want) in pairs {
            note(&mut map, name, rel(got, want.parse()?));
        }
    }
    for (name, (cases, err)) in map {
        writeln!(stdout, "{name} {cases} {err:e}")?;
    }
    Ok(())
}
