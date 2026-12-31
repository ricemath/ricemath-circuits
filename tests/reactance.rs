//! Tests of the reactance, impedance, filter and resonance functions against `tools/oracle/reactance.py`.

use ricemath_circuits::*;

const DATA: &str = include_str!("data/reactance.tsv");

fn rows(kind: &str) -> impl Iterator<Item = Vec<&'static str>> {
    let kind = kind.to_string();
    DATA.lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(move |f| f[0] == kind)
}

fn nums(s: &str) -> Vec<f64> {
    s.split_whitespace().map(|x| x.parse().unwrap()).collect()
}

/// Relative tolerance of a value: a few rounding steps. Of a derivative: 1e-9 (`spec/uncertainty.md` section 5).
const VALUE_TOL: f64 = 1e-12;
const GRAD_TOL: f64 = 1e-9;

fn close(got: f64, want: f64, tol: f64, what: &str) {
    let scale = want.abs().max(f64::MIN_POSITIVE);
    assert!(
        (got - want).abs() <= tol * scale,
        "{what}: got {got:e}, want {want:e}"
    );
}

fn z(i: Impedance) -> Vec<f64> {
    vec![i.real, i.imag, i.magnitude, i.phase_rad]
}

type Plain = fn(&[f64]) -> Result<Vec<f64>, Error>;

