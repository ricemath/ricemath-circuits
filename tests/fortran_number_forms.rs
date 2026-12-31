//! C number forms must not break the existing Fortran binding generator.
use std::path::Path;
use std::process::Command;

#[path = "tool_present/mod.rs"]
mod tool_present;

#[test]
fn c_number_forms_keep_fortran_generation_current() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("fortran").is_dir() || !tool_present::tool_present("python3", "--version") {
        return;
    }
    let output = Command::new("python3")
        .args(["-I", "tools/gen_fortran.py", "--check"])
        .current_dir(root)
        .output()
        .expect("run the Fortran generator against the C header");
    assert!(
        output.status.success(),
        "Fortran generation must accept the extended C header: {}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}

#[test]
fn fortran_keeps_plain_ratio_names_and_defers_new_forms() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("fortran").is_dir() {
        return;
    }
    let header = std::fs::read_to_string(root.join("capi/include/ricemath_circuits.h"))
        .expect("read the C header");
    let module = std::fs::read_to_string(root.join("fortran/src/ricemath_circuits.f90"))
        .expect("read the Fortran module");
    for declaration in header.lines() {
        let Some(rest) = declaration.strip_prefix("int32_t rm_circuits_") else {
            continue;
        };
        let (name, _) = rest.split_once('(').expect("C function declaration");
        let deferred = ["_f32", "_ratio", "_i64"].iter().any(|suffix| {
            name.strip_suffix(suffix)
                .is_some_and(|base| header.contains(&format!("int32_t rm_circuits_{base}(")))
        });
        assert_eq!(
            module.contains(&format!("function rm_circuits_{name}(")),
            !deferred,
            "Fortran coverage differs for {name}"
        );
    }
    let page = std::fs::read_to_string(root.join("docs/language-coverage.md"))
        .expect("read language omissions");
    for suffix in ["f32", "ratio", "i64"] {
        assert!(page.contains(&format!("| fortran | *_{suffix} |")));
    }
}
