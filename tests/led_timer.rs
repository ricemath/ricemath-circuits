//! Tests of the LED, timer, amplifier, decibel, converter and battery functions against `tools/oracle/led_timer.py`.

use ricemath_circuits::*;

const DATA: &str = include_str!("data/led_timer.tsv");

fn rows(kind: &str) -> Vec<Vec<&'static str>> {
    DATA.lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(|f| f[0] == kind)
        .collect()
}

fn nums(s: &str) -> Vec<f64> {
    s.split_whitespace().map(|x| x.parse().unwrap()).collect()
}

/// Relative tolerance of a value: a few rounding steps. Of a derivative: 1e-9 (`spec/uncertainty.md` section 5).
/// The decibel inverses use `pow`, which adds a few more steps.
const VALUE_TOL: f64 = 1e-12;
const GRAD_TOL: f64 = 1e-9;

fn a<const N: usize>(v: &[f64]) -> [f64; N] {
    v.try_into().unwrap()
}

fn z(t: Astable555) -> Vec<f64> {
    vec![
        t.time_high_s,
        t.time_low_s,
        t.period_s,
        t.frequency_hz,
        t.duty,
    ]
}

fn plain(name: &str, v: &[f64]) -> Result<Vec<f64>, Error> {
    Ok(match name {
        "led_resistor" => vec![led_resistor(v[0], v[1], v[2])?],
        "led_resistor_power_w" => vec![led_resistor_power_w(v[0], v[1], v[2])?],
        "timer_555_astable" => z(timer_555_astable(v[0], v[1], v[2])?),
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
        _ => panic!("function {name}"),
    })
}

/// Outputs, standard deviations and the Jacobian (row by row) of the `_propagate` form.
type PropRows = (Vec<f64>, Vec<f64>, Vec<f64>);

/// One function: valid inputs, the argument names, and the values that each argument refuses.
type LimitCase = (&'static str, Vec<f64>, Vec<&'static str>, Vec<(usize, f64)>);

fn prop(
    name: &str,
    v: &[f64],
    s: &[f64],
) -> Result<PropRows, UncertainError> {
    macro_rules! one {
        ($f:ident) => {{
            let p = $f(&a(v), &a(s), None)?;
            (
                vec![p.output.value],
                vec![p.output.std_dev],
                p.gradient.to_vec(),
            )
        }};
    }
    Ok(match name {
        "led_resistor" => one!(led_resistor_propagate),
        "led_resistor_power_w" => one!(led_resistor_power_w_propagate),
        "timer_555_astable" => {
            let p = timer_555_astable_propagate(&a(v), &a(s), None)?;
            (
                p.outputs.iter().map(|o| o.value).collect(),
                p.outputs.iter().map(|o| o.std_dev).collect(),
                p.jacobian.iter().flatten().copied().collect(),
            )
        }
        "timer_555_monostable" => one!(timer_555_monostable_propagate),
        "opamp_gain_inverting" => one!(opamp_gain_inverting_propagate),
        "opamp_gain_noninverting" => one!(opamp_gain_noninverting_propagate),
        "opamp_output_difference" => one!(opamp_output_difference_propagate),
        "opamp_bandwidth_hz" => one!(opamp_bandwidth_hz_propagate),
        "db_from_power_ratio" => one!(db_from_power_ratio_propagate),
        "db_from_amplitude_ratio" => one!(db_from_amplitude_ratio_propagate),
        "power_ratio_from_db" => one!(power_ratio_from_db_propagate),
        "amplitude_ratio_from_db" => one!(amplitude_ratio_from_db_propagate),
        "dbm_from_watt" => one!(dbm_from_watt_propagate),
        "watt_from_dbm" => one!(watt_from_dbm_propagate),
        "battery_life_h" => one!(battery_life_h_propagate),
        _ => panic!("function {name}"),
    })
}