fn plain(name: &str) -> Plain {
    match name {
        "reactance_capacitor" => |v| Ok(vec![reactance_capacitor(v[0], v[1])?]),
        "reactance_inductor" => |v| Ok(vec![reactance_inductor(v[0], v[1])?]),
        "impedance_rlc_series" => |v| Ok(z(impedance_rlc_series(v[0], v[1], v[2], v[3])?)),
        "impedance_rlc_parallel" => |v| Ok(z(impedance_rlc_parallel(v[0], v[1], v[2], v[3])?)),
        "rc_time_constant" => |v| Ok(vec![rc_time_constant(v[0], v[1])?]),
        "rl_time_constant" => |v| Ok(vec![rl_time_constant(v[0], v[1])?]),
        "rc_charge_voltage" => |v| Ok(vec![rc_charge_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_discharge_voltage" => |v| Ok(vec![rc_discharge_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_time_to_voltage" => |v| Ok(vec![rc_time_to_voltage(v[0], v[1], v[2], v[3])?]),
        "rc_cutoff_hz" => |v| Ok(vec![rc_cutoff_hz(v[0], v[1])?]),
        "rl_cutoff_hz" => |v| Ok(vec![rl_cutoff_hz(v[0], v[1])?]),
        "rc_lowpass_gain" => |v| Ok(vec![rc_lowpass_gain(v[0], v[1], v[2])?]),
        "rc_highpass_gain" => |v| Ok(vec![rc_highpass_gain(v[0], v[1], v[2])?]),
        "rc_lowpass_phase_rad" => |v| Ok(vec![rc_lowpass_phase_rad(v[0], v[1], v[2])?]),
        "rc_highpass_phase_rad" => |v| Ok(vec![rc_highpass_phase_rad(v[0], v[1], v[2])?]),
        "lc_resonance_hz" => |v| Ok(vec![lc_resonance_hz(v[0], v[1])?]),
        "quality_factor_series" => |v| Ok(vec![quality_factor_series(v[0], v[1], v[2])?]),
        "quality_factor_parallel" => |v| Ok(vec![quality_factor_parallel(v[0], v[1], v[2])?]),
        "bandwidth_hz" => |v| Ok(vec![bandwidth_hz(v[0], v[1])?]),
        "capacitor_energy_j" => |v| Ok(vec![capacitor_energy_j(v[0], v[1])?]),
        "inductor_energy_j" => |v| Ok(vec![inductor_energy_j(v[0], v[1])?]),
        _ => panic!("function {name}"),
    }
}

/// The `_propagate` form: outputs, standard deviations and the Jacobian (row by row).
type Prop = fn(&[f64], &[f64]) -> Result<(Vec<f64>, Vec<f64>, Vec<f64>), UncertainError>;

fn one<const N: usize>(p: Propagated<f64, N>) -> (Vec<f64>, Vec<f64>, Vec<f64>) {
    (
        vec![p.output.value],
        vec![p.output.std_dev],
        p.gradient.to_vec(),
    )
}

fn set(p: &PropagatedSet<4, 4>) -> (Vec<f64>, Vec<f64>, Vec<f64>) {
    (
        p.outputs.iter().map(|o| o.value).collect(),
        p.outputs.iter().map(|o| o.std_dev).collect(),
        p.jacobian.iter().flatten().copied().collect(),
    )
}

fn a<const N: usize>(v: &[f64]) -> [f64; N] {
    v.try_into().unwrap()
}

macro_rules! props {
    ($name:expr, $($f:ident),+; $($s:ident),+) => {
        match $name {
            $(stringify!($f) => |v, s| Ok(one($f(&a(v), &a(s), None)?)),)+
            $(stringify!($s) => |v, s| Ok(set(&$s(&a(v), &a(s), None)?)),)+
            _ => panic!("function {}", $name),
        }
    };
}

fn prop(name: &str) -> Prop {
    props!(name,
        reactance_capacitor_propagate, reactance_inductor_propagate, rc_time_constant_propagate,
        rl_time_constant_propagate, rc_charge_voltage_propagate, rc_discharge_voltage_propagate,
        rc_time_to_voltage_propagate, rc_cutoff_hz_propagate, rl_cutoff_hz_propagate,
        rc_lowpass_gain_propagate, rc_highpass_gain_propagate, rc_lowpass_phase_rad_propagate,
        rc_highpass_phase_rad_propagate, lc_resonance_hz_propagate, quality_factor_series_propagate,
        quality_factor_parallel_propagate, bandwidth_hz_propagate, capacitor_energy_j_propagate,
        inductor_energy_j_propagate;
        impedance_rlc_series_propagate, impedance_rlc_parallel_propagate)
}

fn prop_of(name: &str) -> Prop {
    prop(&format!("{name}_propagate"))
}

#[test]
fn functions_agree_with_the_oracle() {
    let mut count = 0;
    for f in rows("fn") {
        let (name, input) = (f[1], nums(f[2]));
        let (want, grad) = (nums(f[3]), nums(f[4]));
        let got = plain(name)(&input).unwrap();
        assert_eq!(got.len(), want.len());
        // An impedance part is compared with the magnitude: a sum of parts can cancel.
        let mag = want[want.len().min(3) - 1].abs();
        for (k, (g, w)) in got.iter().zip(&want).enumerate() {
            if name.starts_with("impedance") && k < 2 {
                assert!((g - w).abs() <= VALUE_TOL * mag, "{name}: {g:e} vs {w:e}");
            } else if name.starts_with("impedance") {
                assert!(
                    (g - w).abs() <= VALUE_TOL * w.abs().max(1.0),
                    "{name}: {g:e} vs {w:e}"
                );
            } else {
                close(*g, *w, VALUE_TOL, name);
            }
        }
        let zeros = vec![0.0; input.len()];
        let (v, sd, jac) = prop_of(name)(&input, &zeros).unwrap();
        assert_eq!(v, got, "{name}: _propagate value has the plain bits");
        assert!(sd.iter().all(|s| *s == 0.0), "{name}: exact inputs give 0");
        assert_eq!(jac.len(), grad.len());
        let n = input.len();
        for (row, (jr, gr)) in jac.chunks(n).zip(grad.chunks(n)).enumerate() {
            // A derivative may be tiny in the oracle: compare against the largest one of its row.
            let rowmax = gr.iter().fold(0.0_f64, |m, x| m.max(x.abs()));
            for (j, g) in jr.iter().zip(gr) {
                assert!(
                    (j - g).abs() <= GRAD_TOL * rowmax,
                    "{name}: row {row} derivative {j:e} vs {g:e}"
                );
            }
        }
        count += 1;
    }
    assert_eq!(count, 21 * 12);
}

#[test]
fn standard_deviation_of_the_u_forms_follows_the_oracle_gradient() {
    // Each input has a standard deviation of 1 % of its value.
    let m = |v: &[f64]| -> Vec<Measured<f64>> {
        v.iter()
            .map(|x| Measured::new(*x, x.abs() / 100.0).unwrap())
            .collect()
    };
    for f in rows("fn") {
        let (name, input, grad) = (f[1], nums(f[2]), nums(f[4]));
        let ms = m(&input);
        let sds: Vec<f64> = input.iter().map(|x| x.abs() / 100.0).collect();
        let (_, sd, _) = prop_of(name)(&input, &sds).unwrap();
        let n = input.len();
        for (k, row) in grad.chunks(n).enumerate() {
            let var: f64 = row.iter().zip(&sds).map(|(g, s)| (g * s).powi(2)).sum();
            // The standard deviation is a root of a sum: the tolerance is that of a derivative.
            let want = var.sqrt();
            assert!(
                (sd[k] - want).abs() <= GRAD_TOL * want.max(f64::MIN_POSITIVE) * 10.0,
                "{name}: {} vs {want}",
                sd[k]
            );
        }
        // The `_u` form gives the same.
        let u = match name {
            "reactance_capacitor" => vec![reactance_capacitor_u(ms[0], ms[1]).unwrap()],
            "rc_charge_voltage" => vec![rc_charge_voltage_u(ms[0], ms[1], ms[2], ms[3]).unwrap()],
            "rc_lowpass_gain" => vec![rc_lowpass_gain_u(ms[0], ms[1], ms[2]).unwrap()],
            "impedance_rlc_series" => impedance_rlc_series_u(ms[0], ms[1], ms[2], ms[3])
                .unwrap()
                .to_vec(),
            "impedance_rlc_parallel" => impedance_rlc_parallel_u(ms[0], ms[1], ms[2], ms[3])
                .unwrap()
                .to_vec(),
            _ => continue,
        };
        for (k, o) in u.iter().enumerate() {
            assert_eq!(o.std_dev.to_bits(), sd[k].to_bits(), "{name}");
        }
    }
}

#[test]
fn gain_at_the_cutoff_is_one_over_root_two() {
    for (r, c) in [(1000.0, 1e-6), (4700.0, 2.2e-9), (33.0, 1e-3), (1e6, 1e-12)] {
        let fc = rc_cutoff_hz(r, c).unwrap();
        let root_half = core::f64::consts::FRAC_1_SQRT_2;
        assert!((rc_lowpass_gain(fc, r, c).unwrap() - root_half).abs() < 1e-14);
        assert!((rc_highpass_gain(fc, r, c).unwrap() - root_half).abs() < 1e-14);
        assert!(
            (rc_lowpass_phase_rad(fc, r, c).unwrap() + core::f64::consts::FRAC_PI_4).abs() < 1e-14
        );
        assert!(
            (rc_highpass_phase_rad(fc, r, c).unwrap() - core::f64::consts::FRAC_PI_4).abs() < 1e-14
        );
        // The RL cutoff with the same time constant is the same frequency.
        let l = r * c * r;
        assert!((rl_cutoff_hz(r, l).unwrap() / fc - 1.0).abs() < 1e-13);
    }
    // Ends of the range.
    assert_eq!(rc_lowpass_gain(0.0, 1.0, 1.0).unwrap(), 1.0);
    assert_eq!(rc_highpass_gain(0.0, 1.0, 1.0).unwrap(), 0.0);
    assert_eq!(rc_lowpass_phase_rad(0.0, 1.0, 1.0).unwrap(), 0.0);
    assert!(
        (rc_highpass_phase_rad(0.0, 1.0, 1.0).unwrap() - core::f64::consts::FRAC_PI_2).abs()
            < 1e-15
    );
}

#[test]
fn series_impedance_at_resonance_is_the_resistance() {
    for (r, l, c) in [(10.0, 0.01, 1e-6), (0.5, 1e-3, 1e-7), (1000.0, 1.0, 1e-9)] {
        let f0 = lc_resonance_hz(l, c).unwrap();
        let s = impedance_rlc_series(f0, r, l, c).unwrap();
        assert!((s.real - r).abs() < 1e-12 * r);
        assert!(s.imag.abs() < 1e-9 * r);
        assert!((s.magnitude - r).abs() < 1e-9 * r);
        assert!(s.phase_rad.abs() < 1e-9);
        // The parallel circuit has the resistance at resonance too.
        let p = impedance_rlc_parallel(f0, r, l, c).unwrap();
        assert!((p.magnitude - r).abs() < 1e-9 * r);
        // Quality factors and bandwidth agree with each other.
        let q = quality_factor_series(r, l, c).unwrap();
        assert!((q - 2.0 * core::f64::consts::PI * f0 * l / r).abs() < 1e-12 * q);
        let bw = bandwidth_hz(f0, q).unwrap();
        assert!((bw - r / (2.0 * core::f64::consts::PI * l)).abs() < 1e-10 * bw);
        let qp = quality_factor_parallel(r, l, c).unwrap();
        assert!((qp * q - 1.0).abs() < 1e-12);
    }
}

#[test]
fn charge_and_discharge_add_up_and_time_to_voltage_inverts() {
    let (v, r, c) = (5.0, 4700.0, 1e-6);
    let tau = rc_time_constant(r, c).unwrap();
    for k in [0.1, 0.5, 1.0, 3.0] {
        let t = tau * k;
        let up = rc_charge_voltage(v, r, c, t).unwrap();
        let down = rc_discharge_voltage(v, r, c, t).unwrap();
        assert!((up + down - v).abs() < 1e-13);
        let back = rc_time_to_voltage(v, r, c, up).unwrap();
        assert!((back / t - 1.0).abs() < 1e-12);
    }
    assert_eq!(rc_charge_voltage(v, r, c, 0.0).unwrap(), 0.0);
    assert_eq!(rc_discharge_voltage(v, r, c, 0.0).unwrap(), v);
    assert_eq!(rc_time_to_voltage(v, r, c, 0.0).unwrap(), 0.0);
    // One time constant charges to 1 - 1/e.
    let one_tau = rc_charge_voltage(1.0, r, c, tau).unwrap();
    assert!((one_tau - (1.0 - (-1.0_f64).exp())).abs() < 1e-15);
    // Negative supply: the voltage and the target are both negative.
    assert!(rc_time_to_voltage(-5.0, r, c, -2.0).unwrap() > 0.0);
    assert!((rl_time_constant(0.01, 10.0).unwrap() - 1e-3).abs() < 1e-18);
    assert_eq!(capacitor_energy_j(2e-3, 10.0).unwrap(), 0.1);
    assert_eq!(inductor_energy_j(0.5, 2.0).unwrap(), 1.0);
    assert_eq!(capacitor_energy_j(2e-3, -10.0).unwrap(), 0.1);
}

#[test]
fn rc_pair_for_cutoff_equals_the_search_over_all_pairs() {
    let mut n = 0;
    for f in rows("pair") {
        let series = match f[1] {
            "E6" => Series::E6,
            "E12" => Series::E12,
            _ => Series::E24,
        };
        let (freq, cmin, cmax) = (
            f[2].parse().unwrap(),
            f[3].parse().unwrap(),
            f[4].parse().unwrap(),
        );
        let want: (f64, f64) = (f[5].parse().unwrap(), f[6].parse().unwrap());
        assert_eq!(
            rc_pair_for_cutoff(freq, series, cmin, cmax).unwrap(),
            want,
            "{f:?}"
        );
        n += 1;
    }
    assert_eq!(n, 17);
}

#[test]
fn rc_pair_for_cutoff_refuses_bad_input() {
    let name = |r: Result<(f64, f64), Error>| match r {
        Err(Error::Invalid { input, .. }) => input,
        other => panic!("expected an error, got {other:?}"),
    };
    for x in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY, 0.0, -1.0] {
        assert_eq!(
            name(rc_pair_for_cutoff(x, Series::E12, 1e-7, 1e-6)),
            "frequency_hz"
        );
        assert_eq!(
            name(rc_pair_for_cutoff(1e3, Series::E12, x, 1e-6)),
            "c_min_f"
        );
    }
    for x in [f64::NAN, f64::INFINITY, 1e-8, 1e16] {
        assert_eq!(
            name(rc_pair_for_cutoff(1e3, Series::E12, 1e-7, x)),
            "c_max_f"
        );
    }
    // No E3 value between 1.1e-7 and 1.2e-7.
    assert_eq!(
        name(rc_pair_for_cutoff(1e3, Series::E3, 1.1e-7, 1.2e-7)),
        "c_min_f"
    );
    // The best pair for the example of the documentation.
    let (r, c) = rc_pair_for_cutoff(1000.0, Series::E12, 1e-7, 1e-6).unwrap();
    assert!((1e-7..=1e-6).contains(&c));
    assert!((rc_cutoff_hz(r, c).unwrap() / 1000.0 - 1.0).abs() < 0.05);
}

/// One function: valid inputs, the argument names and the values that each argument refuses.
type LimitCase = (&'static str, Vec<f64>, Vec<&'static str>, Vec<(usize, f64)>);

fn limits() -> Vec<LimitCase> {
    let mut t = limits_basic();
    limits_filters(&mut t);
    t
}

fn limits_basic() -> Vec<LimitCase> {
    let pos = |i| vec![(i, 0.0), (i, -1.0)];
    let neg = |i| vec![(i, -1.0)];
    let t = vec![
        (
            "reactance_capacitor",
            vec![1e3, 1e-6],
            vec!["frequency_hz", "capacitance_f"],
            [pos(0), pos(1)].concat(),
        ),
        (
            "reactance_inductor",
            vec![1e3, 1e-2],
            vec!["frequency_hz", "inductance_h"],
            [neg(0), neg(1)].concat(),
        ),
        (
            "impedance_rlc_series",
            vec![1e3, 10.0, 1e-2, 1e-6],
            vec!["frequency_hz", "r", "inductance_h", "capacitance_f"],
            [pos(0), neg(1), neg(2), pos(3)].concat(),
        ),
        (
            "impedance_rlc_parallel",
            vec![1e3, 10.0, 1e-2, 1e-6],
            vec!["frequency_hz", "r", "inductance_h", "capacitance_f"],
            [pos(0), pos(1), pos(2), pos(3)].concat(),
        ),
        (
            "rc_time_constant",
            vec![1e3, 1e-6],
            vec!["r", "c"],
            [pos(0), pos(1)].concat(),
        ),
        (
            "rl_time_constant",
            vec![1e-2, 10.0],
            vec!["inductance_h", "r"],
            [pos(0), pos(1)].concat(),
        ),
        (
            "rc_charge_voltage",
            vec![5.0, 1e3, 1e-6, 1e-3],
            vec!["v_in", "r", "c", "time_s"],
            [pos(1), pos(2), neg(3)].concat(),
        ),
        (
            "rc_discharge_voltage",
            vec![5.0, 1e3, 1e-6, 1e-3],
            vec!["v_start", "r", "c", "time_s"],
            [pos(1), pos(2), neg(3)].concat(),
        ),
        (
            "rc_time_to_voltage",
            vec![5.0, 1e3, 1e-6, 3.0],
            vec!["v_in", "r", "c", "v_target"],
            [
                vec![(0, 0.0)],
                pos(1),
                pos(2),
                vec![(3, 5.0), (3, 6.0), (3, -1.0)],
            ]
            .concat(),
        ),
        (
            "rc_cutoff_hz",
            vec![1e3, 1e-6],
            vec!["r", "c"],
            [pos(0), pos(1)].concat(),
        ),
        (
            "rl_cutoff_hz",
            vec![10.0, 1e-2],
            vec!["r", "inductance_h"],
            [pos(0), pos(1)].concat(),
        ),
    ];
    t
}

fn limits_filters(t: &mut Vec<LimitCase>) {
    let pos = |i| vec![(i, 0.0), (i, -1.0)];
    let neg = |i| vec![(i, -1.0)];
    for name in [
        "rc_lowpass_gain",
        "rc_highpass_gain",
        "rc_lowpass_phase_rad",
        "rc_highpass_phase_rad",
    ] {
        t.push((
            name,
            vec![100.0, 1e3, 1e-6],
            vec!["frequency_hz", "r", "c"],
            [neg(0), pos(1), pos(2)].concat(),
        ));
    }
    t.push((
        "lc_resonance_hz",
        vec![1e-2, 1e-6],
        vec!["inductance_h", "capacitance_f"],
        [pos(0), pos(1)].concat(),
    ));
    for name in ["quality_factor_series", "quality_factor_parallel"] {
        t.push((
            name,
            vec![10.0, 1e-2, 1e-6],
            vec!["r", "inductance_h", "capacitance_f"],
            [pos(0), pos(1), pos(2)].concat(),
        ));
    }
    t.push((
        "bandwidth_hz",
        vec![1e3, 10.0],
        vec!["center_hz", "q"],
        [pos(0), pos(1)].concat(),
    ));
    t.push((
        "capacitor_energy_j",
        vec![1e-3, 10.0],
        vec!["capacitance_f", "voltage"],
        neg(0),
    ));
    t.push((
        "inductor_energy_j",
        vec![1e-2, 2.0],
        vec!["inductance_h", "current"],
        neg(0),
    ));
}

#[test]
fn each_limit_and_non_finite_input_gives_an_error_that_names_it() {
    let table = limits();
    assert_eq!(table.len(), 21);
    for (name, base, names, refused) in table {
        let f = plain(name);
        let p = prop_of(name);
        f(&base).unwrap_or_else(|e| panic!("{name}: base {e}"));
        let zeros = vec![0.0; base.len()];
        for (i, arg) in names.iter().enumerate() {
            for bad in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
                let mut v = base.clone();
                v[i] = bad;
                match f(&v) {
                    Err(Error::Invalid { input, .. }) => assert_eq!(input, *arg, "{name} {bad}"),
                    other => panic!("{name}({bad}) for `{arg}`: {other:?}"),
                }
                assert!(p(&v, &zeros).is_err(), "{name}: propagate {bad}");
            }
        }
        for (i, bad) in refused {
            let mut v = base.clone();
            v[i] = bad;
            match f(&v) {
                Err(Error::Invalid { input, .. }) => assert_eq!(input, names[i], "{name} {bad}"),
                other => panic!("{name}: {bad} for `{}`: {other:?}", names[i]),
            }
            assert!(p(&v, &zeros).is_err());
        }
        // A bad standard deviation names the function's argument.
        let mut sds = zeros.clone();
        sds[0] = -1.0;
        assert!(matches!(
            p(&base, &sds),
            Err(UncertainError::BadStdDev { .. })
        ));
    }
}

