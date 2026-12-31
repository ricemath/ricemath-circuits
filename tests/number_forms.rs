//! Number-form completeness and public integer and ratio entry points.

use ricemath_circuits::{ExactNumber, Fraction, led_resistor_ratio, ohms_law_voltage_ratio};
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

#[test]
fn public_exact_forms_accept_32_and_64_bit_integers() {
    // Inputs are the LED documentation example, expressed as integers and a ratio.
    let expected = led_resistor_ratio(5_i32, 2_i32, (2_i64, 100_i64)).unwrap();
    assert_eq!(
        led_resistor_ratio(5_i64, 2_i64, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_u32, 2_u32, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_u64, 2_u64, (2_i64, 100_i64)),
        Ok(expected)
    );
    assert_eq!(
        led_resistor_ratio(5_i64, 2_i32, Fraction::new(2, 100).unwrap()),
        Ok(expected)
    );
}

#[test]
fn exact_forms_reject_invalid_ratios_and_plain_domain_errors() {
    assert!(led_resistor_ratio(5, 2, (2, 0)).is_err());
    assert!(led_resistor_ratio(2, 5, (2, 100)).is_err());
    // Multiplication must report fraction overflow rather than wrap.
    let large = Fraction::new(i128::MAX, 1).unwrap();
    assert!(ohms_law_voltage_ratio(large, large).is_err());
}

#[test]
fn an_integer_that_f64_cannot_hold_is_refused() {
    let limit = 9_007_199_254_740_992_i64; // 2^53
    assert_eq!(limit.to_f64(), Some(9_007_199_254_740_992.0));
    assert_eq!(9_007_199_254_740_993_i64.to_f64(), None);
    assert_eq!(u64::MAX.to_f64(), None);
    assert_eq!(i32::MIN.to_f64(), Some(-2_147_483_648.0));
    assert_eq!(7_u32.to_f64(), Some(7.0));
    assert_eq!(
        (1, 3).to_f64(),
        Fraction::new(1, 3).and_then(Fraction::to_float)
    );
    assert_eq!((1, 0).to_f64(), None);
}

fn tool(root: &Path, args: &[&str]) -> (bool, String) {
    let path = root.join("tools/gen_number_forms.py");
    let run = Command::new("python3")
        .arg("-I")
        .arg(path)
        .args(args)
        .output()
        .unwrap();
    let text = [run.stdout, run.stderr].concat();
    (run.status.success(), String::from_utf8(text).unwrap())
}

#[test]
fn the_check_finds_a_new_function_and_an_open_cell() {
    let here = Path::new(env!("CARGO_MANIFEST_DIR"));
    let python_present = Command::new("python3")
        .arg("--version")
        .output()
        .is_ok_and(|output| output.status.success());
    if !python_present || !here.join("tools").is_dir() {
        eprintln!("SKIP: repository tools are not in this crate archive");
        return;
    }
    let root = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("number-forms");
    let _ = fs::remove_dir_all(&root);
    for folder in ["src", "tools"] {
        fs::create_dir_all(root.join(folder)).unwrap();
    }
    let script = "tools/gen_number_forms.py";
    fs::copy(here.join(script), root.join(script)).unwrap();
    let source = root.join("src/a.rs");
    let one =
        "/// `half(1.0)`\npub fn half(x: f64) -> Result<f64, Error> {}\n\npub fn half_u() {}\n";
    fs::write(&source, one).unwrap();
    assert!(tool(&root, &["--write", "a"]).0);
    assert_eq!(
        tool(&root, &["--check"]),
        (
            true,
            "number forms: ok, 1 modules; without a list: none\n".into()
        )
    );

    let text = fs::read_to_string(&source).unwrap();
    fs::write(
        &source,
        format!("{text}\npub fn twice(x: f64) -> f64 {{}}\n"),
    )
    .unwrap();
    let (ok, message) = tool(&root, &["--check"]);
    assert!(!ok && message.contains("a.tsv: is old"), "{message}");
    assert!(tool(&root, &["--write", "a"]).0);
    let (ok, message) = tool(&root, &["--check"]);
    assert!(
        !ok && message.contains("twice: replace the `?`"),
        "{message}"
    );
    fs::remove_dir_all(&root).unwrap();
}

#[test]
fn crate_root_functions_join_the_index_and_exact_forms_consume_must_use_results() {
    let here = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !here.join("tools").is_dir() {
        return; // Repository generators are not included in the crate archive.
    }
    let root = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("root-number-forms");
    for folder in ["src", "tools"] {
        fs::create_dir_all(root.join(folder)).unwrap();
    }
    fs::copy(
        here.join("tools/gen_number_forms.py"),
        root.join("tools/gen_number_forms.py"),
    )
    .unwrap();
    // The function and example are the crate's identity definition.
    fs::write(
        root.join("src/lib.rs"),
        "/// `identity(2.0)`\n#[must_use]\npub const fn identity(value: f64) -> f64 { value }\n",
    )
    .unwrap();
    assert!(tool(&root, &["--write", "lib"]).0);
    let list = root.join("docs/number-forms/lib.tsv");
    let mut rows = fs::read_to_string(&list)
        .unwrap()
        .lines()
        .map(|line| line.split('\t').map(str::to_owned).collect::<Vec<_>>())
        .collect::<Vec<_>>();
    rows[1][6] = "value".into();
    rows[1][8] = "uncertain: test input has no uncertainty form".into();
    fs::write(
        &list,
        rows.iter()
            .map(|row| row.join("\t") + "\n")
            .collect::<String>(),
    )
    .unwrap();
    assert!(tool(&root, &["--write", "lib"]).0);
    assert!(tool(&root, &["--join"]).0);
    let joined = fs::read_to_string(root.join("docs/number-forms.tsv")).unwrap();
    assert!(joined.lines().any(|row| row.starts_with("lib\tidentity\t")));
    let generated = fs::read_to_string(root.join("src/generated/lib.rs")).unwrap();
    assert!(generated.contains("let _ = super::identity(number::nearest(value));"));
    assert!(tool(&root, &["--check", "--complete"]).0);
    fs::remove_dir_all(root).unwrap();
}