fn close(got: f64, want: f64, tol: f64, what: &str) {
    let scale = want.abs().max(f64::MIN_POSITIVE);
    assert!(
        (got - want).abs() <= tol * scale,
        "{what}: got {got:e}, want {want:e}"
    );
}

#[test]
fn functions_agree_with_the_oracle() {
    let mut count = 0;
    for f in rows("fn") {
        let (name, input) = (f[1], nums(f[2]));
        let (want, grad) = (nums(f[3]), nums(f[4]));
        let got = plain(name, &input).unwrap();
        assert_eq!(got.len(), want.len());
        // A difference of two voltages can cancel: compare it with the larger voltage.
        let cancel = name.starts_with("led") || name == "opamp_output_difference";
        for (g, w) in got.iter().zip(&want) {
            let tol = if name.ends_with("from_db") || name == "watt_from_dbm" {
                1e-11
            } else {
                VALUE_TOL
            };
            if cancel {
                let big = input.iter().fold(0.0_f64, |m, x| m.max(x.abs()));
                assert!((g - w).abs() <= 1e-12 * big.max(w.abs()), "{name}");
            } else if name.starts_with("db") || name == "dbm_from_watt" {
                // A level near 0 dB is a small difference of two logarithms: absolute tolerance.
                assert!(
                    (g - w).abs() <= 1e-12 * w.abs().max(1.0),
                    "{name}: {g} vs {w}"
                );
            } else {
                close(*g, *w, tol, name);
            }
        }
        let zeros = vec![0.0; input.len()];
        let (v, sd, jac) = prop(name, &input, &zeros).unwrap();
        assert_eq!(v, got, "{name}: _propagate value has the plain bits");
        assert!(sd.iter().all(|s| *s == 0.0), "{name}: exact inputs give 0");
        let n = input.len();
        assert_eq!(jac.len(), grad.len());
        for (jr, gr) in jac.chunks(n).zip(grad.chunks(n)) {
            let rowmax = gr.iter().fold(0.0_f64, |m, x| m.max(x.abs()));
            for (j, g) in jr.iter().zip(gr) {
                assert!(
                    (j - g).abs() <= GRAD_TOL * rowmax,
                    "{name}: derivative {j:e} vs {g:e}"
                );
            }
        }
        count += 1;
    }
    assert_eq!(count, 15 * 12);
}

#[test]
fn standard_deviation_follows_the_oracle_gradient() {
    for f in rows("fn") {
        let (name, input, grad) = (f[1], nums(f[2]), nums(f[4]));
        // Each input has a standard deviation of 1 % of its value.
        let sds: Vec<f64> = input.iter().map(|x| x.abs() / 100.0).collect();
        let (_, sd, _) = prop(name, &input, &sds).unwrap();
        for (k, row) in grad.chunks(input.len()).enumerate() {
            let var: f64 = row.iter().zip(&sds).map(|(g, s)| (g * s).powi(2)).sum();
            let want = var.sqrt();
            assert!(
                (sd[k] - want).abs() <= GRAD_TOL * 10.0 * want.max(f64::MIN_POSITIVE),
                "{name}: {} vs {want}",
                sd[k]
            );
        }
    }
    // The `_u` forms give the `_propagate` bits.
    let m = |x: f64| Measured::new(x, x.abs() / 100.0).unwrap();
    let u = led_resistor_u(m(5.0), m(2.0), m(0.02)).unwrap();
    let p = led_resistor_propagate(&[5.0, 2.0, 0.02], &[0.05, 0.02, 0.0002], None).unwrap();
    assert_eq!(u.std_dev.to_bits(), p.output.std_dev.to_bits());
    let t = timer_555_astable_u(m(1e3), m(1e4), m(1e-6)).unwrap();
    let tp = timer_555_astable_propagate(&[1e3, 1e4, 1e-6], &[10.0, 100.0, 1e-8], None).unwrap();
    for k in 0..5 {
        assert_eq!(t[k].std_dev.to_bits(), tp.outputs[k].std_dev.to_bits());
    }
    assert_eq!(
        adc_voltage_u(512, m(5.0), 10).unwrap().std_dev.to_bits(),
        adc_voltage_propagate(512, 10, &[5.0], &[0.05], None)
            .unwrap()
            .output
            .std_dev
            .to_bits()
    );
}

