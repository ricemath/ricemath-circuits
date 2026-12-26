//! Tests of the E series and `tolerance` against fixtures of `tools/oracle/e_series.py`.

use ricemath_circuits::*;

const DATA: &str = include_str!("data/e_series.tsv");

fn series_of(name: &str) -> Series {
    match name {
        "E3" => Series::E3,
        "E6" => Series::E6,
        "E12" => Series::E12,
        "E24" => Series::E24,
        "E48" => Series::E48,
        "E96" => Series::E96,
        "E192" => Series::E192,
        _ => panic!("unknown series {name}"),
    }
}

const ALL: [(&str, Series); 7] = [
    ("E3", Series::E3),
    ("E6", Series::E6),
    ("E12", Series::E12),
    ("E24", Series::E24),
    ("E48", Series::E48),
    ("E96", Series::E96),
    ("E192", Series::E192),
];

fn rows(kind: &str) -> impl Iterator<Item = Vec<&'static str>> + '_ {
    DATA.lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(move |f| f[0] == kind)
}

fn f(s: &str) -> f64 {
    s.parse().unwrap()
}

fn is_invalid(e: Error, input: &str) -> bool {
    matches!(e, Error::Invalid { input: i, .. } if i == input)
}

#[test]
fn tables_agree_with_the_oracle() {
    let mut n = 0;
    for r in rows("table") {
        let d: u16 = r[3].parse().unwrap();
        assert_eq!(
            e_series_values(series_of(r[1]))[r[2].parse::<usize>().unwrap()],
            d
        );
        n += 1;
    }
    assert_eq!(n, 3 + 6 + 12 + 24 + 48 + 96 + 192);
}

#[test]
fn count_equals_name() {
    for (name, s) in ALL {
        assert_eq!(
            e_series_values(s).len(),
            name[1..].parse::<usize>().unwrap(),
            "{name}"
        );
    }
}

#[test]
fn series_are_nested() {
    for (small, big) in [(Series::E12, Series::E24), (Series::E48, Series::E96)] {
        for d in e_series_values(small) {
            assert!(e_series_values(big).contains(d));
        }
    }
    for (small, big) in [
        (Series::E3, Series::E6),
        (Series::E6, Series::E12),
        (Series::E96, Series::E192),
    ] {
        let b = e_series_values(big);
        let expect: Vec<u16> = b.iter().step_by(2).copied().collect();
        assert_eq!(e_series_values(small), &expect[..]);
    }
    assert!(e_series_values(Series::E192).contains(&920));
    assert!(!e_series_values(Series::E192).contains(&919));
}

#[test]
fn cases_agree_with_the_oracle() {
    let mut n = 0;
    for r in rows("case") {
        let s = series_of(r[1]);
        let v = f(r[2]);
        assert_eq!(
            e_series_below(v, s).unwrap().to_bits(),
            f(r[3]).to_bits(),
            "below {v} {}",
            r[1]
        );
        assert_eq!(
            e_series_above(v, s).unwrap().to_bits(),
            f(r[4]).to_bits(),
            "above {v} {}",
            r[1]
        );
        assert_eq!(
            nearest_e_series(v, s).unwrap().to_bits(),
            f(r[5]).to_bits(),
            "nearest {v} {}",
            r[1]
        );
        assert_eq!(is_e_series(v, s), r[6] == "1", "is {v} {}", r[1]);
        n += 1;
    }
    assert_eq!(n, 7 * 50);
}

#[test]
fn tolerance_agrees_with_the_oracle() {
    let mut n = 0;
    for r in rows("tol") {
        let m = tolerance(f(r[1]), f(r[2])).unwrap();
        assert_eq!(m.value(), f(r[1]));
        let want = f(r[3]);
        assert!(
            (m.std_dev() - want).abs() <= 1e-12 * want.abs().max(f64::MIN_POSITIVE),
            "{r:?}"
        );
        n += 1;
    }
    assert_eq!(n, 40);
}

