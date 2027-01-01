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
fn benchmark_page_explains_each_batch_and_simd_decision() {
    let page = include_str!("../docs/benchmarks.md");
    let mut count = 0;
    for declaration in include_str!("../src/batch.rs").lines() {
        let Some(rest) = declaration.strip_prefix("pub fn ") else {
            continue;
        };
        let name = rest.split('(').next().unwrap();
        let scalar = name.strip_suffix("_batch").unwrap();
        let prefix = format!("| `{scalar}` |");
        let row = page
            .lines()
            .find(|line| line.starts_with(&prefix))
            .unwrap_or_else(|| panic!("missing benchmark decision for {name}"));
        let columns: Vec<_> = row.trim_matches('|').split('|').map(str::trim).collect();
        assert_eq!(columns.len(), 4, "{name}: malformed decision row");
        assert!(!columns[1].is_empty(), "{name}: no reason for selection");
        assert!(
            matches!(columns[2], "Yes" | "No"),
            "{name}: no SIMD decision"
        );
        assert!(!columns[3].is_empty(), "{name}: no SIMD reason");
        count += 1;
    }
    assert!(
        (1..=12).contains(&count),
        "expected 1 to 12 selected batches"
    );
}

#[test]
fn batch_benchmark_page_is_in_crate_archive() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("tools/gate.sh").is_file() {
        return;
    }
    let output = std::process::Command::new(env!("CARGO"))
        .args([
            "package",
            "--list",
            "--allow-dirty",
            "--offline",
            "--locked",
            "-p",
            "ricemath-circuits",
        ])
        .current_dir(root)
        .output()
        .expect("list the crate archive files");
    assert!(
        output.status.success(),
        "crate file list failed: {}",
        String::from_utf8_lossy(&output.stderr)
    );
    assert!(
        String::from_utf8_lossy(&output.stdout)
            .lines()
            .any(|path| path == "docs/benchmarks.md"),
        "the packaged batch tests need docs/benchmarks.md"
    );
    assert!(
        !String::from_utf8_lossy(&output.stdout)
            .lines()
            .any(|path| path == "tests/page_links_words_pictures.rs"),
        "repository page tests need documentation omitted from the crate archive"
    );
}

#[test]
fn batch_index_keeps_c_generation_current() {
    // Given batch rows with no scalar number forms, generation must retain both C headers.
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("tools/gen_capi.py").is_file() {
        return;
    }
    let output = std::process::Command::new("python3")
        .args(["-I", "tools/gen_capi.py", "--check"])
        .current_dir(root)
        .output()
        .expect("run the C generator against scalar and batch index rows");
    assert!(
        output.status.success(),
        "C generation must accept batch index rows: {}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
