//! Batch results are defined by the scalar calls, using existing generated input rows.
use ricemath_circuits::{
    self as rc,
    batch::{self, BatchError},
};

fn rows(name: &str) -> Vec<Vec<f64>> {
    [
        include_str!("data/networks.tsv"),
        include_str!("data/reactance.tsv"),
        include_str!("data/led_timer.tsv"),
    ]
    .iter()
    .flat_map(|text| text.lines())
    .filter_map(|line| {
        let columns: Vec<_> = line.split('\t').collect();
        if columns.first() == Some(&"fn") && columns.get(1) == Some(&name) {
            Some(
                columns[2]
                    .split_whitespace()
                    .map(|v| v.parse().unwrap())
                    .collect(),
            )
        } else {
            None
        }
    })
    .collect()
}

macro_rules! check {
    ($test:ident, $scalar:ident, $batch:ident, [$($arg:ident),+], $n:expr) => {
        #[test]
        fn $test() {
            let fixtures = rows(stringify!($scalar));
            assert!(!fixtures.is_empty());
            for len in [0, 1, 63, 64, 65, 200] {
                let base: [Vec<f64>; $n] = core::array::from_fn(|column| {
                    (0..len).map(|i| fixtures[i % fixtures.len()][column]).collect()
                });
                let mut out = vec![f64::MAX; len];
                let [$($arg),+] = &base;
                assert_eq!(batch::$batch($($arg),+, &mut out), Ok(()));
                for (i, value) in out.iter().enumerate() {
                    let [$($arg),+] = base.each_ref().map(|column| column[i]);
                    assert_eq!(value.to_bits(), rc::$scalar($($arg),+).unwrap().to_bits());
                }
                if len == 0 { continue; }
                for column in 0..$n {
                    for bad in [f64::NAN, f64::INFINITY, f64::NEG_INFINITY, -f64::MAX] {
                        let mut inputs = base.clone();
                        inputs[column][len / 2] = bad;
                        let expected: Vec<_> = (0..len).map(|i| {
                            let [$($arg),+] = inputs.each_ref().map(|column| column[i]);
                            rc::$scalar($($arg),+)
                        }).collect();
                        let first = expected.iter().enumerate().find_map(|(index, result)| {
                            result.as_ref().err().map(|error| BatchError::Element { index, error: *error })
                        });
                        let [$($arg),+] = &inputs;
                        assert_eq!(batch::$batch($($arg),+, &mut out), first.map_or(Ok(()), Err));
                        for (actual, expected) in out.iter().zip(expected) {
                            match expected {
                                Ok(value) => assert_eq!(actual.to_bits(), value.to_bits()),
                                Err(_) => assert_eq!(actual.to_bits(), f64::NAN.to_bits()),
                            }
                        }
                    }
                    for wrong in [len - 1, len + 1] {
                        let mut inputs = base.clone();
                        inputs[column].resize(wrong, f64::MAX);
                        out.fill(f64::MAX);
                        let [$($arg),+] = &inputs;
                        assert!(matches!(batch::$batch($($arg),+, &mut out), Err(BatchError::Length { .. })));
                        assert!(out.iter().all(|v| v.to_bits() == f64::MAX.to_bits()));
                    }
                }
                for wrong in [len - 1, len + 1] {
                    let mut output = vec![f64::MAX; wrong];
                    let [$($arg),+] = &base;
                    assert!(matches!(batch::$batch($($arg),+, &mut output), Err(BatchError::Length { .. })));
                    assert!(output.iter().all(|v| v.to_bits() == f64::MAX.to_bits()));
                }
                let mut inputs = base.clone();
                inputs[$n - 1].fill(-f64::MAX);
                let [$($arg),+] = &inputs;
                assert!(matches!(batch::$batch($($arg),+, &mut out), Err(BatchError::Element { index: 0, .. })));
                assert!(out.iter().all(|v| v.is_nan()));
            }
        }
    };
}
check!(voltage, ohms_law_voltage, ohms_law_voltage_batch, [a, b], 2);
check!(
    divider,
    voltage_divider,
    voltage_divider_batch,
    [a, b, c],
    3
);
check!(cutoff, rc_cutoff_hz, rc_cutoff_hz_batch, [a, b], 2);
check!(resonance, lc_resonance_hz, lc_resonance_hz_batch, [a, b], 2);
check!(led, led_resistor, led_resistor_batch, [a, b, c], 3);
check!(
    decibels,
    db_from_power_ratio,
    db_from_power_ratio_batch,
    [a],
    1
);

#[test]
fn benchmark_choices_have_reasons() {
    let page = include_str!("../docs/benchmarks.md");
    for (name, decision) in [
        ("ohms_law_voltage", "Yes"),
        ("voltage_divider", "Yes"),
        ("rc_cutoff_hz", "Yes"),
        ("lc_resonance_hz", "Yes"),
        ("led_resistor", "Yes"),
        ("db_from_power_ratio", "No"),
    ] {
        let row = page
            .lines()
            .find(|line| line.starts_with(&format!("| `{name}` |")));
        assert!(
            row.is_some_and(|line| {
                let fields: Vec<_> = line.split('|').map(str::trim).collect();
                fields.get(2).is_some_and(|reason| !reason.is_empty())
                    && fields.get(3) == Some(&decision)
                    && fields.get(4).is_some_and(|reason| !reason.is_empty())
            }),
            "missing choice, decision or reason: {name}"
        );
    }
}
