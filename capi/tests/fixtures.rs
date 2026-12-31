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

    type Uncertain = ricemath_circuits::Uncertain<f64>;
    type Propagated = (
        i32,
        RmCircuitsUncertain,
        Vec<f64>,
        Option<(Uncertain, Vec<f64>)>,
    );
    type MeasuredResult = (i32, RmCircuitsUncertain, Option<Uncertain>);

    struct Case {
        name: &'static str,
        plain: fn(&[f64]) -> (i32, f64),
        rust: fn(&[f64]) -> Option<f64>,
        measured: unsafe fn(&[f64], &[f64], *mut RmCircuitsDetail) -> MeasuredResult,
        propagated: unsafe fn(&[f64], &[f64], *mut RmCircuitsDetail) -> Propagated,
    }

    macro_rules! cases {
    ($(($name:literal, $n:literal, $c:ident, $cu:ident, $cp:ident,
        $r:ident, $ru:ident, $rp:ident, [$($x:ident),+])),+ $(,)?) => {
        const CASES: &[Case] = &[$(Case {
            name: $name,
            plain: |v| {
                let [$($x),+]: [f64; $n] = v.try_into().unwrap();
                let mut out = f64::from_bits(0x7ff8_dead_beef_0001);
                // SAFETY: only live local output storage and a null detail pointer are passed.
                let st = unsafe { capi::$c($($x,)+ ptr::from_mut(&mut out), ptr::null_mut()) };
                (st, out)
            },
            rust: |v| {
                let [$($x),+]: [f64; $n] = v.try_into().unwrap();
                ricemath_circuits::$r($($x),+).ok()
            },
            measured: |v, s, d| {
                let values: [f64; $n] = v.try_into().unwrap();
                let deviations: [f64; $n] = s.try_into().unwrap();
                let measured = core::array::from_fn::<_, $n, _>(|i| m(values[i], deviations[i]));
                let [$($x),+] = measured;
                let mut out = RmCircuitsUncertain { value: 0.0, std_dev: 0.0, warning: -1 };
                // SAFETY: output is live, and the caller provides a valid or null detail pointer.
                let st = unsafe { capi::$cu($($x,)+ ptr::from_mut(&mut out), d) };
                let [$($x),+] = measured.map(|x| Measured::new(x.value, x.std_dev).unwrap());
                let r = ricemath_circuits::$ru($($x),+).ok();
                (st, out, r)
            },
            propagated: |v, s, d| {
                let values: [f64; $n] = v.try_into().unwrap();
                let deviations: [f64; $n] = s.try_into().unwrap();
                let mut out = RmCircuitsUncertain { value: 0.0, std_dev: 0.0, warning: -1 };
                let mut gradient = vec![0.0; $n];
                // SAFETY: arrays have the required arity; outputs remain live for the call.
                let st = unsafe { capi::$cp(values.as_ptr(), deviations.as_ptr(), ptr::null(), ptr::from_mut(&mut out), gradient.as_mut_ptr(), d) };
                let r = ricemath_circuits::$rp(&values, &deviations, None).ok().map(|p| (p.output, p.gradient.to_vec()));
                (st, out, gradient, r)
            },
        }),+];
    };
}

    cases! {
        ("reactance_capacitor", 2, rm_circuits_reactance_capacitor, rm_circuits_reactance_capacitor_u, rm_circuits_reactance_capacitor_propagate, reactance_capacitor, reactance_capacitor_u, reactance_capacitor_propagate, [x0, x1]),
        ("reactance_inductor", 2, rm_circuits_reactance_inductor, rm_circuits_reactance_inductor_u, rm_circuits_reactance_inductor_propagate, reactance_inductor, reactance_inductor_u, reactance_inductor_propagate, [x0, x1]),
        ("rc_time_constant", 2, rm_circuits_rc_time_constant, rm_circuits_rc_time_constant_u, rm_circuits_rc_time_constant_propagate, rc_time_constant, rc_time_constant_u, rc_time_constant_propagate, [x0, x1]),
        ("rl_time_constant", 2, rm_circuits_rl_time_constant, rm_circuits_rl_time_constant_u, rm_circuits_rl_time_constant_propagate, rl_time_constant, rl_time_constant_u, rl_time_constant_propagate, [x0, x1]),
        ("rc_charge_voltage", 4, rm_circuits_rc_charge_voltage, rm_circuits_rc_charge_voltage_u, rm_circuits_rc_charge_voltage_propagate, rc_charge_voltage, rc_charge_voltage_u, rc_charge_voltage_propagate, [x0, x1, x2, x3]),
        ("rc_discharge_voltage", 4, rm_circuits_rc_discharge_voltage, rm_circuits_rc_discharge_voltage_u, rm_circuits_rc_discharge_voltage_propagate, rc_discharge_voltage, rc_discharge_voltage_u, rc_discharge_voltage_propagate, [x0, x1, x2, x3]),
        ("rc_time_to_voltage", 4, rm_circuits_rc_time_to_voltage, rm_circuits_rc_time_to_voltage_u, rm_circuits_rc_time_to_voltage_propagate, rc_time_to_voltage, rc_time_to_voltage_u, rc_time_to_voltage_propagate, [x0, x1, x2, x3]),
        ("rc_cutoff_hz", 2, rm_circuits_rc_cutoff_hz, rm_circuits_rc_cutoff_hz_u, rm_circuits_rc_cutoff_hz_propagate, rc_cutoff_hz, rc_cutoff_hz_u, rc_cutoff_hz_propagate, [x0, x1]),
        ("rl_cutoff_hz", 2, rm_circuits_rl_cutoff_hz, rm_circuits_rl_cutoff_hz_u, rm_circuits_rl_cutoff_hz_propagate, rl_cutoff_hz, rl_cutoff_hz_u, rl_cutoff_hz_propagate, [x0, x1]),
        ("rc_lowpass_gain", 3, rm_circuits_rc_lowpass_gain, rm_circuits_rc_lowpass_gain_u, rm_circuits_rc_lowpass_gain_propagate, rc_lowpass_gain, rc_lowpass_gain_u, rc_lowpass_gain_propagate, [x0, x1, x2]),
        ("rc_highpass_gain", 3, rm_circuits_rc_highpass_gain, rm_circuits_rc_highpass_gain_u, rm_circuits_rc_highpass_gain_propagate, rc_highpass_gain, rc_highpass_gain_u, rc_highpass_gain_propagate, [x0, x1, x2]),
        ("rc_lowpass_phase_rad", 3, rm_circuits_rc_lowpass_phase_rad, rm_circuits_rc_lowpass_phase_rad_u, rm_circuits_rc_lowpass_phase_rad_propagate, rc_lowpass_phase_rad, rc_lowpass_phase_rad_u, rc_lowpass_phase_rad_propagate, [x0, x1, x2]),
        ("rc_highpass_phase_rad", 3, rm_circuits_rc_highpass_phase_rad, rm_circuits_rc_highpass_phase_rad_u, rm_circuits_rc_highpass_phase_rad_propagate, rc_highpass_phase_rad, rc_highpass_phase_rad_u, rc_highpass_phase_rad_propagate, [x0, x1, x2]),
        ("lc_resonance_hz", 2, rm_circuits_lc_resonance_hz, rm_circuits_lc_resonance_hz_u, rm_circuits_lc_resonance_hz_propagate, lc_resonance_hz, lc_resonance_hz_u, lc_resonance_hz_propagate, [x0, x1]),
        ("quality_factor_series", 3, rm_circuits_quality_factor_series, rm_circuits_quality_factor_series_u, rm_circuits_quality_factor_series_propagate, quality_factor_series, quality_factor_series_u, quality_factor_series_propagate, [x0, x1, x2]),
        ("quality_factor_parallel", 3, rm_circuits_quality_factor_parallel, rm_circuits_quality_factor_parallel_u, rm_circuits_quality_factor_parallel_propagate, quality_factor_parallel, quality_factor_parallel_u, quality_factor_parallel_propagate, [x0, x1, x2]),
        ("bandwidth_hz", 2, rm_circuits_bandwidth_hz, rm_circuits_bandwidth_hz_u, rm_circuits_bandwidth_hz_propagate, bandwidth_hz, bandwidth_hz_u, bandwidth_hz_propagate, [x0, x1]),
        ("capacitor_energy_j", 2, rm_circuits_capacitor_energy_j, rm_circuits_capacitor_energy_j_u, rm_circuits_capacitor_energy_j_propagate, capacitor_energy_j, capacitor_energy_j_u, capacitor_energy_j_propagate, [x0, x1]),
        ("inductor_energy_j", 2, rm_circuits_inductor_energy_j, rm_circuits_inductor_energy_j_u, rm_circuits_inductor_energy_j_propagate, inductor_energy_j, inductor_energy_j_u, inductor_energy_j_propagate, [x0, x1]),
        ("ohms_law_voltage", 2, rm_circuits_ohms_law_voltage, rm_circuits_ohms_law_voltage_u, rm_circuits_ohms_law_voltage_propagate, ohms_law_voltage, ohms_law_voltage_u, ohms_law_voltage_propagate, [x0, x1]),
        ("ohms_law_current", 2, rm_circuits_ohms_law_current, rm_circuits_ohms_law_current_u, rm_circuits_ohms_law_current_propagate, ohms_law_current, ohms_law_current_u, ohms_law_current_propagate, [x0, x1]),
        ("ohms_law_resistance", 2, rm_circuits_ohms_law_resistance, rm_circuits_ohms_law_resistance_u, rm_circuits_ohms_law_resistance_propagate, ohms_law_resistance, ohms_law_resistance_u, ohms_law_resistance_propagate, [x0, x1]),
        ("power_from_voltage", 2, rm_circuits_power_from_voltage, rm_circuits_power_from_voltage_u, rm_circuits_power_from_voltage_propagate, power_from_voltage, power_from_voltage_u, power_from_voltage_propagate, [x0, x1]),
        ("power_from_current", 2, rm_circuits_power_from_current, rm_circuits_power_from_current_u, rm_circuits_power_from_current_propagate, power_from_current, power_from_current_u, power_from_current_propagate, [x0, x1]),
        ("voltage_divider", 3, rm_circuits_voltage_divider, rm_circuits_voltage_divider_u, rm_circuits_voltage_divider_propagate, voltage_divider, voltage_divider_u, voltage_divider_propagate, [x0, x1, x2]),
        ("current_divider", 3, rm_circuits_current_divider, rm_circuits_current_divider_u, rm_circuits_current_divider_propagate, current_divider, current_divider_u, current_divider_propagate, [x0, x1, x2]),
        ("voltage_divider_loaded", 4, rm_circuits_voltage_divider_loaded, rm_circuits_voltage_divider_loaded_u, rm_circuits_voltage_divider_loaded_propagate, voltage_divider_loaded, voltage_divider_loaded_u, voltage_divider_loaded_propagate, [x0, x1, x2, x3]),
        ("wheatstone_voltage", 5, rm_circuits_wheatstone_voltage, rm_circuits_wheatstone_voltage_u, rm_circuits_wheatstone_voltage_propagate, wheatstone_voltage, wheatstone_voltage_u, wheatstone_voltage_propagate, [x0, x1, x2, x3, x4]),
        ("wheatstone_unknown", 3, rm_circuits_wheatstone_unknown, rm_circuits_wheatstone_unknown_u, rm_circuits_wheatstone_unknown_propagate, wheatstone_unknown, wheatstone_unknown_u, wheatstone_unknown_propagate, [x0, x1, x2]),
        ("awg_from_diameter_mm", 1, rm_circuits_awg_from_diameter_mm, rm_circuits_awg_from_diameter_mm_u, rm_circuits_awg_from_diameter_mm_propagate, awg_from_diameter_mm, awg_from_diameter_mm_u, awg_from_diameter_mm_propagate, [x0]),
        ("wire_resistance", 3, rm_circuits_wire_resistance, rm_circuits_wire_resistance_u, rm_circuits_wire_resistance_propagate, wire_resistance, wire_resistance_u, wire_resistance_propagate, [x0, x1, x2]),
        ("led_resistor", 3, rm_circuits_led_resistor, rm_circuits_led_resistor_u, rm_circuits_led_resistor_propagate, led_resistor, led_resistor_u, led_resistor_propagate, [x0, x1, x2]),
        ("led_resistor_power_w", 3, rm_circuits_led_resistor_power_w, rm_circuits_led_resistor_power_w_u, rm_circuits_led_resistor_power_w_propagate, led_resistor_power_w, led_resistor_power_w_u, led_resistor_power_w_propagate, [x0, x1, x2]),
        ("timer_555_monostable", 2, rm_circuits_timer_555_monostable, rm_circuits_timer_555_monostable_u, rm_circuits_timer_555_monostable_propagate, timer_555_monostable, timer_555_monostable_u, timer_555_monostable_propagate, [x0, x1]),
        ("opamp_gain_inverting", 2, rm_circuits_opamp_gain_inverting, rm_circuits_opamp_gain_inverting_u, rm_circuits_opamp_gain_inverting_propagate, opamp_gain_inverting, opamp_gain_inverting_u, opamp_gain_inverting_propagate, [x0, x1]),
        ("opamp_gain_noninverting", 2, rm_circuits_opamp_gain_noninverting, rm_circuits_opamp_gain_noninverting_u, rm_circuits_opamp_gain_noninverting_propagate, opamp_gain_noninverting, opamp_gain_noninverting_u, opamp_gain_noninverting_propagate, [x0, x1]),
        ("opamp_output_difference", 3, rm_circuits_opamp_output_difference, rm_circuits_opamp_output_difference_u, rm_circuits_opamp_output_difference_propagate, opamp_output_difference, opamp_output_difference_u, opamp_output_difference_propagate, [x0, x1, x2]),
        ("opamp_bandwidth_hz", 2, rm_circuits_opamp_bandwidth_hz, rm_circuits_opamp_bandwidth_hz_u, rm_circuits_opamp_bandwidth_hz_propagate, opamp_bandwidth_hz, opamp_bandwidth_hz_u, opamp_bandwidth_hz_propagate, [x0, x1]),
        ("db_from_power_ratio", 1, rm_circuits_db_from_power_ratio, rm_circuits_db_from_power_ratio_u, rm_circuits_db_from_power_ratio_propagate, db_from_power_ratio, db_from_power_ratio_u, db_from_power_ratio_propagate, [x0]),
        ("db_from_amplitude_ratio", 1, rm_circuits_db_from_amplitude_ratio, rm_circuits_db_from_amplitude_ratio_u, rm_circuits_db_from_amplitude_ratio_propagate, db_from_amplitude_ratio, db_from_amplitude_ratio_u, db_from_amplitude_ratio_propagate, [x0]),
        ("power_ratio_from_db", 1, rm_circuits_power_ratio_from_db, rm_circuits_power_ratio_from_db_u, rm_circuits_power_ratio_from_db_propagate, power_ratio_from_db, power_ratio_from_db_u, power_ratio_from_db_propagate, [x0]),
        ("amplitude_ratio_from_db", 1, rm_circuits_amplitude_ratio_from_db, rm_circuits_amplitude_ratio_from_db_u, rm_circuits_amplitude_ratio_from_db_propagate, amplitude_ratio_from_db, amplitude_ratio_from_db_u, amplitude_ratio_from_db_propagate, [x0]),
        ("dbm_from_watt", 1, rm_circuits_dbm_from_watt, rm_circuits_dbm_from_watt_u, rm_circuits_dbm_from_watt_propagate, dbm_from_watt, dbm_from_watt_u, dbm_from_watt_propagate, [x0]),
        ("watt_from_dbm", 1, rm_circuits_watt_from_dbm, rm_circuits_watt_from_dbm_u, rm_circuits_watt_from_dbm_propagate, watt_from_dbm, watt_from_dbm_u, watt_from_dbm_propagate, [x0]),
        ("battery_life_h", 2, rm_circuits_battery_life_h, rm_circuits_battery_life_h_u, rm_circuits_battery_life_h_propagate, battery_life_h, battery_life_h_u, battery_life_h_propagate, [x0, x1]),
    }

    fn case(name: &str) -> &'static Case {
        CASES.iter().find(|c| c.name == name).unwrap()
    }

    unsafe fn c_plain(name: &str, values: &[f64]) -> (i32, f64) {
        (case(name).plain)(values)
    }

    fn r_plain(name: &str, values: &[f64]) -> Option<f64> {
        (case(name).rust)(values)
    }

    unsafe fn c_u(
        name: &str,
        values: &[f64],
        deviations: &[f64],
        detail: *mut RmCircuitsDetail,
    ) -> MeasuredResult {
        // SAFETY: caller supplies a valid or null detail pointer; inputs and output storage are live.
        unsafe { (case(name).measured)(values, deviations, detail) }
    }

    unsafe fn c_p(
        name: &str,
        values: &[f64],
        deviations: &[f64],
        detail: *mut RmCircuitsDetail,
    ) -> Propagated {
        // SAFETY: caller supplies a valid or null detail pointer; arrays and gradient storage are live.
        unsafe { (case(name).propagated)(values, deviations, detail) }
    }

    #[test]
    fn plain_results_have_the_same_bits() {
        let rows = rows();
        assert!(rows.len() > 100);
        for (name, v) in &rows {
            // SAFETY: fixture inputs remain live and outputs are local to the helper.
            let (status, out) = unsafe { c_plain(name, v) };
            if let Some(x) = r_plain(name, v) {
                assert_eq!(status, 0, "{name}");
                assert_eq!(out.to_bits(), x.to_bits(), "{name} {v:?}");
            } else {
                assert_eq!(status, 1, "{name}");
                assert_eq!(
                    out.to_bits(),
                    0x7ff8_dead_beef_0001,
                    "{name}: output changed on error"
                );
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
<<<<<<< HEAD
            } else {
                assert_ne!(st, 0, "{name}");
=======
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
    unsafe {
        assert_eq!(
            capi::rm_circuits_led_resistor(5.0, 2.0, 0.02, ptr::null_mut(), &mut d),
            4
        );
        assert_eq!(d.kind, 4);
        assert_eq!(&d.argument[..3], b"out");
        assert_eq!(
            capi::rm_circuits_led_resistor(1.0, 2.0, 0.02, &mut out, &mut d),
            1
        );
        assert_eq!(d.kind, 1);
        assert_eq!(&d.argument[..8], b"v_supply");
        assert_eq!(out.to_bits(), 7.0_f64.to_bits());
        assert_eq!(
            capi::rm_circuits_led_resistor(1.0, 2.0, 0.02, &mut out, ptr::null_mut()),
            1
        );
        // overflow, length and null slices
        let (mut n, mut den) = (9_u64, 9_u64);
        let big = [u64::MAX, u64::MAX - 1, u64::MAX - 2];
        let st = capi::rm_circuits_parallel_exact(big.as_ptr(), 3, &mut n, &mut den, &mut d);
        assert_eq!((st, n, den), (3, 9, 9));
        assert_eq!(
            capi::rm_circuits_parallel_exact(ptr::null(), 3, &mut n, &mut den, &mut d),
            4
        );
        assert_eq!(
            capi::rm_circuits_parallel_exact(big.as_ptr(), usize::MAX, &mut n, &mut den, &mut d),
            2
        );
        assert_eq!(
            capi::rm_circuits_series(big.as_ptr().cast(), 0, &mut out, &mut d),
            1
        );
        let mut cap = 0_usize;
        let mut buf = [0_u16; 6];
        assert_eq!(
            capi::rm_circuits_e_series_values(1, buf.as_mut_ptr(), 4, &mut cap, &mut d),
            2
        );
        assert_eq!((cap, buf), (6, [0; 6]));
        assert_eq!(
            capi::rm_circuits_e_series_values(1, buf.as_mut_ptr(), 6, &mut cap, &mut d),
            0
        );
        assert_eq!(buf, [100, 150, 220, 330, 470, 680]);
        assert_eq!(
            capi::rm_circuits_e_series_values(9, buf.as_mut_ptr(), 6, &mut cap, &mut d),
            1
        );
    }
}

#[test]
fn every_rust_function_has_a_c_export() {
    let lib = include_str!("../../src/lib.rs");
    let capi_src = include_str!("../src/lib.rs");
    let generated = generated_number_forms();
    let mut missing = Vec::new();
    for block in lib.split("pub use ").skip(1) {
        let list = block.split(';').next().unwrap();
        let Some(open) = list.find('{') else { continue };
        for item in list[open + 1..].split([',', '}']).map(str::trim) {
            if !requires_c_export(item, &generated) {
                continue;
            }
            if !has_export(capi_src, item) {
                missing.push(item.to_string());
>>>>>>> 71b8881a2ca02d511f7d71588c17291a9be045de
            }
        }
    }

<<<<<<< HEAD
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
                            // SAFETY: shared inputs are read-only and the helper owns its output.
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
        {
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_led_resistor(
                        5.0,
                        2.0,
                        0.02,
                        ptr::null_mut(),
                        ptr::from_mut(&mut d),
                    )
                },
                4
            );
            assert_eq!(d.kind, 4);
            assert_eq!(&d.argument[..3], b"out");
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_led_resistor(
                        1.0,
                        2.0,
                        0.02,
                        ptr::from_mut(&mut out),
                        ptr::from_mut(&mut d),
                    )
                },
                1
            );
            assert_eq!(d.kind, 1);
            assert_eq!(&d.argument[..8], b"v_supply");
            assert_eq!(out.to_bits(), 7.0_f64.to_bits());
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_led_resistor(
                        1.0,
                        2.0,
                        0.02,
                        ptr::from_mut(&mut out),
                        ptr::null_mut(),
                    )
                },
                1
            );
        }
    }

    #[test]
    fn exact_slice_rejections_preserve_outputs() {
        let mut out = 7.0_f64;
        let mut d = RmCircuitsDetail {
            kind: -1,
            argument: [0; 32],
            reason: [0; 96],
        };
        {
            // overflow, length and null slices
            let (mut n, mut den) = (9_u64, 9_u64);
            let big = [u64::MAX, u64::MAX - 1, u64::MAX - 2];
            // SAFETY: pointers refer to live locals; invalid lengths are rejected before dereferencing.
            let st = unsafe {
                capi::rm_circuits_parallel_exact(
                    big.as_ptr(),
                    3,
                    ptr::from_mut(&mut n),
                    ptr::from_mut(&mut den),
                    ptr::from_mut(&mut d),
                )
            };
            assert_eq!((st, n, den), (3, 9, 9));
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_parallel_exact(
                        ptr::null(),
                        3,
                        ptr::from_mut(&mut n),
                        ptr::from_mut(&mut den),
                        ptr::from_mut(&mut d),
                    )
                },
                4
            );
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_parallel_exact(
                        big.as_ptr(),
                        usize::MAX,
                        ptr::from_mut(&mut n),
                        ptr::from_mut(&mut den),
                        ptr::from_mut(&mut d),
                    )
                },
                2
            );
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_series(
                        big.as_ptr().cast(),
                        0,
                        ptr::from_mut(&mut out),
                        ptr::from_mut(&mut d),
                    )
                },
                1
            );
        }
    }

    #[test]
    fn e_series_buffers_and_codes_are_checked() {
        let mut d = RmCircuitsDetail {
            kind: -1,
            argument: [0; 32],
            reason: [0; 96],
        };
        {
            let mut cap = 0_usize;
            let mut buf = [0_u16; 6];
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_e_series_values(
                        1,
                        buf.as_mut_ptr(),
                        4,
                        ptr::from_mut(&mut cap),
                        ptr::from_mut(&mut d),
                    )
                },
                2
            );
            assert_eq!((cap, buf), (6, [0; 6]));
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_e_series_values(
                        1,
                        buf.as_mut_ptr(),
                        6,
                        ptr::from_mut(&mut cap),
                        ptr::from_mut(&mut d),
                    )
                },
                0
            );
            assert_eq!(buf, [100, 150, 220, 330, 470, 680]);
            // SAFETY: pointers refer to live local buffers or deliberate null inputs.
            assert_eq!(
                // SAFETY: local buffers are live; rejected pointers and lengths are checked by the export.
                unsafe {
                    capi::rm_circuits_e_series_values(
                        9,
                        buf.as_mut_ptr(),
                        6,
                        ptr::from_mut(&mut cap),
                        ptr::from_mut(&mut d),
                    )
                },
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
=======
fn generated_number_forms() -> Vec<String> {
    let directory = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../src/generated");
    let mut names = Vec::new();
    for entry in std::fs::read_dir(directory).unwrap() {
        let path = entry.unwrap().path();
        if path.extension().is_some_and(|extension| extension == "rs") {
            let source = std::fs::read_to_string(path).unwrap();
            for line in source.lines() {
                if let Some(signature) = line.strip_prefix("pub fn ") {
                    let name = signature.split(['(', '<']).next().unwrap();
                    if name.ends_with("_f32") || name.ends_with("_ratio") {
                        names.push(name.to_string());
                    }
                }
            }
        }
    }
    names
}

fn requires_c_export(name: &str, generated: &[String]) -> bool {
    !name.is_empty()
        && !name.chars().next().is_some_and(char::is_uppercase)
        && !generated.iter().any(|generated| generated == name)
}

#[test]
fn c_export_coverage_excludes_only_generated_number_forms() {
    let generated = vec!["example_f32".to_string(), "example_ratio".to_string()];
    assert!(!requires_c_export("example_f32", &generated));
    assert!(!requires_c_export("example_ratio", &generated));
    for name in ["example", "handwritten_f32", "handwritten_ratio"] {
        assert!(requires_c_export(name, &generated), "{name}");
    }
    assert!(!requires_c_export("", &generated));
    assert!(!requires_c_export("Example", &generated));
}

fn has_export(src: &str, name: &str) -> bool {
    let c = format!("rm_circuits_{name}");
    let flat: String = src.split_whitespace().collect::<Vec<_>>().join(" ");
    flat.contains(&format!("fn {c}("))
        || flat.contains(&format!("({c},"))
        || flat.contains(&format!("( {c},"))
        || flat.contains(&format!("{c}, "))
        || flat.contains(&format!(", {c}"))
>>>>>>> 71b8881a2ca02d511f7d71588c17291a9be045de
}