#[test]
fn converter_codes_and_voltages_agree_with_exact_fractions() {
    let mut n = 0;
    for f in rows("adc") {
        let (v_in, v_ref): (f64, f64) = (f[1].parse().unwrap(), f[2].parse().unwrap());
        let (bits, code): (u32, u32) = (f[3].parse().unwrap(), f[4].parse().unwrap());
        let (volt, step): (f64, f64) = (f[5].parse().unwrap(), f[6].parse().unwrap());
        assert_eq!(adc_code(v_in, v_ref, bits).unwrap(), code, "{f:?}");
        close(
            adc_voltage(code, v_ref, bits).unwrap(),
            volt,
            VALUE_TOL,
            "adc_voltage",
        );
        let p = adc_voltage_propagate(code, bits, &[v_ref], &[0.0], None).unwrap();
        close(p.gradient[0], step, GRAD_TOL, "adc gradient");
        n += 1;
    }
    assert_eq!(n, 40);
}

#[test]
fn timer_parts_equal_the_search_over_exact_series_values() {
    let mut n = 0;
    for f in rows("parts") {
        let series = match f[1] {
            "E6" => Series::E6,
            "E12" => Series::E12,
            _ => Series::E24,
        };
        let (freq, duty, c): (f64, f64, f64) = (
            f[2].parse().unwrap(),
            f[3].parse().unwrap(),
            f[4].parse().unwrap(),
        );
        let want: (f64, f64) = (f[5].parse().unwrap(), f[6].parse().unwrap());
        assert_eq!(
            timer_555_parts(freq, duty, series, c).unwrap(),
            want,
            "{f:?}"
        );
        n += 1;
    }
    assert_eq!(n, 18);
}

#[test]
fn period_is_the_sum_of_the_two_times_and_factors_are_ln2_and_ln3() {
    for (ra, rb, c) in [(1e3, 1e4, 1e-6), (4.7e3, 1e3, 1e-8), (1e2, 1e6, 1e-9)] {
        let t = timer_555_astable(ra, rb, c).unwrap();
        assert!((t.period_s - (t.time_high_s + t.time_low_s)).abs() <= 1e-15 * t.period_s);
        assert!((t.frequency_hz * t.period_s - 1.0).abs() < 1e-15);
        assert!((t.duty - t.time_high_s / t.period_s).abs() < 1e-15);
        assert!(t.duty > 0.5 && t.duty < 1.0);
        assert!((t.time_low_s - core::f64::consts::LN_2 * rb * c).abs() <= 1e-15 * t.time_low_s);
    }
    let m = timer_555_monostable(1.0, 1.0).unwrap();
    assert!((m - 3.0_f64.ln()).abs() < 1e-15);
    // The parts for a duty reproduce the frequency to within the series step.
    let (ra, rb) = timer_555_parts(1000.0, 0.6, Series::E24, 1e-7).unwrap();
    let t = timer_555_astable(ra, rb, 1e-7).unwrap();
    assert!((t.frequency_hz / 1000.0 - 1.0).abs() < 0.15 && (t.duty - 0.6).abs() < 0.1);
}

