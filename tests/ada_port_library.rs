//! The Ada port under ada/: manifest, function coverage, exception, epsilon, build and edge values.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::OnceLock;
#[path = "tool_present/mod.rs"]
mod tool_present;
use tool_present::tool_present;

/// Rust functions that take a series, a text, a colour list or an uncertainty type.
/// The Ada port has no function for these yet.
/// `divider_from_e_series`, `led_resistor_from_e_series` and `wire_voltage_drop`: It gives a record of several results; the single
/// functions that it joins are in this language.
const NOT_YET_IN_ADA: [&str; 19] = [
    "capacitor_from_mark",
    "divider_best_pair",
    "divider_from_e_series",
    "e_series_above",
    "e_series_below",
    "e_series_values",
    "is_e_series",
    "led_resistor_from_e_series",
    "nearest_e_series",
    "parallel_exact",
    "rc_pair_for_cutoff",
    "resistor_best_pair",
    "resistor_color_code",
    "resistor_from_colors",
    "resistor_from_mark",
    "series_tolerance_percent",
    "timer_555_parts",
    "tolerance",
    "wire_voltage_drop",
];

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

fn files_under(dir: &Path, out: &mut Vec<PathBuf>) {
    for entry in fs::read_dir(dir).unwrap() {
        let path = entry.unwrap().path();
        if path.is_dir() {
            if !matches!(
                path.file_name().and_then(|n| n.to_str()),
                Some("obj" | "obj_replay" | "lib")
            ) {
                files_under(&path, out);
            }
        } else {
            out.push(path);
        }
    }
}

fn ada_files() -> Vec<PathBuf> {
    let mut all = Vec::new();
    files_under(&root().join("ada"), &mut all);
    all
}

fn camel(name: &str) -> String {
    name.split('_')
        .map(|w| {
            let mut c = w.chars();
            c.next().map_or(String::new(), |f| {
                f.to_uppercase().collect::<String>() + c.as_str()
            })
        })
        .collect::<Vec<_>>()
        .join("_")
}

fn run(program: &str, dir: &Path, args: &[&str]) -> std::process::Output {
    Command::new(program)
        .current_dir(dir)
        .args(args)
        .output()
        .unwrap_or_else(|e| panic!("{program} is not installed or cannot run: {e}"))
}

/// Builds the library with all warnings as errors, then the check program, and runs it once.
fn build_and_check() -> &'static (bool, String, bool, String) {
    static RESULT: OnceLock<(bool, String, bool, String)> = OnceLock::new();
    RESULT.get_or_init(|| {
        let ada = root().join("ada");
        let lib = run(
            "gprbuild",
            &ada,
            &["-f", "-q", "-P", "ricemath_circuits.gpr"],
        );
        let lib_text = String::from_utf8_lossy(&lib.stdout).to_string()
            + &String::from_utf8_lossy(&lib.stderr);
        let tests = ada.join("tests");
        let built = run(
            "gprbuild",
            &tests,
            &["-f", "-q", "-P", "circuits_checks.gpr"],
        );
        assert!(built.status.success(), "check program build failed");
        let exe = run("./obj/circuits_checks", &tests, &[]);
        let text = String::from_utf8_lossy(&exe.stdout).to_string();
        (
            lib.status.success() && lib_text.trim().is_empty(),
            lib_text,
            exe.status.success(),
            text,
        )
    })
}

#[test]
fn manifest_names_the_crate_and_no_c_source_exists() {
    let manifest = fs::read_to_string(root().join("ada/alire.toml")).unwrap();
    assert!(
        manifest
            .lines()
            .any(|l| l.trim() == "name = \"ricemath_circuits\"")
    );
    for path in ada_files() {
        let ext = path.extension().and_then(|e| e.to_str()).unwrap_or("");
        assert!(
            !matches!(ext, "c" | "h" | "cc" | "cpp"),
            "C source under ada/: {}",
            path.display()
        );
    }
}

#[test]
fn each_rust_function_has_an_ada_function_on_long_float() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let code = spec
        .lines()
        .filter(|l| !l.trim_start().starts_with("--"))
        .collect::<Vec<_>>()
        .join(" ");
    let flat = code
        .split("function ")
        .skip(1)
        .map(|d| {
            format!(
                "function {}",
                d.split_whitespace().collect::<Vec<_>>().join(" ")
            )
        })
        .collect::<Vec<_>>();
    let mut checked = 0;
    for entry in fs::read_dir(root().join("spec/functions")).unwrap() {
        let name = entry
            .unwrap()
            .path()
            .file_stem()
            .unwrap()
            .to_string_lossy()
            .to_string();
        if NOT_YET_IN_ADA.contains(&name.as_str()) {
            continue;
        }
        let head = format!("function {} ", camel(&name));
        let decl = flat
            .iter()
            .find(|d| d.contains(&head))
            .unwrap_or_else(|| panic!("no Ada function for {name}"));
        assert!(
            decl.contains("Long_Float"),
            "{name} has no Long_Float: {decl}"
        );
        checked += 1;
    }
    assert!(checked >= 58, "only {checked} functions checked");
}

#[test]
fn model_epsilon_only() {
    let mut used = false;
    for path in ada_files() {
        if path
            .extension()
            .and_then(|e| e.to_str())
            .is_some_and(|e| matches!(e, "ads" | "adb"))
        {
            let text = fs::read_to_string(&path).unwrap();
            assert!(!text.contains("'Epsilon"), "Epsilon in {}", path.display());
            used |= text.contains("'Model_Epsilon");
        }
    }
    assert!(used, "Model_Epsilon is not used");
}

#[test]
fn warning_free_build() {
    if !tool_present("gprbuild", "--version") {
        return;
    }
    let (lib_ok, text, _, _) = build_and_check();
    assert!(*lib_ok, "gprbuild is not clean:\n{text}");
}

#[test]
fn invalid_input_raises_one_exception_and_edge_values_agree() {
    if !tool_present("gprbuild", "--version") {
        return;
    }
    let (_, _, ran_ok, text) = build_and_check();
    assert!(
        *ran_ok && text.contains("ADA CHECKS OK"),
        "Ada checks failed:\n{text}"
    );
}
