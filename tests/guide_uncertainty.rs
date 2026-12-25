//! The examples of `docs/guide/numbers-with-an-uncertainty.md` give the output that the page shows.
use ricemath_circuits::*;

const PAGE: &str = include_str!("../docs/guide/numbers-with-an-uncertainty.md");
const INDEX: &str = include_str!("../docs/guide/index.md");
const README: &str = include_str!("../README.md");
const FUNCTIONS: &str = include_str!("../docs/pages/functions.md");

fn page_has(code: &str, output: &str) {
    assert!(PAGE.contains(code), "code not on the page: {code}");
    assert!(
        PAGE.contains(&format!("`{output}`")),
        "output not on the page: {output}"
    );
}

#[test]
fn plain_call_comes_first_and_is_linked() {
    let first = PAGE.lines().nth(2).unwrap();
    assert!(first.contains("plain"), "first text is not the plain call");
    assert!(PAGE.find("parallel(&[1000.0, 2200.0])") < PAGE.find("parallel_u"));
    assert!(PAGE.contains("## Without uncertainty nothing changes"));
    for text in [INDEX, README, FUNCTIONS] {
        assert!(text.contains("numbers-with-an-uncertainty.md"));
    }
}

#[test]
fn parallel_pair_in_three_languages() {
    let r1 = tolerance(1000.0, 5.0).unwrap();
    let r2 = tolerance(2200.0, 5.0).unwrap();
    let plain = format!("{:.3}", parallel(&[1000.0, 2200.0]).unwrap());
    let u = parallel_u(&[r1, r2]).unwrap();
    let both = format!("{:.3} +/- {:.3}", u.value, u.std_dev);
    assert_eq!(
        (plain.as_str(), both.as_str()),
        ("687.500", "687.500 +/- 14.988")
    );
    page_has("let uncertain = parallel_u(&[r1, r2]).unwrap();", &plain);
    page_has("let uncertain = parallel_u(&[r1, r2]).unwrap();", &both);
    page_has(
        "value, std_dev, warning = parallel_u([tuple(r1), tuple(r2)])",
        &both,
    );
    page_has("const u = parallelU([r1, r2]);", &both);
    assert_eq!(format!("{:.4}", r1.std_dev()), "28.8675");
    assert!(PAGE.contains("28.8675"));
}

#[test]
fn warning_and_unavailable() {
    let warn =
        ohms_law_voltage_u(Measured::exact(0.02), Measured::new(10.0, 6.0).unwrap()).unwrap();
    let flag = warn.warning.unwrap();
    let out = format!(
        "{:.2} +/- {:.2} (warning: {flag})",
        warn.value, warn.std_dev
    );
    page_has("ohms_law_voltage_u(Measured::exact(0.02)", &out);
    let mut bands = [Color::Black; 4];
    let part = Measured::new(4700.0, 200.0).unwrap();
    let refused = resistor_color_code_u(part, 5.0, 4, &mut bands).unwrap_err();
    page_has(
        "resistor_color_code_u(part, 5.0, 4, &mut bands)",
        &refused.to_string(),
    );
}

#[test]
fn linked_inputs() {
    let apart = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], None).unwrap();
    let linked = [[1.0, 1.0], [1.0, 1.0]];
    let both = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], Some(&linked)).unwrap();
    let a = format!("{:.4}", apart.output.std_dev);
    let b = format!("{:.4}", both.output.std_dev);
    page_has(
        "ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], None)",
        &a,
    );
    page_has("Some(&linked)", &b);
    assert_eq!((a.as_str(), b.as_str()), ("0.1414", "0.2000"));
}

#[test]
fn exact_numbers() {
    assert_eq!(Measured::exact(4.7).std_dev(), 0.0);
    assert_eq!(parallel_exact(&[2, 3]).unwrap(), (6, 5));
    assert!(PAGE.contains("`(6, 5)`"));
}
