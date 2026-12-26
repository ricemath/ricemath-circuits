//! Tests of colour codes, number marks and wire gauges against `tools/oracle/color_wire.py`.
#![expect(clippy::float_cmp, reason = "exact values are compared on purpose")]
use ricemath_circuits::*;

const DATA: &str = include_str!("data/color_wire.tsv");
const TSV: &str = include_str!("../spec/color_codes.tsv");

fn rows(kind: &str) -> Vec<Vec<&'static str>> {
    DATA.lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(|f| f[0] == kind)
        .collect()
}

fn f(s: &str) -> f64 {
    s.parse().unwrap()
}

fn close(a: f64, b: f64, rel: f64) -> bool {
    (a - b).abs() <= rel * b.abs().max(1e-300)
}

fn color(name: &str) -> Color {
    match name {
        "black" => Color::Black,
        "brown" => Color::Brown,
        "red" => Color::Red,
        "orange" => Color::Orange,
        "yellow" => Color::Yellow,
        "green" => Color::Green,
        "blue" => Color::Blue,
        "violet" => Color::Violet,
        "grey" => Color::Grey,
        "white" => Color::White,
        "gold" => Color::Gold,
        "silver" => Color::Silver,
        "none" => Color::None,
        _ => panic!("colour {name}"),
    }
}

fn names(bands: &str) -> Vec<Color> {
    bands.split(',').map(color).collect()
}

fn bad(e: Error, input: &str) -> bool {
    matches!(e, Error::Invalid { input: i, .. } if i == input)
}

#[test]
fn colors_agree_with_the_oracle() {
    let cases = rows("color");
    assert_eq!(cases.len(), 60);
    for r in cases {
        let bands = names(r[1]);
        let got = resistor_from_colors(&bands).unwrap();
        assert_eq!(got.value.to_bits(), f(r[2]).to_bits(), "{}", r[1]);
        assert_eq!(got.tolerance_percent, f(r[3]), "{}", r[1]);
        let tc = if r[4] == "-" { None } else { Some(f(r[4])) };
        assert_eq!(got.temp_coeff_ppm, tc, "{}", r[1]);
    }
}

#[test]
fn spec_table_agrees_with_the_code() {
    for l in TSV.lines().skip(1) {
        let c: Vec<_> = l.split('\t').collect();
        let col = color(c[0]);
        if let Some(d) = col.digit() {
            assert_eq!(c[1], d.to_string());
        } else {
            assert_eq!(c[1], "");
        }
        if !c[3].is_empty() {
            let mut bands = vec![Color::Brown, Color::Black, Color::Black, col];
            if col == Color::None {
                bands.truncate(3);
            }
            assert_eq!(
                resistor_from_colors(&bands).unwrap().tolerance_percent,
                f(c[3])
            );
        }
        if !c[4].is_empty() {
            let bands = [
                Color::Brown,
                Color::Black,
                Color::Black,
                Color::Black,
                Color::Brown,
                col,
            ];
            assert_eq!(
                resistor_from_colors(&bands).unwrap().temp_coeff_ppm,
                Some(f(c[4]))
            );
        }
    }
}

#[test]
fn value_goes_to_colours_and_back() {
    for nb in [3_usize, 4, 5] {
        for r in rows("color")
            .into_iter()
            .filter(|r| r[1].split(',').count() == nb)
        {
            let mut out = [Color::None; 6];
            let v = f(r[2]);
            let t = f(r[3]);
            if (nb == 3 && t != 20.0) || r[1].starts_with("black") {
                continue; // a leading zero digit is not a canonical reading
            }
            resistor_color_code(v, t, nb, &mut out).unwrap();
            let back = resistor_from_colors(&out[..nb]).unwrap();
            assert_eq!(back.value.to_bits(), v.to_bits(), "{}", r[1]);
            assert_eq!(back.tolerance_percent, t);
        }
    }
    let mut out = [Color::None; 4];
    resistor_color_code(4700.0, 5.0, 4, &mut out).unwrap();
    assert_eq!(out, [Color::Yellow, Color::Violet, Color::Red, Color::Gold]);
}

#[test]
fn color_errors() {
    let mut out = [Color::None; 6];
    assert!(bad(
        resistor_from_colors(&[Color::Red; 2]).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_from_colors(&[Color::Red; 7]).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_from_colors(&[Color::Gold, Color::Red, Color::Red]).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_from_colors(&[Color::Red, Color::Red, Color::None]).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_from_colors(&[Color::Red, Color::Red, Color::Red, Color::Black]).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_from_colors(
            &[Color::Red; 3]
                .iter()
                .chain(&[Color::Red, Color::Red, Color::White])
                .copied()
                .collect::<Vec<_>>()
        )
        .unwrap_err(),
        "bands"
    ));
    for v in [
        f64::NAN,
        f64::INFINITY,
        f64::NEG_INFINITY,
        0.0,
        -1.0,
        1e12,
        4710.0,
    ] {
        assert!(
            bad(
                resistor_color_code(v, 5.0, 4, &mut out).unwrap_err(),
                "value"
            ),
            "{v}"
        );
    }
    for t in [f64::NAN, f64::INFINITY, 3.0, -5.0] {
        assert!(bad(
            resistor_color_code(4700.0, t, 4, &mut out).unwrap_err(),
            "tolerance_percent"
        ));
    }
    assert!(bad(
        resistor_color_code(4700.0, 5.0, 3, &mut out).unwrap_err(),
        "tolerance_percent"
    ));
    assert!(bad(
        resistor_color_code(4700.0, 5.0, 6, &mut out).unwrap_err(),
        "bands"
    ));
    assert!(bad(
        resistor_color_code(4700.0, 5.0, 4, &mut out[..3]).unwrap_err(),
        "out"
    ));
    assert!(bad(
        resistor_color_code(4710.0, 5.0, 4, &mut out).unwrap_err(),
        "value"
    ));
    resistor_color_code(4710.0, 5.0, 5, &mut out).unwrap();
}

