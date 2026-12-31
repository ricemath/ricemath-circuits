//! Tests of `tools/check_exact_numbers.py`: each case writes a small tree and runs the check on it.

use std::fs;
use std::path::PathBuf;
use std::process::Command;
#[path = "tool_present/mod.rs"]
mod tool_present;
use tool_present::tool_present;

fn run(name: &str, src: &str, constants: Option<&str>) -> (bool, String) {
    let root: PathBuf =
        std::env::temp_dir().join(format!("rm_circuits_exact_{name}_{}", std::process::id()));
    let _ = fs::remove_dir_all(&root);
    fs::create_dir_all(root.join("src")).unwrap();
    fs::create_dir_all(root.join("spec")).unwrap();
    fs::write(root.join("src/lib.rs"), src).unwrap();
    if let Some(c) = constants {
        fs::write(root.join("spec/constants.tsv"), c).unwrap();
    }
    let script = concat!(env!("CARGO_MANIFEST_DIR"), "/tools/check_exact_numbers.py");
    let out = Command::new("python3")
        .args(["-I", script])
        .arg(&root)
        .output()
        .expect("python3");
    let _ = fs::remove_dir_all(&root);
    let text = format!(
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
    (out.status.success(), text)
}

#[test]
fn accepts_exact_literals() {
    if !tool_present("python3", "--version") {
        return;
    }
    let (ok, t) = run(
        "ok",
        "const A: f64 = 0.5;\nconst B: f64 = 1e44;\nconst C: f64 = 2.0;\nconst D: f64 = 0.125;\n",
        None,
    );
    assert!(ok, "{t}");
}

#[test]
fn refuses_a_rounded_decimal() {
    if !tool_present("python3", "--version") {
        return;
    }
    let (ok, t) = run("bad", "const A: f64 = 1.0;\nconst B: f64 = 0.1;\n", None);
    assert!(!ok);
    assert!(t.contains("src/lib.rs:2") && t.contains("0.1"), "{t}");
}

#[test]
fn refuses_a_negative_power_of_ten() {
    if !tool_present("python3", "--version") {
        return;
    }
    let (ok, t) = run("neg", "const A: f64 = 1e-7;\n", None);
    assert!(!ok && t.contains("1e-7"), "{t}");
}

#[test]
fn ignores_comments_strings_and_tests() {
    if !tool_present("python3", "--version") {
        return;
    }
    let src = "// 0.1\n/* 0.2 */\nconst S: &str = \"0.3\";\nconst A: f64 = 1.5;\n#[cfg(test)]\nmod t { const X: f64 = 0.7; }\n";
    let (ok, t) = run("mask", src, None);
    assert!(ok, "{t}");
}

#[test]
fn accepts_a_number_of_a_data_file() {
    if !tool_present("python3", "--version") {
        return;
    }
    let (ok, t) = run(
        "data",
        "const G: f64 = 6.674;\n",
        Some("name\tvalue\nG\t6.674\n"),
    );
    assert!(ok, "{t}");
    let (ok, _) = run("nodata", "const G: f64 = 6.674;\n", None);
    assert!(!ok);
}

#[test]
fn accepts_marks() {
    if !tool_present("python3", "--version") {
        return;
    }
    let src = "const A: f64 = 0.1; // exact-ok: algorithm tolerance\n// exact-ok-begin: table from a generator\nconst B: f64 = 0.3;\n// exact-ok-end\n";
    let (ok, t) = run("marks", src, None);
    assert!(ok, "{t}");
    let (ok, _) = run(
        "after",
        "// exact-ok-begin: g\nconst B: f64 = 0.3;\n// exact-ok-end\nconst C: f64 = 0.3;\n",
        None,
    );
    assert!(!ok);
}

// Number-form lists describe the repository and are excluded from the crate package.
#[test]
fn assigned_lists_have_examples_and_reasons_for_missing_forms() {
    let lists = [
        include_str!("../docs/number-forms/color.tsv"),
        include_str!("../docs/number-forms/led_timer.tsv"),
        include_str!("../docs/number-forms/marks.tsv"),
        include_str!("../docs/number-forms/network.tsv"),
        include_str!("../docs/number-forms/pairs.tsv"),
        include_str!("../docs/number-forms/reactance.tsv"),
        include_str!("../docs/number-forms/series.tsv"),
        include_str!("../docs/number-forms/uncertain.tsv"),
        include_str!("../docs/number-forms/whole_task.tsv"),
        include_str!("../docs/number-forms/wire.tsv"),
    ];
    for list in lists {
        for line in list.lines().skip(1).filter(|line| !line.starts_with('#')) {
            let cells: Vec<_> = line.split('\t').collect();
            assert_eq!(cells.len(), 9, "{line}");
            assert!(!cells.contains(&"?"), "{line}");
            if cells[1..6].contains(&"-") {
                assert!(!cells[8].is_empty(), "{line}");
            }
            if cells[2] == "rounded" || cells[4] != "-" {
                assert!(!cells[7].is_empty(), "{line}");
            }
        }
    }
}

