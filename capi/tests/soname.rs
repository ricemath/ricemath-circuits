//! Linux: the shared library has the SONAME lib<name>.so, and a program linked
//! with its full path needs only the short name at run time.
#![cfg(target_os = "linux")]

use std::path::PathBuf;
use std::process::Command;

/// Builds the cdylib with `cargo build --offline -p ricemath-circuits-capi`, so that an
/// old file in the target folder cannot be read, and returns its path.
fn built_library() -> PathBuf {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let status = Command::new(env!("CARGO"))
        .args(["build", "--offline", "-p", "ricemath-circuits-capi"])
        .current_dir(&manifest)
        .status()
        .expect("cargo build could not start");
    assert!(status.success(), "cargo build -p ricemath-circuits-capi failed");
    let target = match std::env::var_os("CARGO_TARGET_DIR") {
        Some(dir) => PathBuf::from(dir),
        None => manifest.join("..").join("target"),
    };
    let lib = target.join("debug").join("libricemath_circuits_capi.so");
    assert!(
        lib.exists(),
        "the build did not write {}",
        lib.display()
    );
    lib
}

fn readelf_dynamic(path: &PathBuf) -> String {
    // A missing readelf gives an empty listing, and the assertions then fail.
    match Command::new("readelf").arg("-d").arg(path).output() {
        Ok(out) if out.status.success() => String::from_utf8_lossy(&out.stdout).into_owned(),
        _ => String::new(),
    }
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
        .unwrap_or_default();
    assert_eq!(
        soname, "libricemath_circuits_capi.so",
        "the library must have a SONAME"
    );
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
        .is_ok_and(|status| status.success());
    assert!(status, "cc failed to link by full path");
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
