//! Tests of `tools/lint/check_lints.py` (lint standard v1): the repository passes, and an `#[allow]` in `src/` fails.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn run(script: &Path) -> Output {
    Command::new("python3")
        .arg("-I")
        .arg(script)
        .output()
        .expect("python3 runs")
}

#[test]
fn the_repository_passes_the_lint_check() {
    let out = run(&root().join("tools/lint/check_lints.py"));
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn an_allow_attribute_in_src_fails_and_names_the_file() {
    let tmp = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("lint_standard");
    let _ = fs::remove_dir_all(&tmp);
    fs::create_dir_all(tmp.join("tools/lint")).unwrap();
    fs::create_dir_all(tmp.join("tools/lint/baseline.d")).unwrap();
    fs::create_dir_all(tmp.join("src")).unwrap();
    for name in ["tools/lint/check_lints.py", "Cargo.toml"] {
        fs::copy(root().join(name), tmp.join(name)).unwrap();
    }
    fs::write(
        tmp.join("tools/lint/baseline.d/_frame.txt"),
        "# Lint exceptions: path and count. A new exception adds its line.\n",
    )
    .unwrap();
    fs::write(tmp.join("src/lib.rs"), "#![forbid(unsafe_code)]\n").unwrap();
    fs::write(
        tmp.join("src/extra.rs"),
        format!("#[{}(dead_code)]\nfn f() {{}}\n", "allow"),
    )
    .unwrap();
    let out = run(&tmp.join("tools/lint/check_lints.py"));
    let text = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success());
    assert!(text.contains("src/extra.rs"), "{text}");
}

#[test]
fn avoidable_lint_exceptions_are_removed() {
    // Given the corrected sources, when read, then no file-wide exception remains.
    for name in [
        "capi/tests/fixtures.rs",
        "excel-xll/tests/fixtures.rs",
        "examples/validation_report.rs",
        "src/color.rs",
        "capi/src/lib.rs",
        "excel-xll/src/table.rs",
        "examples/guide_uncertainty.rs",
        "examples/guide_warnings.rs",
        "examples/pages_demo.rs",
    ] {
        let text = fs::read_to_string(root().join(name)).unwrap();
        assert!(
            !text.contains("#![expect("),
            "{name} retains a file-wide exception"
        );
    }
}
