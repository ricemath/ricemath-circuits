//! Tests of the network, divider and best-pair functions against `tools/oracle/networks.py`.

use ricemath_circuits::*;

const DATA: &str = include_str!("data/networks.tsv");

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

fn series_of(name: &str) -> Series {
    match name {
        "E6" => Series::E6,
        "E12" => Series::E12,
        "E24" => Series::E24,
        _ => panic!("series {name}"),
    }
}

/// Relative tolerance of a value: a few rounding steps. Of a derivative: 1e-9 (`spec/uncertainty.md` section 5).
const VALUE_TOL: f64 = 1e-13;
const GRAD_TOL: f64 = 1e-9;

fn close(got: f64, want: f64, tol: f64, what: &str) {
    let scale = want.abs().max(f64::MIN_POSITIVE);
    assert!(
        (got - want).abs() <= tol * scale,
        "{what}: got {got:e}, want {want:e}"
    );
}

type Plain = fn(&[f64]) -> Result<Vec<f64>, Error>;

fn plain(name: &str) -> Plain {
    match name {
        "ohms_law_voltage" => |v| Ok(vec![ohms_law_voltage(v[0], v[1])?]),
        "ohms_law_current" => |v| Ok(vec![ohms_law_current(v[0], v[1])?]),
        "ohms_law_resistance" => |v| Ok(vec![ohms_law_resistance(v[0], v[1])?]),
        "power_from_voltage" => |v| Ok(vec![power_from_voltage(v[0], v[1])?]),
        "power_from_current" => |v| Ok(vec![power_from_current(v[0], v[1])?]),
        "voltage_divider" => |v| Ok(vec![voltage_divider(v[0], v[1], v[2])?]),
        "current_divider" => |v| Ok(vec![current_divider(v[0], v[1], v[2])?]),
        "voltage_divider_loaded" => |v| Ok(vec![voltage_divider_loaded(v[0], v[1], v[2], v[3])?]),
        "wheatstone_voltage" => |v| Ok(vec![wheatstone_voltage(v[0], v[1], v[2], v[3], v[4])?]),
        "wheatstone_unknown" => |v| Ok(vec![wheatstone_unknown(v[0], v[1], v[2])?]),
        "delta_to_wye" => |v| Ok(delta_to_wye(v[0], v[1], v[2])?.to_vec()),
        "wye_to_delta" => |v| Ok(wye_to_delta(v[0], v[1], v[2])?.to_vec()),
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

fn set(p: PropagatedSet<3, 3>) -> (Vec<f64>, Vec<f64>, Vec<f64>) {
    (
        p.outputs.iter().map(|o| o.value).collect(),
        p.outputs.iter().map(|o| o.std_dev).collect(),
        p.jacobian.iter().flatten().copied().collect(),
    )
}

fn a<const N: usize>(v: &[f64]) -> [f64; N] {
    v.try_into().unwrap()
}

fn prop(name: &str) -> Prop {
    match name {
        "ohms_law_voltage" => |v, s| Ok(one(ohms_law_voltage_propagate(&a(v), &a(s), None)?)),
        "ohms_law_current" => |v, s| Ok(one(ohms_law_current_propagate(&a(v), &a(s), None)?)),
        "ohms_law_resistance" => |v, s| Ok(one(ohms_law_resistance_propagate(&a(v), &a(s), None)?)),
        "power_from_voltage" => |v, s| Ok(one(power_from_voltage_propagate(&a(v), &a(s), None)?)),
        "power_from_current" => |v, s| Ok(one(power_from_current_propagate(&a(v), &a(s), None)?)),
        "voltage_divider" => |v, s| Ok(one(voltage_divider_propagate(&a(v), &a(s), None)?)),
        "current_divider" => |v, s| Ok(one(current_divider_propagate(&a(v), &a(s), None)?)),
        "voltage_divider_loaded" => {
            |v, s| Ok(one(voltage_divider_loaded_propagate(&a(v), &a(s), None)?))
        }
        "wheatstone_voltage" => |v, s| Ok(one(wheatstone_voltage_propagate(&a(v), &a(s), None)?)),
        "wheatstone_unknown" => |v, s| Ok(one(wheatstone_unknown_propagate(&a(v), &a(s), None)?)),
        "delta_to_wye" => |v, s| Ok(set(delta_to_wye_propagate(&a(v), &a(s), None)?)),
        "wye_to_delta" => |v, s| Ok(set(wye_to_delta_propagate(&a(v), &a(s), None)?)),
        _ => panic!("function {name}"),
    }
}

#[test]
fn functions_agree_with_the_oracle() {
    let mut count = 0;
    for f in rows("fn") {
        let (name, input) = (f[1], nums(f[2]));
        let (want, grad) = (nums(f[3]), nums(f[4]));
        let got = plain(name)(&input).unwrap();
        for (g, w) in got.iter().zip(&want) {
            close(*g, *w, VALUE_TOL, name);
        }
        let zeros = vec![0.0; input.len()];
        let (v, sd, jac) = prop(name)(&input, &zeros).unwrap();
        assert_eq!(v, got, "{name}: _propagate value has the plain bits");
        assert!(sd.iter().all(|s| *s == 0.0), "{name}: exact inputs give 0");
        assert_eq!(jac.len(), grad.len());
        for (j, g) in jac.iter().zip(&grad) {
            // A derivative may be 0 in the oracle: compare against the largest one of its row.
            let rowmax = grad.iter().fold(0.0_f64, |m, x| m.max(x.abs()));
            assert!(
                (j - g).abs() <= GRAD_TOL * rowmax.max(g.abs()),
                "{name}: derivative {j:e} vs {g:e}"
            );
        }
        count += 1;
    }
    assert_eq!(count, 12 * 12);
}

#[test]
fn slices_agree_with_the_oracle() {
    for f in rows("slice") {
        let (name, input, want) = (f[1], nums(f[2]), f[3].parse::<f64>().unwrap());
        let got = match name {
            "series" => series(&input),
            "parallel" => parallel(&input),
            "capacitors_series" => capacitors_series(&input),
            "capacitors_parallel" => capacitors_parallel(&input),
            _ => panic!("{name}"),
        }
        .unwrap();
        close(got, want, VALUE_TOL, name);
        // The `_u` form with a standard deviation of 1 % has the standard deviation of the oracle gradient.
        let ms: Vec<Measured<f64>> = input
            .iter()
            .map(|x| Measured::new(*x, x / 100.0).unwrap())
            .collect();
        let r = match name {
            "series" => series_u(&ms),
            "parallel" => parallel_u(&ms),
            "capacitors_series" => capacitors_series_u(&ms),
            _ => capacitors_parallel_u(&ms),
        }
        .unwrap();
        assert_eq!(r.value.to_bits(), got.to_bits());
        let g = nums(f[4]);
        let var: f64 = g
            .iter()
            .zip(&input)
            .map(|(g, x)| (g * x / 100.0).powi(2))
            .sum();
        close(r.std_dev, var.sqrt(), GRAD_TOL, name);
    }
}

#[test]
fn exact_parallel_matches_fractions() {
    let mut n = 0;
    for f in rows("exact") {
        let vals: Vec<u64> = f[1].split(' ').map(|x| x.parse().unwrap()).collect();
        let (num, den): (u64, u64) = (f[2].parse().unwrap(), f[3].parse().unwrap());
        assert_eq!(parallel_exact(&vals).unwrap(), (num, den));
        n += 1;
    }
    assert_eq!(n, 40);
    let big = rows("exact_overflow").next().unwrap();
    let vals: Vec<u64> = big[1].split(' ').map(|x| x.parse().unwrap()).collect();
    assert!(matches!(
        parallel_exact(&vals),
        Err(Error::Invalid {
            input: "values",
            ..
        })
    ));
    assert!(parallel_exact(&[]).is_err());
    assert!(parallel_exact(&[3, 0]).is_err());
    assert_eq!(parallel_exact(&[u64::MAX]).unwrap(), (u64::MAX, 1));
}

#[test]
fn divider_best_pair_equals_the_search_over_all_pairs() {
    let mut n = 0;
    for f in rows("divider") {
        let ratio: f64 = f[2].parse().unwrap();
        let (tmin, tmax): (f64, f64) = (f[3].parse().unwrap(), f[4].parse().unwrap());
        let want = (f[5].parse::<f64>().unwrap(), f[6].parse::<f64>().unwrap());
        assert_eq!(
            divider_best_pair(ratio, series_of(f[1]), tmin, tmax).unwrap(),
            want,
            "{f:?}"
        );
        n += 1;
    }
    assert_eq!(n, 20);
}

#[test]
fn resistor_best_pair_equals_the_search_over_all_pairs() {
    let mut n = 0;
    for f in rows("pair") {
        let value: f64 = f[2].parse().unwrap();
        let p = resistor_best_pair(value, series_of(f[1])).unwrap();
        let kind = match p.kind {
            PairKind::Single => "single",
            PairKind::Series => "series",
            PairKind::Parallel => "parallel",
            _ => "other",
        };
        assert_eq!(kind, f[3], "{f:?}");
        assert_eq!(
            (p.first, p.second),
            (f[4].parse().unwrap(), f[5].parse().unwrap()),
            "{f:?}"
        );
        close(p.value, f[6].parse().unwrap(), 1e-14, "found");
        n += 1;
    }
    assert_eq!(n, 19);
}

#[test]
fn equal_error_takes_the_smaller_total() {
    // Ratio 1/2: every equal pair is exact. The smallest total in range wins.
    assert_eq!(
        divider_best_pair(0.5, Series::E12, 100.0, 100_000.0).unwrap(),
        (56.0, 56.0)
    );
    assert_eq!(
        divider_best_pair(0.5, Series::E12, 2500.0, 100_000.0).unwrap(),
        (1500.0, 1500.0)
    );
}

#[test]
fn delta_to_wye_and_back_gives_the_start_values() {
    for f in rows("fn").filter(|f| f[1] == "delta_to_wye") {
        let d = nums(f[2]);
        let w = delta_to_wye(d[0], d[1], d[2]).unwrap();
        let back = wye_to_delta(w[0], w[1], w[2]).unwrap();
        for (b, x) in back.iter().zip(&d) {
            close(*b, *x, 1e-12, "round trip");
        }
        // And the other way.
        let d2 = wye_to_delta(d[0], d[1], d[2]).unwrap();
        let w2 = delta_to_wye(d2[0], d2[1], d2[2]).unwrap();
        for (b, x) in w2.iter().zip(&d) {
            close(*b, *x, 1e-12, "round trip");
        }
    }
}

fn names(r: Result<f64, Error>) -> &'static str {
    match r {
        Err(Error::Invalid { input, .. }) => input,
        other => panic!("expected an error, got {other:?}"),
    }
}

#[test]
fn each_non_finite_input_gives_an_error_that_names_it() {
    let bad = [f64::NAN, f64::INFINITY, f64::NEG_INFINITY];
    for x in bad {
        non_finite_laws(x);
        non_finite_networks(x);
    }
}

fn non_finite_laws(x: f64) {
    {
        assert_eq!(names(ohms_law_voltage(x, 1.0)), "current");
        assert_eq!(names(ohms_law_voltage(1.0, x)), "resistance");
        assert_eq!(names(ohms_law_current(x, 1.0)), "voltage");
        assert_eq!(names(ohms_law_current(1.0, x)), "resistance");
        assert_eq!(names(ohms_law_resistance(1.0, x)), "current");
        assert_eq!(names(power_from_voltage(1.0, x)), "resistance");
        assert_eq!(names(power_from_current(x, 1.0)), "current");
    }
}

fn non_finite_networks(x: f64) {
    {
        assert_eq!(names(voltage_divider(x, 1.0, 1.0)), "v_in");
        assert_eq!(names(voltage_divider(1.0, x, 1.0)), "r_top");
        assert_eq!(names(voltage_divider(1.0, 1.0, x)), "r_bottom");
        assert_eq!(names(current_divider(1.0, x, 1.0)), "r_branch");
        assert_eq!(names(voltage_divider_loaded(1.0, 1.0, x, 1.0)), "r_bottom");
        assert_eq!(names(voltage_divider_loaded(1.0, 1.0, 1.0, x)), "r_load");
        assert_eq!(names(wheatstone_voltage(1.0, 1.0, x, 1.0, 1.0)), "r2");
        assert_eq!(names(wheatstone_unknown(1.0, 1.0, x)), "r3");
        assert_eq!(names(series(&[1.0, x])), "values");
        assert_eq!(names(parallel(&[x])), "values");
        assert!(delta_to_wye(1.0, x, 1.0).is_err());
        assert!(wye_to_delta(x, 1.0, 1.0).is_err());
        assert_eq!(
            names(resistor_best_pair(x, Series::E12).map(|p| p.value)),
            "value"
        );
        assert_eq!(
            names(divider_best_pair(x, Series::E12, 1.0, 2.0).map(|p| p.0)),
            "ratio"
        );
        assert!(divider_best_pair(0.5, Series::E12, x, 2.0).is_err());
        assert!(divider_best_pair(0.5, Series::E12, 1.0, x).is_err());
    }
}

#[test]
fn each_limit_of_the_network_functions_gives_an_error_that_names_it() {
    assert_eq!(names(ohms_law_voltage(1.0, -1.0)), "resistance");
    assert_eq!(names(ohms_law_current(1.0, 0.0)), "resistance");
    assert_eq!(names(ohms_law_resistance(1.0, 0.0)), "current");
    assert_eq!(names(power_from_voltage(1.0, 0.0)), "resistance");
    assert_eq!(names(power_from_current(1.0, -1.0)), "resistance");
    each_divider_limit();
}

fn each_divider_limit() {
    assert_eq!(names(voltage_divider(1.0, -1.0, 1.0)), "r_top");
    assert_eq!(names(voltage_divider(1.0, 0.0, 0.0)), "r_bottom");
    assert_eq!(names(current_divider(1.0, 0.0, 0.0)), "r_other");
    assert_eq!(
        names(voltage_divider_loaded(1.0, 1.0, 0.0, 1.0)),
        "r_bottom"
    );
    assert_eq!(names(voltage_divider_loaded(1.0, 1.0, 1.0, 0.0)), "r_load");
    assert_eq!(names(voltage_divider_loaded(1.0, -1.0, 1.0, 1.0)), "r_top");
    assert_eq!(names(wheatstone_voltage(1.0, 0.0, 1.0, 1.0, 1.0)), "r1");
    assert_eq!(names(wheatstone_unknown(0.0, 1.0, 1.0)), "r1");
    assert_eq!(names(series(&[])), "values");
    assert_eq!(names(series(&[-1.0])), "values");
    assert_eq!(names(parallel(&[0.0])), "values");
    assert_eq!(names(capacitors_series(&[0.0])), "values");
    assert_eq!(names(capacitors_parallel(&[-1e-9])), "values");
    assert!(delta_to_wye(0.0, 1.0, 1.0).is_err());
    assert!(wye_to_delta(1.0, 1.0, -1.0).is_err());
}

#[test]
fn each_limit_of_the_best_pair_functions_gives_an_error_that_names_it() {
    assert_eq!(
        names(resistor_best_pair(1e-13, Series::E12).map(|p| p.value)),
        "value"
    );
    assert_eq!(
        names(resistor_best_pair(1e16, Series::E12).map(|p| p.value)),
        "value"
    );
    for r in [0.0, 1.0, -0.5, 1.5] {
        assert_eq!(
            names(divider_best_pair(r, Series::E12, 1.0, 2.0).map(|p| p.0)),
            "ratio"
        );
    }
    assert_eq!(
        names(divider_best_pair(0.5, Series::E12, 0.0, 2.0).map(|p| p.0)),
        "total_min"
    );
    assert_eq!(
        names(divider_best_pair(0.5, Series::E12, 5.0, 2.0).map(|p| p.0)),
        "total_max"
    );
    assert_eq!(
        names(divider_best_pair(0.5, Series::E12, 1.0, 1e16).map(|p| p.0)),
        "total_max"
    );
    // No pair has a total in this window.
    assert_eq!(
        names(divider_best_pair(0.5, Series::E3, 1e-13, 1e-13).map(|p| p.0)),
        "total_min"
    );
}

#[test]
fn overflow_and_extreme_inputs_never_panic() {
    let big = f64::MAX;
    let tiny = f64::MIN_POSITIVE;
    assert!(ohms_law_voltage(big, big).is_err());
    assert!(ohms_law_current(big, tiny).is_err());
    assert!(power_from_voltage(big, 1.0).is_err());
    assert!(series(&[big, big]).is_err());
    assert!(parallel(&[tiny, tiny]).is_err() || parallel(&[tiny, tiny]).is_ok());
    assert!(voltage_divider(big, 1.0, big).is_ok() || voltage_divider(big, 1.0, big).is_err());
    let values = [0.0, tiny, 1.0, big, -big, f64::NAN, f64::INFINITY, 5e-324];
    for &x in &values {
        for &y in &values {
            let _ = voltage_divider_loaded(x, y, x, y);
            let _ = wheatstone_voltage(x, y, x, y, x);
            let _ = delta_to_wye(x, y, x);
            let _ = wye_to_delta(x, y, y);
            let _ = wheatstone_unknown_propagate(&[x, y, x], &[0.0; 3], None);
            let _ = voltage_divider_propagate(&[x, y, x], &[y.abs(), 1.0, 1.0], None);
            let _ = delta_to_wye_propagate(&[x, y, y], &[1.0; 3], None);
        }
    }
}

#[test]
fn uncertain_forms_check_deviations_correlation_and_limits() {
    let m = |v, s| Measured::new(v, s).unwrap();
    // The value of `_u` has the bits of the plain call.
    let r = voltage_divider_u(m(10.0, 0.1), m(1000.0, 10.0), m(2200.0, 20.0)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        voltage_divider(10.0, 1000.0, 2200.0).unwrap().to_bits()
    );
    assert!(r.std_dev > 0.0 && r.warning.is_none());
    // A resistance within 2 standard deviations of 0 gives near_limit, the value is still given.
    let w = ohms_law_current_u(m(1.0, 0.0), m(1.0, 0.6)).unwrap();
    assert_eq!(
        w.warning,
        Some(Warning {
            kind: WarningKind::NearLimit,
            input: "resistance"
        })
    );
    let w = series_u(&[m(1.0, 0.6)]).unwrap();
    assert_eq!(w.warning.map(|x| x.input), Some("values"));
    // A nominal value outside the range stays an error.
    assert!(ohms_law_current_u(m(1.0, 0.0), m(0.0, 0.1)).is_err());
    // The error names the input of a bad deviation.
    let e = voltage_divider_propagate(&[1.0, 1.0, 1.0], &[0.0, f64::NAN, 0.0], None).unwrap_err();
    assert_eq!(e, UncertainError::BadStdDev { input: "r_top" });
    assert!(series_u(&[]).is_err());
    // Correlation: rejected when not symmetric, diagonal not 1.
    let skew = [[1.0, 0.5], [0.4, 1.0]];
    assert!(matches!(
        ohms_law_voltage_propagate(&[1.0, 1.0], &[0.1, 0.1], Some(&skew)),
        Err(UncertainError::BadCorrelation { .. })
    ));
    // Fully correlated voltage and resistance of P = V^2 / R: sd = |dP/dV| sv + |dP/dR| sr when the signs agree.
    let corr = [[1.0, 1.0], [1.0, 1.0]];
    let p = power_from_voltage_propagate(&[10.0, 100.0], &[0.1, 1.0], Some(&corr)).unwrap();
    let want = (p.gradient[0] * 0.1 + p.gradient[1] * 1.0).abs();
    assert!((p.output.std_dev - want).abs() < 1e-15);
}

/// A fixed-seed generator and a normal variate (Box-Muller).
struct Rng(u64);
impl Rng {
    fn uniform(&mut self) -> f64 {
        self.0 = self
            .0
            .wrapping_mul(6_364_136_223_846_793_005)
            .wrapping_add(1_442_695_040_888_963_407);
        let bits = self.0 >> 11;
        let high = u32::try_from(bits >> 21).unwrap();
        let low = u32::try_from(bits & 0x1F_FFFF).unwrap();
        (f64::from(high) * 2_097_152.0 + f64::from(low) + 0.5) / 9_007_199_254_740_992.0
    }
    fn normal(&mut self) -> f64 {
        let (u, v) = (self.uniform(), self.uniform());
        (-2.0 * u.ln()).sqrt() * (2.0 * core::f64::consts::PI * v).cos()
    }
}

fn sd_of(samples: &[f64]) -> f64 {
    let n = f64::from(u32::try_from(samples.len()).unwrap());
    let mean = samples.iter().sum::<f64>() / n;
    (samples.iter().map(|x| (x - mean).powi(2)).sum::<f64>() / (n - 1.0)).sqrt()
}

#[test]
fn monte_carlo_agrees_with_the_standard_deviation_of_three_functions() {
    let mut rng = Rng(20_261_225);
    let n = 40_000;
    let (mut a, mut b, mut c) = (vec![], vec![], vec![]);
    for _ in 0..n {
        let (z1, z2, z3) = (rng.normal(), rng.normal(), rng.normal());
        // Independent inputs: V = I R, 1 % deviations.
        a.push(ohms_law_voltage(2.0 * (1.0 + 0.01 * z1), 100.0 * (1.0 + 0.01 * z2)).unwrap());
        // Divider.
        b.push(
            voltage_divider(
                10.0 * (1.0 + 0.01 * z1),
                1000.0 * (1.0 + 0.01 * z2),
                2200.0 * (1.0 + 0.01 * z3),
            )
            .unwrap(),
        );
        // Correlated voltage and resistance (r = 0.8) of P = V^2 / R.
        let zr = 0.8 * z1 + 0.6 * z2;
        c.push(power_from_voltage(10.0 * (1.0 + 0.01 * z1), 100.0 * (1.0 + 0.01 * zr)).unwrap());
    }
    let m = |v, s| Measured::new(v, s).unwrap();
    let ua = ohms_law_voltage_u(m(2.0, 0.02), m(100.0, 1.0)).unwrap();
    let ub = voltage_divider_u(m(10.0, 0.1), m(1000.0, 10.0), m(2200.0, 22.0)).unwrap();
    let corr = [[1.0, 0.8], [0.8, 1.0]];
    let uc = power_from_voltage_propagate(&[10.0, 100.0], &[0.1, 1.0], Some(&corr)).unwrap();
    for (samples, sd) in [(&a, ua.std_dev), (&b, ub.std_dev), (&c, uc.output.std_dev)] {
        let mc = sd_of(samples);
        assert!((mc - sd).abs() < 0.03 * sd, "monte carlo {mc} vs {sd}");
    }
}
