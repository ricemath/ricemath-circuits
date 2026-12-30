//! Checks the final names of the Go module and the Ada package: go/go.mod, go/doc.go, ada/alire.toml.
//! When a folder is not in the crate package, the test prints a message and passes.

use std::fs;
use std::path::Path;

fn root() -> &'static Path {
    Path::new(env!("CARGO_MANIFEST_DIR"))
}

/// Reads a file of a folder that the gate may have; a missing folder skips, a missing file fails.
fn read_or_skip(folder: &str, file: &str) -> Option<String> {
    let dir = root().join(folder);
    if !dir.is_dir() {
        eprintln!("SKIP: folder {folder} is not in the crate package");
        return None;
    }
    let path = dir.join(file);
    Some(fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display())))
}

#[test]
fn go_module_is_ricemath_circuits() {
    let Some(gomod) = read_or_skip("go", "go.mod") else {
        return;
    };
    assert_eq!(gomod.lines().next(), Some("module ricemath.com/circuits"));
    assert!(gomod.lines().any(|l| l == "go 1.24"));
    assert!(!gomod.contains("github.com/ricemath"));
}

#[test]
fn go_package_comment_is_in_doc_go() {
    let Some(doc) = read_or_skip("go", "doc.go") else {
        return;
    };
    assert!(doc.contains("// Package circuits calculates"));
    assert!(doc.lines().any(|l| l == "package circuits"));
    assert!(doc.contains("circuits.OhmsLawVoltage(0.02, 470)"));
}

#[test]
fn ada_manifest_has_final_authors_and_maintainer() {
    let Some(alire) = read_or_skip("ada", "alire.toml") else {
        return;
    };
    let lines: Vec<&str> = alire.lines().map(str::trim).collect();
    assert!(
        lines.contains(&r#"authors = ["Kevin J. Rice"]"#),
        "authors differ"
    );
    assert!(
        lines.contains(&r#"maintainers = ["Kevin J. Rice <info@ricemath.com>"]"#),
        "maintainers differ"
    );
}
