//! Linux: the shared library has the SONAME lib<name>.so, and a program linked
//! with its full path needs only the short name at run time.
#![cfg(target_os = "linux")]

use std::io::Write;
use std::path::PathBuf;
use std::process::Command;

const LIB_NAME: &str = "libricemath_circuits_capi.so";

/// The target folder: `CARGO_TARGET_DIR`, or the target folder of the workspace.
fn target_dir() -> PathBuf {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    match std::env::var_os("CARGO_TARGET_DIR") {
        Some(dir) => PathBuf::from(dir),
        None => manifest.join("..").join("target"),
    }
}

/// True on a system where no shared library is expected: the musl target, or a build
/// for a target that is not the one of the build machine (emulated jobs).
fn may_skip() -> bool {
    cfg!(target_env = "musl") || std::env::var_os("CARGO_BUILD_TARGET").is_some()
}

/// Places where the library can be, in order: the target folder, the folder of the
/// target triple, then release/ with and without the triple.
fn candidates() -> Vec<PathBuf> {
    let target = target_dir();
    let mut out = vec![target.join("debug").join(LIB_NAME)];
    if let Some(triple) = std::env::var_os("CARGO_BUILD_TARGET") {
        out.push(target.join(&triple).join("debug").join(LIB_NAME));
        out.push(target.join(&triple).join("release").join(LIB_NAME));
    }
    out.push(target.join("release").join(LIB_NAME));
    out
}

/// Builds the cdylib with `cargo build --offline -p ricemath-circuits-capi`, so that an
/// old file in the target folder cannot be read, and returns its path. On a system where
/// no shared library is expected, a missing library prints one line and returns None.
fn built_library() -> Option<PathBuf> {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let built = Command::new(env!("CARGO"))
        .args(["build", "--offline", "-p", "ricemath-circuits-capi"])
        .current_dir(&manifest)
        .status()
        .is_ok_and(|status| status.success());
    assert!(
        built || may_skip(),
        "cargo build -p ricemath-circuits-capi failed"
    );
    if let Some(lib) = candidates().into_iter().find(|p| p.exists()) {
        return Some(lib);
    }
    assert!(
        may_skip(),
        "the build did not write {LIB_NAME} in the target folder"
    );
    let _ = writeln!(
        std::io::stdout(),
        "soname: no shared library on this system; test skipped"
    );
    None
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
    let Some(lib) = built_library() else { return };
    let dynamic = readelf_dynamic(&lib);
    let soname = dynamic
        .lines()
        .find(|l| l.contains("(SONAME)"))
        .and_then(|l| l.split("Library soname: [").nth(1))
        .and_then(|rest| rest.split(']').next())
        .unwrap_or_default();
    assert_eq!(soname, LIB_NAME, "the library must have a SONAME");
}

#[test]
fn program_linked_by_full_path_needs_short_name() {
    let Some(lib) = built_library() else { return };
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
        needed.iter().any(|n| n == LIB_NAME),
        "NEEDED list {needed:?} lacks the short name"
    );
    assert!(
        needed.iter().all(|n| !n.contains('/')),
        "NEEDED list {needed:?} has a path"
    );
}
