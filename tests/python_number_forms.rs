//! The Python binding must cover the indexed number forms without changing its plain calls.
use std::{path::Path, process::Command};

#[test]
fn python_number_forms() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("python").is_dir() {
        return;
    }
    let result = Command::new("python3")
        .args([
            "-I",
            "-m",
            "unittest",
            "discover",
            "-s",
            "python/tests",
            "-p",
            "test_number_forms.py",
        ])
        .current_dir(root)
        .env(
            "RICEMATH_CIRCUITS_LIB",
            root.join("target/debug/libricemath_circuits_capi.so"),
        )
        .output()
        .expect("Python is required to test its number forms");
    assert!(
        result.status.success(),
        "{}{}",
        String::from_utf8_lossy(&result.stdout),
        String::from_utf8_lossy(&result.stderr)
    );
}

#[test]
fn existing_python_calls_keep_their_results() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("python").is_dir() {
        return;
    }
    for pattern in ["test_circuits.py", "test_wheel.py"] {
        let result = Command::new("python3")
            .args([
                "-I",
                "-m",
                "unittest",
                "discover",
                "-s",
                "python/tests",
                "-p",
                pattern,
            ])
            .current_dir(root)
            .env("PYTHONPATH", root.join("python"))
            .env(
                "RICEMATH_CIRCUITS_LIB",
                root.join("target/debug/libricemath_circuits_capi.so"),
            )
            .output()
            .expect("Python is required to check existing calls");
        assert!(
            result.status.success(),
            "{pattern}: {}{}",
            String::from_utf8_lossy(&result.stdout),
            String::from_utf8_lossy(&result.stderr)
        );
    }
}