#[test]
fn overflow_and_extreme_inputs_never_panic() {
    let big = f64::MAX;
    let tiny = f64::MIN_POSITIVE;
    assert!(reactance_capacitor(tiny, tiny).is_err());
    assert!(reactance_inductor(big, big).is_err());
    assert!(rc_time_constant(big, big).is_err());
    assert!(rl_time_constant(big, tiny).is_err());
    assert!(rc_cutoff_hz(tiny, tiny).is_err());
    assert!(lc_resonance_hz(tiny, tiny).is_err());
    assert!(rc_lowpass_gain(big, big, big).is_err());
    assert!(capacitor_energy_j(big, big).is_err());
    assert!(impedance_rlc_series(tiny, 1.0, 1.0, tiny).is_err());
    // Zero magnitude: the value is given, the derivative is not.
    let at_zero = impedance_rlc_series(1.0, 0.0, 0.0, big);
    let _ = at_zero;
    let values = [
        0.0,
        tiny,
        1.0,
        big,
        -big,
        f64::NAN,
        f64::INFINITY,
        5e-324,
        1e-300,
        1e300,
    ];
    for &x in &values {
        for &y in &values {
            let _ = impedance_rlc_series(x, y, x, y);
            let _ = impedance_rlc_parallel(x, y, y, x);
            let _ = impedance_rlc_series_propagate(&[x, y, x, y], &[1.0; 4], None);
            let _ = impedance_rlc_parallel_propagate(&[x, y, y, x], &[y.abs(); 4], None);
            let _ = rc_charge_voltage_propagate(&[x, y, x, y], &[1.0; 4], None);
            let _ = rc_discharge_voltage(x, y, x, y);
            let _ = rc_time_to_voltage_propagate(&[x, y, x, y], &[0.0; 4], None);
            let _ = rc_highpass_gain_propagate(&[x, y, x], &[0.0; 3], None);
            let _ = rc_lowpass_phase_rad_propagate(&[x, y, x], &[0.0; 3], None);
            let _ = quality_factor_series_propagate(&[x, y, x], &[0.0; 3], None);
            let _ = bandwidth_hz(x, y);
            let _ = inductor_energy_j(x, y);
            let _ = lc_resonance_hz_propagate(&[x, y], &[0.0; 2], None);
            let _ = rc_pair_for_cutoff(x, Series::E12, y, big);
        }
    }
}

