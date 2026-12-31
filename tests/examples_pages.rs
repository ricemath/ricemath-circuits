//! The examples of `docs/pages/examples.md` give the output that the page shows.
use ricemath_circuits::*;

const PAGE: &str = include_str!("../docs/pages/examples.md");

fn page_has(code: &str, output: &str) {
    assert!(PAGE.contains(code), "code not on the page: {code}");
    assert!(
        PAGE.contains(&format!("prints `{output}`")),
        "output not on the page: {output}"
    );
}

#[test]
fn led_resistor_example() {
    let ohm = led_resistor(5.0, 2.0, 0.02).unwrap();
    let standard = nearest_e_series(ohm, Series::E12).unwrap();
    let out = format!("{ohm} {standard}");
    page_has(
        "let standard = nearest_e_series(ohm, Series::E12).unwrap();",
        &out,
    );
    assert_eq!(out, "150 150");
}

#[test]
fn timer_example() {
    let t = timer_555_astable(1000.0, 10000.0, 1e-7).unwrap();
    let out = format!("{:.3} {:.4}", t.frequency_hz, t.duty);
    page_has("timer_555_astable(1000.0, 10000.0, 1e-7)", &out);
    assert_eq!(out, "686.998 0.5238");
}

#[test]
fn divider_and_tolerance_example() {
    let v = voltage_divider(5.0, 10000.0, 10000.0).unwrap();
    let part = tolerance(1000.0, 5.0).unwrap();
    let out = format!("{v} {:.4}", part.std_dev());
    page_has("tolerance(1000.0, 5.0).unwrap()", &out);
    assert_eq!(out, "2.5 28.8675");
}

#[test]
fn task_guides_have_complete_examples() {
    // Given the guide index, when checked, then at least four linked guides have runnable examples.
    let status = std::process::Command::new("python3")
        .args(["-I", "tools/document_examples.py", "--structure"])
        .current_dir(env!("CARGO_MANIFEST_DIR"))
        .status()
        .unwrap();
    assert!(status.success());
}

#[test]
fn task_guides_reject_wrong_results() {
    // Given a wrong result, when the example checker runs, then the check fails.
    let status = std::process::Command::new("python3")
        .args(["-I", "tools/document_examples.py", "--self-test"])
        .current_dir(env!("CARGO_MANIFEST_DIR"))
        .status()
        .unwrap();
    assert!(status.success());
}
