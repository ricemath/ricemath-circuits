//! Tests of the whole-task functions against `tools/oracle/whole_task.py`.
#![expect(clippy::type_complexity, reason = "tuple tables in the fixtures")]

use ricemath_circuits::*;

const DATA: &str = include_str!("data/whole_task.tsv");

fn rows(kind: &str) -> Vec<Vec<Vec<f64>>> {
    DATA.lines()
        .filter(|l| !l.starts_with('#'))
        .map(|l| l.split('\t').collect::<Vec<_>>())
        .filter(|f| f[0] == kind)
        .map(|f| {
            f[1..]
                .iter()
                .map(|s| s.split_whitespace().map(|x| x.parse().unwrap()).collect())
                .collect()
        })
        .collect()
}

fn close(a: f64, b: f64, tol: f64, what: &str) {
    assert!(
        (a - b).abs() <= tol * b.abs().max(1e-300),
        "{what}: {a} against {b}"
    );
}

fn series(code: f64) -> Series {
    match code.to_string().as_str() {
        "0" => Series::E3,
        "1" => Series::E6,
        "2" => Series::E12,
        _ => Series::E24,
    }
}

fn led_fields(c: LedResistorChoice) -> [f64; 7] {
    [
        c.exact_ohm,
        c.resistor_ohm,
        c.real_current_a,
        c.resistor_power_w,
        c.led_power_w,
        c.supply_power_w,
        c.efficiency,
    ]
}

fn wire_fields(w: WireVoltageDrop) -> [f64; 5] {
    [
        w.resistance_ohm,
        w.drop_v,
        w.drop_percent,
        w.load_voltage_v,
        w.loss_w,
    ]
}

fn circuit(code: f64) -> WireCircuit {
    if code == 0.0 {
        WireCircuit::TwoWire
    } else {
        WireCircuit::ThreePhase
    }
}

#[test]
fn led_matches_oracle_and_direct_calls() {
    let data = rows("led");
    assert!(data.len() > 10);
    for r in data {
        let (i, n, s) = (
            &r[0],
            u32::try_from(r[0][3].to_string().parse::<u64>().unwrap()).unwrap(),
            series(r[1][0]),
        );
        let c = led_resistor_from_e_series(i[0], i[1], i[2], n, s).unwrap();
        for (k, (a, b)) in led_fields(c).iter().zip(&r[2]).enumerate() {
            close(*a, *b, 1e-9, &format!("led field {k}"));
        }
        let total = f64::from(n) * i[1];
        assert_eq!(c.exact_ohm, led_resistor(i[0], total, i[2]).unwrap());
        assert_eq!(
            c.resistor_ohm,
            e_series_above(c.exact_ohm * (1.0 - 1e-12), s).unwrap()
        );
        assert!(c.real_current_a <= i[2] * (1.0 + 1e-12));
        assert_eq!(
            c.resistor_power_w,
            led_resistor_power_w(i[0], total, c.real_current_a).unwrap()
        );
    }
}

#[test]
fn led_worked_examples() {
    let c = led_resistor_from_e_series(12.0, 3.2, 0.02, 1, Series::E12).unwrap();
    close(c.exact_ohm, 440.0, 1e-9, "exact");
    close(c.resistor_ohm, 470.0, 1e-9, "resistor");
    close(c.real_current_a, 0.018_723_404_255_3, 1e-9, "current");
    close(c.resistor_power_w, 0.164_765_957_447, 1e-9, "power");
    close(c.led_power_w, 0.059_914_893_617_0, 1e-9, "led power");
    close(c.efficiency, 0.266_666_666_667, 1e-9, "efficiency");
    let c = led_resistor_from_e_series(12.0, 2.1, 0.015, 3, Series::E12).unwrap();
    close(c.exact_ohm, 380.0, 1e-9, "exact");
    close(c.resistor_ohm, 390.0, 1e-9, "resistor");
    close(c.led_power_w, 0.092_076_923_076_9, 1e-9, "led power");
}

#[test]
fn led_exact_series_value_is_kept() {
    // 4.7 V over 10 mA: exactly 470 ohm, a series value.
    let c = led_resistor_from_e_series(5.0, 0.3, 0.01, 1, Series::E12).unwrap();
    assert_eq!(c.resistor_ohm, 470.0);
}

#[test]
fn led_bad_inputs_name_the_argument() {
    let name = |r: Result<LedResistorChoice, Error>| match r {
        Err(Error::Invalid { input, .. }) => input,
        other => panic!("expected an error, got {other:?}"),
    };
    let f = |a, b, c, n| led_resistor_from_e_series(a, b, c, n, Series::E12);
    for bad in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
        assert_eq!(name(f(bad, 2.0, 0.02, 1)), "v_supply");
        assert_eq!(name(f(12.0, bad, 0.02, 1)), "v_forward");
        assert_eq!(name(f(12.0, 2.0, bad, 1)), "current_a");
    }
    assert_eq!(name(f(12.0, -1.0, 0.02, 1)), "v_forward");
    assert_eq!(name(f(12.0, 2.0, 0.0, 1)), "current_a");
    assert_eq!(name(f(12.0, 2.0, -1.0, 1)), "current_a");
    assert_eq!(name(f(12.0, 2.0, 0.02, 0)), "leds_in_series");
    assert_eq!(name(f(12.0, 2.0, 0.02, 1001)), "leds_in_series");
    assert_eq!(name(f(2.0, 2.0, 0.02, 1)), "v_forward");
    assert_eq!(name(f(12.0, 2.0, 0.02, 6)), "leds_in_series");
}

