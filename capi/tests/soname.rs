//! Linux: the shared library has the SONAME lib<name>.so, and a program linked
//! with its full path needs only the short name at run time.
#![cfg(target_os = "linux")]

use std::env;
use std::path::PathBuf;
use std::process::Command;

/// Builds the cdylib (cargo test does not build it) and returns its path.
fn built_library() -> PathBuf {
    let cargo = env::var("CARGO").unwrap_or_else(|_| "cargo".to_owned());
    let mut build = Command::new(cargo);
    build.args(["build", "--offline", "--locked", "-j", "2", "-p", "ricemath-circuits-capi"]);
    if !cfg!(debug_assertions) {
        build.arg("--release");
    }
    let status = build.status().expect("cargo build must run");
    assert!(status.success(), "cargo build of the C library failed");
    let lib = built_library();
    lib
}

fn readelf_dynamic(path: &PathBuf) -> String {
    let out = Command::new("readelf")
        .arg("-d")
        .arg(path)
        .output()
        .expect("readelf must run");
    assert!(out.status.success(), "readelf -d failed on {}", path.display());
    String::from_utf8_lossy(&out.stdout).into_owned()
}

fn needed_names(dynamic: &str) -> Vec<String> {
    dynamic
        .lines()
        .filter(|l| l.contains("(NEEDED)"))
        .filter_map(|l| l.split("Shared library: [").nth(1))
        .filter_map(|rest| rest.split(']').next())
        .map(str::to_owned)
        .collect()
}

#[test]
fn shared_library_has_short_soname() {
    let lib = built_library();
    let dynamic = readelf_dynamic(&lib);
    let soname = dynamic
        .lines()
        .find(|l| l.contains("(SONAME)"))
        .and_then(|l| l.split("Library soname: [").nth(1))
        .and_then(|rest| rest.split(']').next())
        .expect("the library must have a SONAME");
    assert_eq!(soname, "libricemath_circuits_capi.so");
}

#[test]
fn program_linked_by_full_path_needs_short_name() {
    let lib = built_library();
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let tmp = PathBuf::from(env!("CARGO_TARGET_TMPDIR"));
    let program = tmp.join("soname_smoke");
    let status = Command::new("cc")
        .args(["-std=c99", "-Wall", "-Wextra", "-Werror", "-pedantic"])
        .arg("-I")
        .arg(manifest.join("include"))
        .arg(manifest.join("tests/smoke.c"))
        .arg(&lib)
        .args(["-lm", "-ldl", "-lpthread", "-o"])
        .arg(&program)
        .status()
        .expect("cc must run");
    assert!(status.success(), "cc failed to link by full path");
    let needed = needed_names(&readelf_dynamic(&program));
    assert!(
        needed.iter().any(|n| n == "libricemath_circuits_capi.so"),
        "NEEDED list {needed:?} lacks the short name"
    );
    assert!(
        needed.iter().all(|n| !n.contains('/')),
        "NEEDED list {needed:?} has a path"
    );
}