#[test]
fn color_forms() {
    let mut out = [Color::None; 4];
    let u = resistor_color_code_u(Measured::new(4700.0, 0.0).unwrap(), 5.0, 4, &mut out).unwrap();
    assert_eq!((u.value, u.std_dev, u.warning), (4700.0, 0.0, None));
    let e =
        resistor_color_code_u(Measured::new(4700.0, 100.0).unwrap(), 5.0, 4, &mut out).unwrap_err();
    assert!(matches!(e, UncertainError::Unavailable(_)));
    let e = resistor_color_code_propagate(&[4700.0], &[-1.0], None, 5.0, 4, &mut out).unwrap_err();
    assert_eq!(e, UncertainError::BadStdDev { input: "value" });
    let e = resistor_color_code_propagate(&[4700.0], &[0.0], Some(&[[0.5]]), 5.0, 4, &mut out)
        .unwrap_err();
    assert!(matches!(e, UncertainError::BadCorrelation { .. }));
    let e = resistor_color_code_u(Measured::exact(f64::NAN), 5.0, 4, &mut out).unwrap_err();
    assert!(matches!(e, UncertainError::Plain(_)));
}

#[test]
fn marks_agree_with_the_oracle() {
    let (r, c) = (rows("rmark"), rows("cmark"));
    assert!(r.len() > 100 && c.len() > 40);
    for x in r {
        assert_eq!(
            resistor_from_mark(x[1]).unwrap().to_bits(),
            f(x[2]).to_bits(),
            "{}",
            x[1]
        );
    }
    for x in c {
        assert_eq!(
            capacitor_from_mark(x[1]).unwrap().to_bits(),
            f(x[2]).to_bits(),
            "{}",
            x[1]
        );
    }
}

#[test]
fn mark_errors() {
    for t in [
        "", "4", "47", "4R7K", "4X7", "R", "4 7", "47é", "47001", "K", "4.7", "-47",
    ] {
        assert!(bad(resistor_from_mark(t).unwrap_err(), "text"), "{t:?}");
    }
    for t in ["", "4X7", "p", "12345", "4n7u", "1-2"] {
        assert!(bad(capacitor_from_mark(t).unwrap_err(), "text"), "{t:?}");
    }
    assert_eq!(resistor_from_mark("000").unwrap(), 0.0);
}

#[test]
fn awg_agrees_with_the_oracle() {
    let cases = rows("awg");
    assert_eq!(cases.len(), 64);
    for r in cases {
        let n: i32 = r[1].parse().unwrap();
        assert!(close(awg_diameter_mm(n).unwrap(), f(r[2]), 1e-13), "d {n}");
        assert!(close(awg_area_mm2(n).unwrap(), f(r[3]), 1e-13), "a {n}");
    }
    assert_eq!(awg_diameter_mm(36).unwrap(), 0.127);
    assert!(close(awg_diameter_mm(-3).unwrap(), 11.684, 1e-14));
    assert!(close(
        awg_diameter_mm(0).unwrap(),
        awg_diameter_mm(1).unwrap() * 92.0_f64.powf(1.0 / 39.0),
        1e-12
    ));
}

#[test]
fn awg_inverse_and_derivative() {
    for r in rows("awgfrom") {
        let d = f(r[1]);
        assert!(
            close(awg_from_diameter_mm(d).unwrap(), f(r[2]), 1e-12),
            "{d}"
        );
        let p = awg_from_diameter_mm_propagate(&[d], &[0.0], None).unwrap();
        assert!(close(p.gradient[0], f(r[3]), 1e-12));
        let u = awg_from_diameter_mm_u(Measured::new(d, d * 1e-3).unwrap()).unwrap();
        assert!(close(u.std_dev, (f(r[3]) * d * 1e-3).abs(), 1e-12));
    }
    for n in -3..=60 {
        let d = awg_diameter_mm(n).unwrap();
        assert!(
            close(awg_from_diameter_mm(d).unwrap(), f64::from(n), 1e-12),
            "{n}"
        );
    }
}