#[test]
fn tolerance_invalid_inputs() {
    assert!(is_invalid(tolerance(f64::NAN, 5.0).unwrap_err(), "value"));
    assert!(is_invalid(
        tolerance(f64::INFINITY, 5.0).unwrap_err(),
        "value"
    ));
    assert!(is_invalid(tolerance(1.0, -1.0).unwrap_err(), "percent"));
    assert!(is_invalid(tolerance(1.0, f64::NAN).unwrap_err(), "percent"));
    assert!(is_invalid(
        tolerance(1.0, f64::INFINITY).unwrap_err(),
        "percent"
    ));
    assert!(is_invalid(tolerance(f64::MAX, 1e10).unwrap_err(), "value"));
    assert_eq!(tolerance(10.0, 0.0).unwrap().std_dev(), 0.0);
}

#[test]
fn invalid_values_name_the_argument() {
    for bad in [
        f64::NAN,
        f64::INFINITY,
        f64::NEG_INFINITY,
        0.0,
        -1.0,
        1e-13,
        1.1e15,
    ] {
        assert!(
            is_invalid(e_series_below(bad, Series::E12).unwrap_err(), "value"),
            "{bad}"
        );
        assert!(is_invalid(
            e_series_above(bad, Series::E12).unwrap_err(),
            "value"
        ));
        assert!(is_invalid(
            nearest_e_series(bad, Series::E12).unwrap_err(),
            "value"
        ));
        assert!(!is_e_series(bad, Series::E12));
    }
}

#[test]
fn range_ends() {
    assert_eq!(e_series_below(1e15, Series::E192).unwrap(), 1e15);
    assert_eq!(e_series_above(1e15, Series::E192).unwrap(), 1e15);
    assert_eq!(e_series_above(9.5e14, Series::E3).unwrap(), 1e15);
    assert_eq!(e_series_below(1e-12, Series::E3).unwrap(), 1e-12);
    assert_eq!(nearest_e_series(1e-12, Series::E24).unwrap(), 1e-12);
    assert!(is_e_series(4.7e-6, Series::E12));
    assert!(is_e_series(100.0, Series::E3));
}

#[test]
fn nearest_is_by_ratio() {
    // 3.0 is closer to 2.2 by difference? 3.0-2.2=0.8, 4.7-3.0=1.7; ratios 1.364 and 1.567.
    assert_eq!(nearest_e_series(3.0, Series::E3).unwrap(), 2.2);
    // 3.2 in E3: ratio to 2.2 is 1.4545, to 4.7 is 1.469, so 2.2 although the mean of 2.2 and 4.7 is 3.45.
    assert_eq!(nearest_e_series(3.2, Series::E3).unwrap(), 2.2);
    assert_eq!(nearest_e_series(3.3, Series::E3).unwrap(), 4.7);
}

#[test]
fn tolerances_per_series() {
    let want = [20.0, 10.0, 5.0, 2.0, 1.0, 0.5];
    for ((_, s), w) in ALL.iter().skip(1).zip(want) {
        assert_eq!(series_tolerance_percent(*s), Ok(w));
    }
}

#[test]
fn e3_tolerance_has_no_value() {
    assert_eq!(
        series_tolerance_percent(Series::E3),
        Err(Error::NoValue { input: "series" })
    );
}

#[test]
fn u_forms_equal_plain_bits() {
    let u = nearest_e_series_u(Measured::new(5000.0, 1.0).unwrap(), Series::E24).unwrap();
    assert_eq!(
        u.value.to_bits(),
        nearest_e_series(5000.0, Series::E24).unwrap().to_bits()
    );
    assert_eq!(u.std_dev, 0.0);
    assert!(u.warning.is_none());
    let b = e_series_below_u(Measured::new(5000.0, 1.0).unwrap(), Series::E24).unwrap();
    assert_eq!(b.value, e_series_below(5000.0, Series::E24).unwrap());
    let a = e_series_above_u(Measured::new(5000.0, 1.0).unwrap(), Series::E24).unwrap();
    assert_eq!(a.value, e_series_above(5000.0, Series::E24).unwrap());
}