#[test]
fn wire_matches_oracle_and_direct_calls() {
    let data = rows("wire");
    assert!(data.len() > 10);
    for r in data {
        let (v, c) = (&r[0], circuit(r[1][0]));
        let w = wire_voltage_drop(v[0], v[1], v[2], v[3], v[4], c).unwrap();
        for (k, (a, b)) in wire_fields(w).iter().zip(&r[2]).enumerate() {
            close(*a, *b, 1e-9, &format!("wire field {k}"));
        }
        assert_eq!(
            w.resistance_ohm,
            wire_resistance(v[1], v[2] * 1e-6, v[3]).unwrap()
        );
    }
}

#[test]
fn wire_worked_examples() {
    let w = wire_voltage_drop(10.0, 25.0, 2.5, 1.7e-8, 230.0, WireCircuit::TwoWire).unwrap();
    close(w.resistance_ohm, 0.17, 1e-9, "r");
    close(w.drop_v, 3.4, 1e-9, "drop");
    close(w.drop_percent, 1.478_260_869_57, 1e-9, "percent");
    close(w.load_voltage_v, 226.6, 1e-9, "load");
    close(w.loss_w, 34.0, 1e-9, "loss");
    let w = wire_voltage_drop(32.0, 60.0, 6.0, 1.8e-8, 400.0, WireCircuit::ThreePhase).unwrap();
    close(w.resistance_ohm, 0.18, 1e-9, "r");
    close(w.drop_v, 9.976_612_651_59, 1e-9, "drop");
    close(w.drop_percent, 2.494_153_162_90, 1e-9, "percent");
    close(w.load_voltage_v, 390.023_387_348, 1e-9, "load");
    close(w.loss_w, 552.96, 1e-9, "loss");
}

#[test]
fn wire_u_gradient_matches_oracle() {
    for r in rows("wire") {
        let (v, c) = (&r[0], circuit(r[1][0]));
        for j in 0..5 {
            let m = |x: usize| {
                if x == j {
                    Measured::new(v[x], 1.0).unwrap()
                } else {
                    Measured::exact(v[x])
                }
            };
            let out = wire_voltage_drop_u(m(0), m(1), m(2), m(3), m(4), c).unwrap();
            for k in 0..5 {
                let want = r[3][k * 5 + j].abs();
                let got = out[k].std_dev;
                assert!(
                    (got - want).abs() <= 1e-9 * want.max(1e-12) + 1e-300,
                    "u output {k} input {j}: {got} against {want}"
                );
            }
        }
    }
}

#[test]
fn wire_bad_inputs_name_the_argument() {
    let name = |r: Result<WireVoltageDrop, Error>| match r {
        Err(Error::Invalid { input, .. }) => input,
        other => panic!("expected an error, got {other:?}"),
    };
    let f = |a, b, c, d, e| wire_voltage_drop(a, b, c, d, e, WireCircuit::TwoWire);
    for bad in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY] {
        assert_eq!(name(f(bad, 1.0, 1.0, 1e-8, 10.0)), "current_a");
        assert_eq!(name(f(1.0, bad, 1.0, 1e-8, 10.0)), "length_m");
        assert_eq!(name(f(1.0, 1.0, bad, 1e-8, 10.0)), "area_mm2");
        assert_eq!(name(f(1.0, 1.0, 1.0, bad, 10.0)), "resistivity_ohm_m");
        assert_eq!(name(f(1.0, 1.0, 1.0, 1e-8, bad)), "v_supply");
    }
    assert_eq!(name(f(-1.0, 1.0, 1.0, 1e-8, 10.0)), "current_a");
    assert_eq!(name(f(1.0, -1.0, 1.0, 1e-8, 10.0)), "length_m");
    assert_eq!(name(f(1.0, 1.0, 0.0, 1e-8, 10.0)), "area_mm2");
    assert_eq!(name(f(1.0, 1.0, 1.0, 0.0, 10.0)), "resistivity_ohm_m");
    assert_eq!(name(f(1.0, 1.0, 1.0, 1e-8, 0.0)), "v_supply");
    // The drop is 2 * 1000 * 1 * 1e-2 / 1e-6... far above the supply.
    assert_eq!(name(f(1000.0, 1000.0, 1.0, 1e-2, 10.0)), "length_m");
    assert!(f(0.0, 0.0, 1.0, 1e-8, 10.0).is_ok());
}