#[test]
fn awg_errors() {
    for n in [-4, 61, i32::MIN, i32::MAX] {
        assert!(bad(awg_diameter_mm(n).unwrap_err(), "gauge"));
        assert!(bad(awg_area_mm2(n).unwrap_err(), "gauge"));
    }
    for d in [
        f64::NAN,
        f64::INFINITY,
        f64::NEG_INFINITY,
        0.0,
        -1.0,
        12.0,
        0.001,
    ] {
        assert!(
            bad(awg_from_diameter_mm(d).unwrap_err(), "diameter_mm"),
            "{d}"
        );
    }
    let e = awg_from_diameter_mm_propagate(&[0.127], &[f64::NAN], None).unwrap_err();
    assert_eq!(
        e,
        UncertainError::BadStdDev {
            input: "diameter_mm"
        }
    );
    let u = awg_from_diameter_mm_u(Measured::new(11.6, 0.3).unwrap()).unwrap();
    assert_eq!(u.warning.unwrap().kind, WarningKind::NearLimit);
}

#[test]
fn wire_resistance_agrees_with_the_oracle() {
    let cases = rows("res");
    assert_eq!(cases.len(), 40);
    for r in cases {
        let (l, a, rho) = (f(r[1]), f(r[2]), f(r[3]));
        assert!(close(wire_resistance(l, a, rho).unwrap(), f(r[4]), 1e-13));
        let p = wire_resistance_propagate(&[l, a, rho], &[0.0; 3], None).unwrap();
        for k in 0..3 {
            assert!(close(p.gradient[k], f(r[5 + k]), 1e-12), "{k}");
        }
        let sd = [l * 0.01, a * 0.02, rho * 0.03];
        let u = wire_resistance_u(
            Measured::new(l, sd[0]).unwrap(),
            Measured::new(a, sd[1]).unwrap(),
            Measured::new(rho, sd[2]).unwrap(),
        )
        .unwrap();
        let var: f64 = (0..3).map(|k| (f(r[5 + k]) * sd[k]).powi(2)).sum();
        assert!(close(u.std_dev, var.sqrt(), 1e-12));
        assert_eq!(
            u.value.to_bits(),
            wire_resistance(l, a, rho).unwrap().to_bits()
        );
    }
}

#[test]
fn wire_resistance_errors_and_correlation() {
    for (l, a, p, name) in [
        (f64::NAN, 1.0, 1.0, "length_m"),
        (-1.0, 1.0, 1.0, "length_m"),
        (f64::INFINITY, 1.0, 1.0, "length_m"),
        (1.0, 0.0, 1.0, "area_m2"),
        (1.0, f64::NAN, 1.0, "area_m2"),
        (1.0, f64::INFINITY, 1.0, "area_m2"),
        (1.0, 1.0, -1.0, "resistivity_ohm_m"),
        (1.0, 1.0, f64::NAN, "resistivity_ohm_m"),
        (1.0, 1.0, f64::INFINITY, "resistivity_ohm_m"),
        (1e300, 1e-300, 1.0, "length_m"),
    ] {
        assert!(bad(wire_resistance(l, a, p).unwrap_err(), name), "{name}");
    }
    assert_eq!(wire_resistance(0.0, 1.0, 1.0).unwrap(), 0.0);
    let e = wire_resistance_propagate(&[1.0; 3], &[0.0, -1.0, 0.0], None).unwrap_err();
    assert_eq!(e, UncertainError::BadStdDev { input: "area_m2" });
    let mut r = [[1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]];
    r[0][1] = 0.5;
    let e = wire_resistance_propagate(&[1.0; 3], &[0.1; 3], Some(&r)).unwrap_err();
    assert!(matches!(e, UncertainError::BadCorrelation { .. }));
    // R = rho L / A with L and A fully correlated and equal relative error: the error cancels.
    r[0][1] = 1.0;
    r[1][0] = 1.0;
    let p = wire_resistance_propagate(&[2.0, 2.0, 1.0], &[0.1, 0.1, 0.0], Some(&r)).unwrap();
    assert!(p.output.std_dev < 1e-15);
    let u = wire_resistance_u(
        Measured::new(1.0, 0.6).unwrap(),
        Measured::exact(1.0),
        Measured::exact(1.0),
    )
    .unwrap();
    assert_eq!(u.warning.unwrap().input, "length_m");
}

#[test]
fn sixth_band_without_a_free_source_has_no_value() {
    for col in [
        Color::Black,
        Color::Green,
        Color::Blue,
        Color::Violet,
        Color::Grey,
    ] {
        let bands = [
            Color::Brown,
            Color::Black,
            Color::Black,
            Color::Black,
            Color::Brown,
            col,
        ];
        assert_eq!(
            resistor_from_colors(&bands),
            Err(Error::NoValue { input: "bands" }),
            "{col:?}"
        );
    }
    // A colour that is no temperature colour at all stays an ordinary error.
    let bands = [
        Color::Brown,
        Color::Black,
        Color::Black,
        Color::Black,
        Color::Brown,
        Color::White,
    ];
    assert!(bad(resistor_from_colors(&bands).unwrap_err(), "bands"));
}