#[test]
fn step_is_unavailable_and_small_step_warns() {
    // 4700 is a step of below: just under 4700 gives 4300 (E24), 4700 gives 4700.
    let e = e_series_below_u(Measured::new(4700.0, 100.0).unwrap(), Series::E24).unwrap_err();
    assert!(matches!(e, UncertainError::Unavailable(_)));
    assert!(e.to_string().starts_with("unavailable: "));
    // A huge standard deviation makes the step 1 % of it: warning, std_dev 0.
    let w = e_series_below_u(Measured::new(1000.0, 1e6).unwrap(), Series::E3);
    assert!(w.is_err() || w.unwrap().warning.is_some());
    let w = nearest_e_series_u(Measured::new(1e-12, 1e-14).unwrap(), Series::E3).unwrap();
    assert_eq!(
        w.warning,
        Some(Warning {
            kind: WarningKind::NearLimit,
            input: "value"
        })
    );
    assert_eq!(
        w.to_string(),
        "0.000000000001 +/- 0 (warning: near_limit: value)"
    );
}

#[test]
fn u_and_propagate_errors() {
    assert!(matches!(
        Measured::new(1.0, f64::NAN).map_err(UncertainError::from),
        Err(UncertainError::BadStdDev { .. })
    ));
    assert!(matches!(
        Measured::new(1.0, f64::INFINITY).map_err(UncertainError::from),
        Err(UncertainError::BadStdDev { .. })
    ));
    assert!(matches!(
        Measured::new(1.0, -0.1).map_err(UncertainError::from),
        Err(UncertainError::BadStdDev { .. })
    ));
    let e = nearest_e_series_u(Measured::exact(0.0), Series::E12).unwrap_err();
    assert_eq!(e.to_string(), "`value` must be from 1e-12 to 1e15");
    let e = nearest_e_series_propagate(&[1.0], &[-1.0], None, Series::E12).unwrap_err();
    assert_eq!(
        e.to_string(),
        "std_dev of input `value` is negative, infinite or NaN"
    );
    let e = nearest_e_series_propagate(&[1.0], &[0.0], Some(&[[0.5]]), Series::E12).unwrap_err();
    assert_eq!(
        e.to_string(),
        "correlation matrix has a diagonal other than 1"
    );
    let e =
        nearest_e_series_propagate(&[1.0], &[0.0], Some(&[[f64::NAN]]), Series::E12).unwrap_err();
    assert!(matches!(e, UncertainError::BadCorrelation { .. }));
    let p = nearest_e_series_propagate(&[1.0], &[0.0], Some(&[[1.0]]), Series::E12).unwrap();
    assert_eq!(p.gradient, [0.0]);
    assert!(e_series_below_propagate(&[f64::NAN], &[0.0], None, Series::E6).is_err());
    assert!(e_series_above_propagate(&[1.0], &[f64::NAN], None, Series::E6).is_err());
}

#[test]
fn display_texts() {
    assert_eq!(
        Uncertain {
            value: 1.5,
            std_dev: 0.25,
            warning: None
        }
        .to_string(),
        "1.5 +/- 0.25"
    );
    assert_eq!(Unavailable { reason: "x" }.to_string(), "unavailable: x");
    assert_eq!(
        UncertainError::BadStdDev { input: "" }.to_string(),
        "std_dev is negative, infinite or NaN"
    );
    assert_eq!(
        tolerance(1.0, -1.0).unwrap_err().to_string(),
        "`percent` must be finite and not negative"
    );
}

#[test]
fn no_value_panics() {
    let specials = [
        0.0,
        -0.0,
        f64::NAN,
        f64::INFINITY,
        f64::NEG_INFINITY,
        f64::MIN_POSITIVE,
        f64::MAX,
        1e-12,
        1e15,
    ];
    for (_, s) in ALL {
        for v in specials {
            let _ = e_series_below(v, s);
            let _ = e_series_above(v, s);
            let _ = nearest_e_series(v, s);
            let _ = is_e_series(v, s);
            for sd in specials {
                let _ = nearest_e_series_propagate(&[v], &[sd], None, s);
            }
        }
    }
}
