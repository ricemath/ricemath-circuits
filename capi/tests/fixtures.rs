//! Replays the fixtures of `tests/data` through the C exports and compares the bits with the Rust results.

#[cfg(test)]
mod fixtures {
use capi::{RmCircuitsDetail, RmCircuitsMeasured, RmCircuitsUncertain};
use core::ptr;
use ricemath_circuits::Measured;
use ricemath_circuits_capi as capi;

const FILES: [&str; 3] = [
    include_str!("../../tests/data/reactance.tsv"),
    include_str!("../../tests/data/networks.tsv"),
    include_str!("../../tests/data/led_timer.tsv"),
];

const NAMES: &[&str] = &[
    "reactance_capacitor",
    "reactance_inductor",
    "rc_time_constant",
    "rl_time_constant",
    "rc_charge_voltage",
    "rc_discharge_voltage",
    "rc_time_to_voltage",
    "rc_cutoff_hz",
    "rl_cutoff_hz",
    "rc_lowpass_gain",
    "rc_highpass_gain",
    "rc_lowpass_phase_rad",
    "rc_highpass_phase_rad",
    "lc_resonance_hz",
    "quality_factor_series",
    "quality_factor_parallel",
    "bandwidth_hz",
    "capacitor_energy_j",
    "inductor_energy_j",
    "ohms_law_voltage",
    "ohms_law_current",
    "ohms_law_resistance",
    "power_from_voltage",
    "power_from_current",
    "voltage_divider",
    "current_divider",
    "voltage_divider_loaded",
    "wheatstone_voltage",
    "wheatstone_unknown",
    "awg_from_diameter_mm",
    "wire_resistance",
    "led_resistor",
    "led_resistor_power_w",
    "timer_555_monostable",
    "opamp_gain_inverting",
    "opamp_gain_noninverting",
    "opamp_output_difference",
    "opamp_bandwidth_hz",
    "db_from_power_ratio",
    "db_from_amplitude_ratio",
    "power_ratio_from_db",
    "amplitude_ratio_from_db",
    "dbm_from_watt",
    "watt_from_dbm",
    "battery_life_h",
];

fn m(value: f64, std_dev: f64) -> RmCircuitsMeasured {
    RmCircuitsMeasured { value, std_dev }
}

fn rows() -> Vec<(String, Vec<f64>)> {
    let mut v = Vec::new();
    for f in FILES {
        for line in f.lines().filter(|l| !l.starts_with('#')) {
            let c: Vec<&str> = line.split('\t').collect();
            if c[0] == "fn" && NAMES.contains(&c[1]) {
                v.push((
                    c[1].to_string(),
                    c[2].split_whitespace()
                        .map(|x| x.parse().unwrap())
                        .collect(),
                ));
            }
        }
    }
    v
}

unsafe fn c_plain(name: &str, v: &[f64]) -> (i32, f64) {
    let mut out = f64::from_bits(0x7ff8_dead_beef_0001);
    // SAFETY: fixture inputs and output buffers remain valid for each C call.
    let status = unsafe {
        match name {
            "reactance_capacitor" => {
                capi::rm_circuits_reactance_capacitor(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "reactance_inductor" => {
                capi::rm_circuits_reactance_inductor(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rc_time_constant" => {
                capi::rm_circuits_rc_time_constant(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rl_time_constant" => {
                capi::rm_circuits_rl_time_constant(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rc_charge_voltage" => capi::rm_circuits_rc_charge_voltage(
                v[0],
                v[1],
                v[2],
                v[3],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "rc_discharge_voltage" => capi::rm_circuits_rc_discharge_voltage(
                v[0],
                v[1],
                v[2],
                v[3],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "rc_time_to_voltage" => capi::rm_circuits_rc_time_to_voltage(
                v[0],
                v[1],
                v[2],
                v[3],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "rc_cutoff_hz" => capi::rm_circuits_rc_cutoff_hz(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut()),
            "rl_cutoff_hz" => capi::rm_circuits_rl_cutoff_hz(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut()),
            "rc_lowpass_gain" => {
                capi::rm_circuits_rc_lowpass_gain(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rc_highpass_gain" => {
                capi::rm_circuits_rc_highpass_gain(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rc_lowpass_phase_rad" => {
                capi::rm_circuits_rc_lowpass_phase_rad(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "rc_highpass_phase_rad" => {
                capi::rm_circuits_rc_highpass_phase_rad(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "lc_resonance_hz" => {
                capi::rm_circuits_lc_resonance_hz(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "quality_factor_series" => {
                capi::rm_circuits_quality_factor_series(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "quality_factor_parallel" => capi::rm_circuits_quality_factor_parallel(
                v[0],
                v[1],
                v[2],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "bandwidth_hz" => capi::rm_circuits_bandwidth_hz(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut()),
            "capacitor_energy_j" => {
                capi::rm_circuits_capacitor_energy_j(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "inductor_energy_j" => {
                capi::rm_circuits_inductor_energy_j(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "ohms_law_voltage" => {
                capi::rm_circuits_ohms_law_voltage(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "ohms_law_current" => {
                capi::rm_circuits_ohms_law_current(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "ohms_law_resistance" => {
                capi::rm_circuits_ohms_law_resistance(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "power_from_voltage" => {
                capi::rm_circuits_power_from_voltage(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "power_from_current" => {
                capi::rm_circuits_power_from_current(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "voltage_divider" => {
                capi::rm_circuits_voltage_divider(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "current_divider" => {
                capi::rm_circuits_current_divider(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "voltage_divider_loaded" => capi::rm_circuits_voltage_divider_loaded(
                v[0],
                v[1],
                v[2],
                v[3],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "wheatstone_voltage" => capi::rm_circuits_wheatstone_voltage(
                v[0],
                v[1],
                v[2],
                v[3],
                v[4],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "wheatstone_unknown" => {
                capi::rm_circuits_wheatstone_unknown(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "awg_from_diameter_mm" => {
                capi::rm_circuits_awg_from_diameter_mm(v[0], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "wire_resistance" => {
                capi::rm_circuits_wire_resistance(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "led_resistor" => {
                capi::rm_circuits_led_resistor(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "led_resistor_power_w" => {
                capi::rm_circuits_led_resistor_power_w(v[0], v[1], v[2], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "timer_555_monostable" => {
                capi::rm_circuits_timer_555_monostable(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "opamp_gain_inverting" => {
                capi::rm_circuits_opamp_gain_inverting(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "opamp_gain_noninverting" => {
                capi::rm_circuits_opamp_gain_noninverting(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "opamp_output_difference" => capi::rm_circuits_opamp_output_difference(
                v[0],
                v[1],
                v[2],
                ptr::from_mut(&mut out),
                ptr::null_mut(),
            ),
            "opamp_bandwidth_hz" => {
                capi::rm_circuits_opamp_bandwidth_hz(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "db_from_power_ratio" => {
                capi::rm_circuits_db_from_power_ratio(v[0], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "db_from_amplitude_ratio" => {
                capi::rm_circuits_db_from_amplitude_ratio(v[0], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "power_ratio_from_db" => {
                capi::rm_circuits_power_ratio_from_db(v[0], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "amplitude_ratio_from_db" => {
                capi::rm_circuits_amplitude_ratio_from_db(v[0], ptr::from_mut(&mut out), ptr::null_mut())
            }
            "dbm_from_watt" => capi::rm_circuits_dbm_from_watt(v[0], ptr::from_mut(&mut out), ptr::null_mut()),
            "watt_from_dbm" => capi::rm_circuits_watt_from_dbm(v[0], ptr::from_mut(&mut out), ptr::null_mut()),
            "battery_life_h" => {
                capi::rm_circuits_battery_life_h(v[0], v[1], ptr::from_mut(&mut out), ptr::null_mut())
            }
            _ => panic!("{name}"),
        }
    };
    (status, out)
}

fn r_plain(name: &str, v: &[f64]) -> Option<f64> {
    match name {
        "reactance_capacitor" => ricemath_circuits::reactance_capacitor(v[0], v[1]).ok(),
        "reactance_inductor" => ricemath_circuits::reactance_inductor(v[0], v[1]).ok(),
        "rc_time_constant" => ricemath_circuits::rc_time_constant(v[0], v[1]).ok(),
        "rl_time_constant" => ricemath_circuits::rl_time_constant(v[0], v[1]).ok(),
        "rc_charge_voltage" => ricemath_circuits::rc_charge_voltage(v[0], v[1], v[2], v[3]).ok(),
        "rc_discharge_voltage" => {
            ricemath_circuits::rc_discharge_voltage(v[0], v[1], v[2], v[3]).ok()
        }
        "rc_time_to_voltage" => ricemath_circuits::rc_time_to_voltage(v[0], v[1], v[2], v[3]).ok(),
        "rc_cutoff_hz" => ricemath_circuits::rc_cutoff_hz(v[0], v[1]).ok(),
        "rl_cutoff_hz" => ricemath_circuits::rl_cutoff_hz(v[0], v[1]).ok(),
        "rc_lowpass_gain" => ricemath_circuits::rc_lowpass_gain(v[0], v[1], v[2]).ok(),
        "rc_highpass_gain" => ricemath_circuits::rc_highpass_gain(v[0], v[1], v[2]).ok(),
        "rc_lowpass_phase_rad" => ricemath_circuits::rc_lowpass_phase_rad(v[0], v[1], v[2]).ok(),
        "rc_highpass_phase_rad" => ricemath_circuits::rc_highpass_phase_rad(v[0], v[1], v[2]).ok(),
        "lc_resonance_hz" => ricemath_circuits::lc_resonance_hz(v[0], v[1]).ok(),
        "quality_factor_series" => ricemath_circuits::quality_factor_series(v[0], v[1], v[2]).ok(),
        "quality_factor_parallel" => {
            ricemath_circuits::quality_factor_parallel(v[0], v[1], v[2]).ok()
        }
        "bandwidth_hz" => ricemath_circuits::bandwidth_hz(v[0], v[1]).ok(),
        "capacitor_energy_j" => ricemath_circuits::capacitor_energy_j(v[0], v[1]).ok(),
        "inductor_energy_j" => ricemath_circuits::inductor_energy_j(v[0], v[1]).ok(),
        "ohms_law_voltage" => ricemath_circuits::ohms_law_voltage(v[0], v[1]).ok(),
        "ohms_law_current" => ricemath_circuits::ohms_law_current(v[0], v[1]).ok(),
        "ohms_law_resistance" => ricemath_circuits::ohms_law_resistance(v[0], v[1]).ok(),
        "power_from_voltage" => ricemath_circuits::power_from_voltage(v[0], v[1]).ok(),
        "power_from_current" => ricemath_circuits::power_from_current(v[0], v[1]).ok(),
        "voltage_divider" => ricemath_circuits::voltage_divider(v[0], v[1], v[2]).ok(),
        "current_divider" => ricemath_circuits::current_divider(v[0], v[1], v[2]).ok(),
        "voltage_divider_loaded" => {
            ricemath_circuits::voltage_divider_loaded(v[0], v[1], v[2], v[3]).ok()
        }
        "wheatstone_voltage" => {
            ricemath_circuits::wheatstone_voltage(v[0], v[1], v[2], v[3], v[4]).ok()
        }
        "wheatstone_unknown" => ricemath_circuits::wheatstone_unknown(v[0], v[1], v[2]).ok(),
        "awg_from_diameter_mm" => ricemath_circuits::awg_from_diameter_mm(v[0]).ok(),
        "wire_resistance" => ricemath_circuits::wire_resistance(v[0], v[1], v[2]).ok(),
        "led_resistor" => ricemath_circuits::led_resistor(v[0], v[1], v[2]).ok(),
        "led_resistor_power_w" => ricemath_circuits::led_resistor_power_w(v[0], v[1], v[2]).ok(),
        "timer_555_monostable" => ricemath_circuits::timer_555_monostable(v[0], v[1]).ok(),
        "opamp_gain_inverting" => ricemath_circuits::opamp_gain_inverting(v[0], v[1]).ok(),
        "opamp_gain_noninverting" => ricemath_circuits::opamp_gain_noninverting(v[0], v[1]).ok(),
        "opamp_output_difference" => {
            ricemath_circuits::opamp_output_difference(v[0], v[1], v[2]).ok()
        }
        "opamp_bandwidth_hz" => ricemath_circuits::opamp_bandwidth_hz(v[0], v[1]).ok(),
        "db_from_power_ratio" => ricemath_circuits::db_from_power_ratio(v[0]).ok(),
        "db_from_amplitude_ratio" => ricemath_circuits::db_from_amplitude_ratio(v[0]).ok(),
        "power_ratio_from_db" => ricemath_circuits::power_ratio_from_db(v[0]).ok(),
        "amplitude_ratio_from_db" => ricemath_circuits::amplitude_ratio_from_db(v[0]).ok(),
        "dbm_from_watt" => ricemath_circuits::dbm_from_watt(v[0]).ok(),
        "watt_from_dbm" => ricemath_circuits::watt_from_dbm(v[0]).ok(),
        "battery_life_h" => ricemath_circuits::battery_life_h(v[0], v[1]).ok(),
        _ => panic!("{name}"),
    }
}

unsafe fn c_u(
    name: &str,
    v: &[f64],
    s: &[f64],
    d: *mut RmCircuitsDetail,
) -> (
    i32,
    RmCircuitsUncertain,
    Option<ricemath_circuits::Uncertain<f64>>,
) {
    let mut u = RmCircuitsUncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: -1,
    };
    // SAFETY: fixture inputs and output buffers remain valid for each C call.
    let (st, r) = unsafe {
        match name {
            "reactance_capacitor" => (
                capi::rm_circuits_reactance_capacitor_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::reactance_capacitor_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "reactance_inductor" => (
                capi::rm_circuits_reactance_inductor_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::reactance_inductor_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "rc_time_constant" => (
                capi::rm_circuits_rc_time_constant_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::rc_time_constant_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "rl_time_constant" => (
                capi::rm_circuits_rl_time_constant_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::rl_time_constant_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "rc_charge_voltage" => (
                capi::rm_circuits_rc_charge_voltage_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    m(v[3], s[3]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_charge_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                    Measured::new(v[3], s[3]).unwrap(),
                )
                .ok(),
            ),
            "rc_discharge_voltage" => (
                capi::rm_circuits_rc_discharge_voltage_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    m(v[3], s[3]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_discharge_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                    Measured::new(v[3], s[3]).unwrap(),
                )
                .ok(),
            ),
            "rc_time_to_voltage" => (
                capi::rm_circuits_rc_time_to_voltage_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    m(v[3], s[3]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_time_to_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                    Measured::new(v[3], s[3]).unwrap(),
                )
                .ok(),
            ),
            "rc_cutoff_hz" => (
                capi::rm_circuits_rc_cutoff_hz_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::rc_cutoff_hz_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "rl_cutoff_hz" => (
                capi::rm_circuits_rl_cutoff_hz_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::rl_cutoff_hz_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "rc_lowpass_gain" => (
                capi::rm_circuits_rc_lowpass_gain_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_lowpass_gain_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "rc_highpass_gain" => (
                capi::rm_circuits_rc_highpass_gain_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_highpass_gain_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "rc_lowpass_phase_rad" => (
                capi::rm_circuits_rc_lowpass_phase_rad_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_lowpass_phase_rad_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "rc_highpass_phase_rad" => (
                capi::rm_circuits_rc_highpass_phase_rad_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::rc_highpass_phase_rad_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "lc_resonance_hz" => (
                capi::rm_circuits_lc_resonance_hz_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::lc_resonance_hz_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "quality_factor_series" => (
                capi::rm_circuits_quality_factor_series_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::quality_factor_series_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "quality_factor_parallel" => (
                capi::rm_circuits_quality_factor_parallel_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::quality_factor_parallel_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "bandwidth_hz" => (
                capi::rm_circuits_bandwidth_hz_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::bandwidth_hz_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "capacitor_energy_j" => (
                capi::rm_circuits_capacitor_energy_j_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::capacitor_energy_j_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "inductor_energy_j" => (
                capi::rm_circuits_inductor_energy_j_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::inductor_energy_j_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "ohms_law_voltage" => (
                capi::rm_circuits_ohms_law_voltage_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::ohms_law_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "ohms_law_current" => (
                capi::rm_circuits_ohms_law_current_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::ohms_law_current_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "ohms_law_resistance" => (
                capi::rm_circuits_ohms_law_resistance_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::ohms_law_resistance_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "power_from_voltage" => (
                capi::rm_circuits_power_from_voltage_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::power_from_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "power_from_current" => (
                capi::rm_circuits_power_from_current_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::power_from_current_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "voltage_divider" => (
                capi::rm_circuits_voltage_divider_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::voltage_divider_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "current_divider" => (
                capi::rm_circuits_current_divider_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::current_divider_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "voltage_divider_loaded" => (
                capi::rm_circuits_voltage_divider_loaded_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    m(v[3], s[3]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::voltage_divider_loaded_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                    Measured::new(v[3], s[3]).unwrap(),
                )
                .ok(),
            ),
            "wheatstone_voltage" => (
                capi::rm_circuits_wheatstone_voltage_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    m(v[3], s[3]),
                    m(v[4], s[4]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::wheatstone_voltage_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                    Measured::new(v[3], s[3]).unwrap(),
                    Measured::new(v[4], s[4]).unwrap(),
                )
                .ok(),
            ),
            "wheatstone_unknown" => (
                capi::rm_circuits_wheatstone_unknown_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::wheatstone_unknown_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "awg_from_diameter_mm" => (
                capi::rm_circuits_awg_from_diameter_mm_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::awg_from_diameter_mm_u(Measured::new(v[0], s[0]).unwrap()).ok(),
            ),
            "wire_resistance" => (
                capi::rm_circuits_wire_resistance_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::wire_resistance_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "led_resistor" => (
                capi::rm_circuits_led_resistor_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::led_resistor_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "led_resistor_power_w" => (
                capi::rm_circuits_led_resistor_power_w_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::led_resistor_power_w_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "timer_555_monostable" => (
                capi::rm_circuits_timer_555_monostable_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::timer_555_monostable_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "opamp_gain_inverting" => (
                capi::rm_circuits_opamp_gain_inverting_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::opamp_gain_inverting_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "opamp_gain_noninverting" => (
                capi::rm_circuits_opamp_gain_noninverting_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::opamp_gain_noninverting_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "opamp_output_difference" => (
                capi::rm_circuits_opamp_output_difference_u(
                    m(v[0], s[0]),
                    m(v[1], s[1]),
                    m(v[2], s[2]),
                    ptr::from_mut(&mut u),
                    d,
                ),
                ricemath_circuits::opamp_output_difference_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                    Measured::new(v[2], s[2]).unwrap(),
                )
                .ok(),
            ),
            "opamp_bandwidth_hz" => (
                capi::rm_circuits_opamp_bandwidth_hz_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::opamp_bandwidth_hz_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            "db_from_power_ratio" => (
                capi::rm_circuits_db_from_power_ratio_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::db_from_power_ratio_u(Measured::new(v[0], s[0]).unwrap()).ok(),
            ),
            "db_from_amplitude_ratio" => (
                capi::rm_circuits_db_from_amplitude_ratio_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::db_from_amplitude_ratio_u(Measured::new(v[0], s[0]).unwrap())
                    .ok(),
            ),
            "power_ratio_from_db" => (
                capi::rm_circuits_power_ratio_from_db_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::power_ratio_from_db_u(Measured::new(v[0], s[0]).unwrap()).ok(),
            ),
            "amplitude_ratio_from_db" => (
                capi::rm_circuits_amplitude_ratio_from_db_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::amplitude_ratio_from_db_u(Measured::new(v[0], s[0]).unwrap())
                    .ok(),
            ),
            "dbm_from_watt" => (
                capi::rm_circuits_dbm_from_watt_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::dbm_from_watt_u(Measured::new(v[0], s[0]).unwrap()).ok(),
            ),
            "watt_from_dbm" => (
                capi::rm_circuits_watt_from_dbm_u(m(v[0], s[0]), ptr::from_mut(&mut u), d),
                ricemath_circuits::watt_from_dbm_u(Measured::new(v[0], s[0]).unwrap()).ok(),
            ),
            "battery_life_h" => (
                capi::rm_circuits_battery_life_h_u(m(v[0], s[0]), m(v[1], s[1]), ptr::from_mut(&mut u), d),
                ricemath_circuits::battery_life_h_u(
                    Measured::new(v[0], s[0]).unwrap(),
                    Measured::new(v[1], s[1]).unwrap(),
                )
                .ok(),
            ),
            _ => panic!("{name}"),
        }
    };
    (st, u, r)
}

unsafe fn c_p(
    name: &str,
    v: &[f64],
    s: &[f64],
    d: *mut RmCircuitsDetail,
) -> (
    i32,
    RmCircuitsUncertain,
    Vec<f64>,
    Option<(ricemath_circuits::Uncertain<f64>, Vec<f64>)>,
) {
    let mut u = RmCircuitsUncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: -1,
    };
    let mut g = vec![0.0; v.len()];
    // SAFETY: fixture inputs and output buffers remain valid for each C call.
    let (st, r) = unsafe {
        match name {
            "reactance_capacitor" => (
                capi::rm_circuits_reactance_capacitor_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::reactance_capacitor_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "reactance_inductor" => (
                capi::rm_circuits_reactance_inductor_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::reactance_inductor_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_time_constant" => (
                capi::rm_circuits_rc_time_constant_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_time_constant_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rl_time_constant" => (
                capi::rm_circuits_rl_time_constant_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rl_time_constant_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_charge_voltage" => (
                capi::rm_circuits_rc_charge_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_charge_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_discharge_voltage" => (
                capi::rm_circuits_rc_discharge_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_discharge_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_time_to_voltage" => (
                capi::rm_circuits_rc_time_to_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_time_to_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_cutoff_hz" => (
                capi::rm_circuits_rc_cutoff_hz_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_cutoff_hz_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rl_cutoff_hz" => (
                capi::rm_circuits_rl_cutoff_hz_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rl_cutoff_hz_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_lowpass_gain" => (
                capi::rm_circuits_rc_lowpass_gain_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_lowpass_gain_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_highpass_gain" => (
                capi::rm_circuits_rc_highpass_gain_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_highpass_gain_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_lowpass_phase_rad" => (
                capi::rm_circuits_rc_lowpass_phase_rad_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_lowpass_phase_rad_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "rc_highpass_phase_rad" => (
                capi::rm_circuits_rc_highpass_phase_rad_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::rc_highpass_phase_rad_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "lc_resonance_hz" => (
                capi::rm_circuits_lc_resonance_hz_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::lc_resonance_hz_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "quality_factor_series" => (
                capi::rm_circuits_quality_factor_series_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::quality_factor_series_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "quality_factor_parallel" => (
                capi::rm_circuits_quality_factor_parallel_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::quality_factor_parallel_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "bandwidth_hz" => (
                capi::rm_circuits_bandwidth_hz_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::bandwidth_hz_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "capacitor_energy_j" => (
                capi::rm_circuits_capacitor_energy_j_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::capacitor_energy_j_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "inductor_energy_j" => (
                capi::rm_circuits_inductor_energy_j_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::inductor_energy_j_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "ohms_law_voltage" => (
                capi::rm_circuits_ohms_law_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::ohms_law_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "ohms_law_current" => (
                capi::rm_circuits_ohms_law_current_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::ohms_law_current_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "ohms_law_resistance" => (
                capi::rm_circuits_ohms_law_resistance_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::ohms_law_resistance_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "power_from_voltage" => (
                capi::rm_circuits_power_from_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::power_from_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "power_from_current" => (
                capi::rm_circuits_power_from_current_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::power_from_current_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "voltage_divider" => (
                capi::rm_circuits_voltage_divider_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::voltage_divider_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "current_divider" => (
                capi::rm_circuits_current_divider_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::current_divider_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "voltage_divider_loaded" => (
                capi::rm_circuits_voltage_divider_loaded_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::voltage_divider_loaded_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "wheatstone_voltage" => (
                capi::rm_circuits_wheatstone_voltage_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::wheatstone_voltage_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "wheatstone_unknown" => (
                capi::rm_circuits_wheatstone_unknown_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::wheatstone_unknown_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "awg_from_diameter_mm" => (
                capi::rm_circuits_awg_from_diameter_mm_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::awg_from_diameter_mm_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "wire_resistance" => (
                capi::rm_circuits_wire_resistance_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::wire_resistance_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "led_resistor" => (
                capi::rm_circuits_led_resistor_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::led_resistor_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "led_resistor_power_w" => (
                capi::rm_circuits_led_resistor_power_w_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::led_resistor_power_w_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "timer_555_monostable" => (
                capi::rm_circuits_timer_555_monostable_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::timer_555_monostable_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "opamp_gain_inverting" => (
                capi::rm_circuits_opamp_gain_inverting_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::opamp_gain_inverting_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "opamp_gain_noninverting" => (
                capi::rm_circuits_opamp_gain_noninverting_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::opamp_gain_noninverting_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "opamp_output_difference" => (
                capi::rm_circuits_opamp_output_difference_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::opamp_output_difference_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "opamp_bandwidth_hz" => (
                capi::rm_circuits_opamp_bandwidth_hz_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::opamp_bandwidth_hz_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "db_from_power_ratio" => (
                capi::rm_circuits_db_from_power_ratio_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::db_from_power_ratio_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "db_from_amplitude_ratio" => (
                capi::rm_circuits_db_from_amplitude_ratio_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::db_from_amplitude_ratio_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "power_ratio_from_db" => (
                capi::rm_circuits_power_ratio_from_db_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::power_ratio_from_db_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "amplitude_ratio_from_db" => (
                capi::rm_circuits_amplitude_ratio_from_db_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::amplitude_ratio_from_db_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "dbm_from_watt" => (
                capi::rm_circuits_dbm_from_watt_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::dbm_from_watt_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "watt_from_dbm" => (
                capi::rm_circuits_watt_from_dbm_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::watt_from_dbm_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            "battery_life_h" => (
                capi::rm_circuits_battery_life_h_propagate(
                    v.as_ptr(),
                    s.as_ptr(),
                    ptr::null(),
                    ptr::from_mut(&mut u),
                    g.as_mut_ptr(),
                    d,
                ),
                ricemath_circuits::battery_life_h_propagate(
                    &v.try_into().unwrap(),
                    &s.try_into().unwrap(),
                    None,
                )
                .ok()
                .map(|p| (p.output, p.gradient.to_vec())),
            ),
            _ => panic!("{name}"),
        }
    };
    (st, u, g, r)
}

#[test]
fn plain_results_have_the_same_bits() {
    let rows = rows();
    assert!(rows.len() > 100);
    for (name, v) in &rows {
        // SAFETY: fixture inputs and output buffers remain valid for each C call.
        let (status, out) = unsafe { c_plain(name, v) };
        match r_plain(name, v) {
            Some(x) => {
                assert_eq!(status, 0, "{name}");
                assert_eq!(out.to_bits(), x.to_bits(), "{name} {v:?}");
            }
            None => {
                assert_eq!(status, 1, "{name}");
                assert_eq!(
                    out.to_bits(),
                    0x7ff8_dead_beef_0001,
                    "{name}: output changed on error"
                );
            }
        }
    }
}

#[test]
fn u_and_propagate_results_have_the_same_bits() {
    for (name, v) in rows() {
        let s: Vec<f64> = v.iter().map(|x| x.abs() * 1e-3).collect();
        // SAFETY: fixture inputs and output buffers remain valid for each C call.
        let (st, u, r) = unsafe { c_u(&name, &v, &s, ptr::null_mut()) };
        if let Some(r) = r {
            assert_eq!(st, 0, "{name}");
            assert_eq!(u.value.to_bits(), r.value.to_bits(), "{name}");
            assert_eq!(u.std_dev.to_bits(), r.std_dev.to_bits(), "{name}");
        } else {
            assert_ne!(st, 0, "{name}");
            assert_eq!(u.warning, -1, "{name}: output changed on error");
        }
        // SAFETY: fixture inputs and output buffers remain valid for each C call.
        let (st, u, g, r) = unsafe { c_p(&name, &v, &s, ptr::null_mut()) };
        if let Some((o, grad)) = r {
            assert_eq!(st, 0, "{name}");
            assert_eq!(u.value.to_bits(), o.value.to_bits(), "{name}");
            assert_eq!(u.std_dev.to_bits(), o.std_dev.to_bits(), "{name}");
            for (a, b) in g.iter().zip(&grad) {
                assert_eq!(a.to_bits(), b.to_bits(), "{name}");
            }
        } else {
            assert_ne!(st, 0, "{name}");
        }
    }
}

#[test]
fn four_threads_give_the_same_results() {
    let rows = rows();
    let want: Vec<u64> = rows
        .iter()
        // SAFETY: fixture inputs and output buffers remain valid for each C call.
        .map(|(n, v)| unsafe { c_plain(n, v) }.1.to_bits())
        .collect();
    std::thread::scope(|scope| {
        for _ in 0..4 {
            scope.spawn(|| {
                for _ in 0..5 {
                    for ((n, v), w) in rows.iter().zip(&want) {
                        assert_eq!(unsafe { c_plain(n, v) }.1.to_bits(), *w);
                    }
                }
            });
        }
    });
}

#[test]
fn null_pointer_and_rejected_input_give_status_and_detail() {
    let mut d = RmCircuitsDetail {
        kind: -1,
        argument: [0; 32],
        reason: [0; 96],
    };
    let mut out = 7.0_f64;
    // SAFETY: fixture inputs and output buffers remain valid for each C call.
    unsafe {
        assert_eq!(
            capi::rm_circuits_led_resistor(5.0, 2.0, 0.02, ptr::null_mut(), ptr::from_mut(&mut d)),
            4
        );
        assert_eq!(d.kind, 4);
        assert_eq!(&d.argument[..3], b"out");
        assert_eq!(
            capi::rm_circuits_led_resistor(1.0, 2.0, 0.02, ptr::from_mut(&mut out), ptr::from_mut(&mut d)),
            1
        );
        assert_eq!(d.kind, 1);
        assert_eq!(&d.argument[..8], b"v_supply");
        assert_eq!(out.to_bits(), 7.0_f64.to_bits());
        assert_eq!(
            capi::rm_circuits_led_resistor(1.0, 2.0, 0.02, ptr::from_mut(&mut out), ptr::null_mut()),
            1
        );
        // overflow, length and null slices
        let (mut n, mut den) = (9_u64, 9_u64);
        let big = [u64::MAX, u64::MAX - 1, u64::MAX - 2];
        let st = capi::rm_circuits_parallel_exact(big.as_ptr(), 3, ptr::from_mut(&mut n), ptr::from_mut(&mut den), ptr::from_mut(&mut d));
        assert_eq!((st, n, den), (3, 9, 9));
        assert_eq!(
            capi::rm_circuits_parallel_exact(ptr::null(), 3, ptr::from_mut(&mut n), ptr::from_mut(&mut den), ptr::from_mut(&mut d)),
            4
        );
        assert_eq!(
            capi::rm_circuits_parallel_exact(big.as_ptr(), usize::MAX, ptr::from_mut(&mut n), ptr::from_mut(&mut den), ptr::from_mut(&mut d)),
            2
        );
        assert_eq!(
            capi::rm_circuits_series(big.as_ptr().cast(), 0, ptr::from_mut(&mut out), ptr::from_mut(&mut d)),
            1
        );
        let mut cap = 0_usize;
        let mut buf = [0_u16; 6];
        assert_eq!(
            capi::rm_circuits_e_series_values(1, buf.as_mut_ptr(), 4, ptr::from_mut(&mut cap), ptr::from_mut(&mut d)),
            2
        );
        assert_eq!((cap, buf), (6, [0; 6]));
        assert_eq!(
            capi::rm_circuits_e_series_values(1, buf.as_mut_ptr(), 6, ptr::from_mut(&mut cap), ptr::from_mut(&mut d)),
            0
        );
        assert_eq!(buf, [100, 150, 220, 330, 470, 680]);
        assert_eq!(
            capi::rm_circuits_e_series_values(9, buf.as_mut_ptr(), 6, ptr::from_mut(&mut cap), ptr::from_mut(&mut d)),
            1
        );
    }
}

#[test]
fn every_rust_function_has_a_c_export() {
    let lib = include_str!("../../src/lib.rs");
    let capi_src = include_str!("../src/lib.rs");
    let mut missing = Vec::new();
    for block in lib.split("pub use ").skip(1) {
        let list = block.split(';').next().unwrap();
        let Some(open) = list.find('{') else { continue };
        for item in list[open + 1..].split([',', '}']).map(str::trim) {
            let first = item.chars().next();
            if item.is_empty() || first.is_some_and(char::is_uppercase) {
                continue;
            }
            if !has_export(capi_src, item) {
                missing.push(item.to_string());
            }
        }
    }
    // `identity` is declared in lib.rs itself.
    assert!(has_export(capi_src, "identity"));
    assert!(missing.is_empty(), "no C export for: {missing:?}");
}

fn has_export(src: &str, name: &str) -> bool {
    let c = format!("rm_circuits_{name}");
    let flat: String = src.split_whitespace().collect::<Vec<_>>().join(" ");
    flat.contains(&format!("fn {c}("))
        || flat.contains(&format!("({c},"))
        || flat.contains(&format!("( {c},"))
        || flat.contains(&format!("{c}, "))
        || flat.contains(&format!(", {c}"))
}

}