#[test]
fn decibel_functions_go_there_and_back() {
    for x in [1e-6, 0.01, 0.5, 1.0, 2.0, 3.7, 1e3, 1e6] {
        let p = power_ratio_from_db(db_from_power_ratio(x).unwrap()).unwrap();
        assert!((p / x - 1.0).abs() < 1e-12, "{x}");
        let q = amplitude_ratio_from_db(db_from_amplitude_ratio(x).unwrap()).unwrap();
        assert!((q / x - 1.0).abs() < 1e-12, "{x}");
        let w = watt_from_dbm(dbm_from_watt(x).unwrap()).unwrap();
        assert!((w / x - 1.0).abs() < 1e-12, "{x}");
    }
    for d in [-120.0, -3.0, 0.0, 6.0, 40.0] {
        assert!((db_from_power_ratio(power_ratio_from_db(d).unwrap()).unwrap() - d).abs() < 1e-11);
        assert!(
            (db_from_amplitude_ratio(amplitude_ratio_from_db(d).unwrap()).unwrap() - d).abs()
                < 1e-11
        );
        assert!((dbm_from_watt(watt_from_dbm(d).unwrap()).unwrap() - d).abs() < 1e-11);
    }
    assert_eq!(db_from_power_ratio(1.0).unwrap(), 0.0);
    assert_eq!(db_from_amplitude_ratio(1.0).unwrap(), 0.0);
    assert!((dbm_from_watt(1e-3).unwrap()).abs() < 1e-12);
    assert!((db_from_amplitude_ratio(2.0).unwrap() - 6.020_599_913_279_624).abs() < 1e-12);
}

fn name(r: Result<impl core::fmt::Debug, Error>) -> &'static str {
    match r {
        Err(Error::Invalid { input, .. }) => input,
        other => panic!("expected an error, got {other:?}"),
    }
}

fn limit_table() -> Vec<LimitCase> {
    let pos = |i| vec![(i, 0.0), (i, -1.0)];
    let neg = |i| vec![(i, -1.0)];
    let table: Vec<LimitCase> = vec![
        (
            "led_resistor",
            vec![5.0, 2.0, 0.02],
            vec!["v_supply", "v_forward", "current_a"],
            [vec![(0, 2.0), (0, 1.0)], neg(1), pos(2)].concat(),
        ),
        (
            "led_resistor_power_w",
            vec![5.0, 2.0, 0.02],
            vec!["v_supply", "v_forward", "current_a"],
            [vec![(0, 2.0), (0, 1.0)], neg(1), pos(2)].concat(),
        ),
        (
            "timer_555_astable",
            vec![1e3, 1e4, 1e-6],
            vec!["ra", "rb", "c"],
            [pos(0), pos(1), pos(2)].concat(),
        ),
        (
            "timer_555_monostable",
            vec![1e4, 1e-6],
            vec!["r", "c"],
            [pos(0), pos(1)].concat(),
        ),
        (
            "opamp_gain_inverting",
            vec![1e4, 1e3],
            vec!["r_f", "r_in"],
            [neg(0), pos(1)].concat(),
        ),
        (
            "opamp_gain_noninverting",
            vec![1e4, 1e3],
            vec!["r_f", "r_g"],
            [neg(0), pos(1)].concat(),
        ),
        (
            "opamp_output_difference",
            vec![10.0, 0.3, 0.1],
            vec!["gain", "v_plus", "v_minus"],
            vec![],
        ),
        (
            "opamp_bandwidth_hz",
            vec![1e6, 10.0],
            vec!["gain_bandwidth_hz", "noise_gain"],
            [pos(0), pos(1)].concat(),
        ),
        ("db_from_power_ratio", vec![2.0], vec!["ratio"], pos(0)),
        ("db_from_amplitude_ratio", vec![2.0], vec!["ratio"], pos(0)),
        ("power_ratio_from_db", vec![3.0], vec!["db"], vec![]),
        ("amplitude_ratio_from_db", vec![3.0], vec!["db"], vec![]),
        ("dbm_from_watt", vec![1e-3], vec!["watt"], pos(0)),
        ("watt_from_dbm", vec![3.0], vec!["dbm"], vec![]),
        (
            "battery_life_h",
            vec![2.0, 0.5],
            vec!["capacity_ah", "current_a"],
            [pos(0), pos(1)].concat(),
        ),
    ];
    assert_eq!(table.len(), 15);
    table
}