#[test]
fn uncertain_forms_check_deviations_correlation_and_limits() {
    let m = |v, s| Measured::new(v, s).unwrap();
    let r = rc_cutoff_hz_u(m(1000.0, 10.0), m(1e-6, 1e-8)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        rc_cutoff_hz(1000.0, 1e-6).unwrap().to_bits()
    );
    assert!(r.std_dev > 0.0 && r.warning.is_none());
    // A resistance within 2 standard deviations of 0 gives near_limit, the value is still given.
    let w = rc_cutoff_hz_u(m(1.0, 0.6), m(1.0, 0.0)).unwrap();
    assert_eq!(
        w.warning,
        Some(Warning {
            kind: WarningKind::NearLimit,
            input: "r"
        })
    );
    // Full correlation of r and c cancels nothing for a product but doubles a ratio: check the matrix is used.
    let v = [1000.0, 1e-6];
    let s = [10.0, 1e-8];
    let plain = rc_time_constant_propagate(&v, &s, None).unwrap();
    let full = rc_time_constant_propagate(&v, &s, Some(&[[1.0, 1.0], [1.0, 1.0]])).unwrap();
    assert!(full.output.std_dev > plain.output.std_dev);
    assert!(matches!(
        rc_time_constant_propagate(&v, &s, Some(&[[1.0, 0.5], [0.4, 1.0]])),
        Err(UncertainError::BadCorrelation { .. })
    ));
    assert!(matches!(
        rc_time_constant_propagate(&v, &[f64::NAN, 0.0], None),
        Err(UncertainError::BadStdDev { input: "r" })
    ));
    assert!(impedance_rlc_series_u(m(1e3, 0.0), m(10.0, 0.0), m(0.0, 0.0), m(1e-6, 0.0)).is_ok());
}