#[test]
fn each_limit_and_non_finite_input_gives_an_error_that_names_it() {
    for case in limit_table() {
        check_limit_case(case);
    }
}

fn check_limit_case((fname, base, names, refused): LimitCase) {
    {
        plain(fname, &base).unwrap_or_else(|e| panic!("{fname}: base {e}"));
        let zeros = vec![0.0; base.len()];
        for (i, arg) in names.iter().enumerate() {
            for bad in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
                let mut v = base.clone();
                v[i] = bad;
                assert_eq!(name(plain(fname, &v)), *arg, "{fname} {bad}");
                assert!(prop(fname, &v, &zeros).is_err(), "{fname}: propagate {bad}");
            }
        }
        for (i, bad) in refused {
            let mut v = base.clone();
            v[i] = bad;
            assert_eq!(name(plain(fname, &v)), names[i], "{fname} {bad}");
            assert!(prop(fname, &v, &zeros).is_err());
        }
        let mut sds = zeros.clone();
        sds[0] = -1.0;
        assert!(matches!(
            prop(fname, &base, &sds),
            Err(UncertainError::BadStdDev { .. })
        ));
    }
}

#[test]
fn converter_inputs_are_refused_without_a_panic() {
    for bad in [f64::NAN, f64::INFINITY, -1.0] {
        assert_eq!(name(adc_code(bad, 5.0, 8)), "v_in");
        assert_eq!(name(adc_code(1.0, bad, 8)), "v_ref");
        assert_eq!(name(adc_voltage(1, bad, 8)), "v_ref");
        assert_eq!(
            name(timer_555_parts(bad, 0.6, Series::E12, 1e-7)),
            "frequency_hz"
        );
        assert_eq!(name(timer_555_parts(1e3, 0.6, Series::E12, bad)), "c");
    }
    assert_eq!(name(adc_code(5.1, 5.0, 8)), "v_in");
    for bits in [0, 25, u32::MAX] {
        assert_eq!(name(adc_code(1.0, 5.0, bits)), "bits");
        assert_eq!(name(adc_voltage(0, 5.0, bits)), "bits");
    }
    assert_eq!(name(adc_voltage(256, 5.0, 8)), "code");
    assert_eq!(name(adc_voltage(u32::MAX, 5.0, 8)), "code");
    assert_eq!(adc_code(5.0, 5.0, 8).unwrap(), 255);
    assert_eq!(adc_code(0.0, 5.0, 8).unwrap(), 0);
}

#[test]
fn timer_parts_and_extreme_inputs_are_refused_without_a_panic() {
    for duty in [f64::NAN, 0.5, 0.2, 1.0, 1.5, f64::INFINITY] {
        assert_eq!(name(timer_555_parts(1e3, duty, Series::E12, 1e-7)), "duty");
    }
    assert!(timer_555_parts(f64::MIN_POSITIVE, 0.9, Series::E12, f64::MIN_POSITIVE).is_err());
    assert!(timer_555_parts(1e12, 0.9, Series::E12, 1e12).is_err());
    let big = f64::MAX;
    assert!(timer_555_astable(big, big, big).is_err());
    assert!(timer_555_monostable(big, big).is_err());
    assert!(opamp_gain_inverting(big, f64::MIN_POSITIVE).is_err());
    assert!(opamp_output_difference(big, big, -big).is_err());
    assert!(power_ratio_from_db(big).is_err());
    assert!(watt_from_dbm(1e6).is_err());
    assert!(battery_life_h(big, f64::MIN_POSITIVE).is_err());
    assert!(led_resistor(big, 0.0, f64::MIN_POSITIVE).is_err());
    assert!(db_from_power_ratio(f64::MIN_POSITIVE).is_ok());
}
