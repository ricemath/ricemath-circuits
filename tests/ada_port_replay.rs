//! The Ada replay program and function coverage of the Ada port (ada/).
//! Fixtures come from tests/data/ (written by tools/oracle/); the tables come from `tools/gen_ada_tables.py`.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};
use std::sync::OnceLock;
#[path = "tool_present/mod.rs"]
mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

fn run(program: &str, dir: &Path, args: &[&str]) -> Output {
    Command::new(program)
        .current_dir(dir)
        .args(args)
        .output()
        .unwrap_or_else(|e| panic!("{program} is not installed or cannot run: {e}"))
}

fn fixtures() -> Vec<String> {
    let mut all: Vec<String> = fs::read_dir(root().join("tests/data"))
        .unwrap()
        .map(|e| e.unwrap().path().to_string_lossy().to_string())
        // The pins of the plain calls are text of calls, not fixture rows.
        .filter(|p| !p.ends_with("plain_api.tsv"))
        .filter(|p| {
            Path::new(p)
                .extension()
                .is_some_and(|e| e.eq_ignore_ascii_case("tsv"))
        })
        .collect();
    all.sort();
    all
}

/// Builds the library and the replay program once; returns the replay program path.
fn replay_program() -> &'static PathBuf {
    static BUILT: OnceLock<PathBuf> = OnceLock::new();
    BUILT.get_or_init(|| {
        let ada = root().join("ada");
        let lib = run("gprbuild", &ada, &["-q", "-P", "ricemath_circuits.gpr"]);
        assert!(lib.status.success(), "library build failed");
        let tests = ada.join("tests");
        let table = tests.join("replay_table.ads");
        let made = run(
            "python3",
            &root(),
            &["-I", "tools/gen_ada_tables.py", table.to_str().unwrap()],
        );
        assert!(made.status.success(), "generator failed");
        let built = run("gprbuild", &tests, &["-q", "-P", "circuits_replay.gpr"]);
        assert!(
            built.status.success(),
            "replay build failed: {}",
            String::from_utf8_lossy(&built.stderr)
        );
        tests.join("obj_replay/circuits_replay")
    })
}

fn replay(extra: &[&str]) -> Output {
    let files = fixtures();
    let mut args: Vec<&str> = extra.to_vec();
    args.extend(files.iter().map(String::as_str));
    run(replay_program().to_str().unwrap(), &root(), &args)
}

#[test]
fn fixtures_agree_with_rust() {
    if !tool_present("gprbuild", "--version") {
        return;
    }
    if !tool_present("python3", "--version") {
        return;
    }
    let out = replay(&[]);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(out.status.success(), "replay failed:\n{text}");
    assert!(text.contains("REPLAY OK"), "{text}");
    let rows: usize = text
        .split_whitespace()
        .rev()
        .nth(1)
        .and_then(|n| n.parse().ok())
        .unwrap();
    assert!(rows >= 700, "only {rows} rows replayed");
}

#[test]
fn mismatch_fails_and_names_the_fixture() {
    if !tool_present("gprbuild", "--version") {
        return;
    }
    if !tool_present("python3", "--version") {
        return;
    }
    let out = replay(&["--perturb"]);
    let text = String::from_utf8_lossy(&out.stdout);
    assert!(!out.status.success(), "a changed value must fail");
    assert!(
        text.contains("MISMATCH") && text.contains(".tsv:"),
        "{text}"
    );
}

#[test]
fn generator_is_deterministic_and_stays_under_ada() {
    if !tool_present("python3", "--version") {
        return;
    }
    let dir = root().join("ada/tests/obj_replay");
    fs::create_dir_all(&dir).unwrap();
    let (a, b) = (dir.join("table_a.ads"), dir.join("table_b.ads"));
    for p in [&a, &b] {
        let out = run(
            "python3",
            &root(),
            &["-I", "tools/gen_ada_tables.py", p.to_str().unwrap()],
        );
        assert!(out.status.success());
    }
    assert_eq!(fs::read(&a).unwrap(), fs::read(&b).unwrap());
    let outside = run(
        "python3",
        &root(),
        &["-I", "tools/gen_ada_tables.py", "docs/not_allowed.ads"],
    );
    assert!(!outside.status.success(), "output outside ada/ must fail");
    assert!(!root().join("docs/not_allowed.ads").exists());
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

/// The functions of the row that adds the E series, pairs, colours, marks and uncertain numbers.
/// The page may never excuse one of these, or one of their `_u` and `_propagate` forms.
const ROW_FUNCTIONS: [&str; 16] = [
    "e_series_values",
    "e_series_below",
    "e_series_above",
    "nearest_e_series",
    "is_e_series",
    "series_tolerance_percent",
    "divider_best_pair",
    "resistor_best_pair",
    "resistor_from_colors",
    "resistor_color_code",
    "resistor_from_mark",
    "capacitor_from_mark",
    "parallel_exact",
    "rc_pair_for_cutoff",
    "timer_555_parts",
    "tolerance",
];

fn base_name(name: &str) -> &str {
    name.strip_suffix("_propagate")
        .or_else(|| name.strip_suffix("_u"))
        .unwrap_or(name)
}

/// Names from `names` that the Ada spec lacks and that the page does not name with a reason.
/// The full name is compared: a `_u` or `_propagate` form is not cut to its plain name.
/// A function of the row has no excuse: it must be in the Ada spec.
fn unexplained(names: &[String], ada_spec: &str, page: &str) -> Vec<String> {
    let code = ada_spec
        .to_lowercase()
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ");
    names
        .iter()
        .filter(|n| !code.contains(&format!("function {} ", camel(n).to_lowercase())))
        .filter(|n| {
            ROW_FUNCTIONS.contains(&base_name(n))
                || !page.lines().any(|l| {
                    l.trim_start().starts_with(&format!("- `{n}`: ")) && l.len() > n.len() + 8
                })
        })
        .cloned()
        .collect()
}

fn rust_functions() -> Vec<String> {
    let mut v: Vec<String> = fs::read_dir(root().join("spec/functions"))
        .unwrap()
        .map(|e| {
            e.unwrap()
                .path()
                .file_stem()
                .unwrap()
                .to_string_lossy()
                .to_string()
        })
        .collect();
    v.sort();
    v
}

/// Each function of the C header by its full name, without the `_batch` forms.
fn header_functions() -> Vec<String> {
    let header = fs::read_to_string(root().join("capi/include/ricemath_circuits.h")).unwrap();
    let mut v: Vec<String> = header
        .split("rm_circuits_")
        .skip(1)
        .filter_map(|rest| {
            let end = rest.find('(')?;
            let name = &rest[..end];
            let simple = name
                .chars()
                .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '_');
            (simple && !name.ends_with("_batch") && header_is_function(rest, end))
                .then(|| name.to_string())
        })
        .collect();
    v.sort();
    v.dedup();
    v
}

fn header_is_function(rest: &str, end: usize) -> bool {
    !rest[..end].is_empty() && rest[end..].starts_with('(')
}

#[test]
fn coverage_complete() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let page = fs::read_to_string(root().join("ada/README.md")).unwrap();
    let names = rust_functions();
    assert!(names.len() > 60);
    let missing = unexplained(&names, &spec, &page);
    assert!(
        missing.is_empty(),
        "no Ada function and no reason: {missing:?}"
    );
}

#[test]
fn every_form_of_the_row_is_in_ada() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let page = fs::read_to_string(root().join("ada/README.md")).unwrap();
    let all = header_functions();
    assert!(all.len() > 150, "header parsed wrongly: {}", all.len());
    let row: Vec<String> = all
        .into_iter()
        .filter(|n| ROW_FUNCTIONS.contains(&base_name(n)))
        .collect();
    assert!(row.len() >= 20, "{row:?}");
    let missing = unexplained(&row, &spec, &page);
    assert!(
        missing.is_empty(),
        "missing Ada forms of the row: {missing:?}"
    );
}

#[test]
fn page_does_not_excuse_a_function_of_the_row() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let names = vec!["nearest_e_series_u".to_string(), "tolerance".to_string()];
    let without = spec.replace("Nearest_E_Series_U", "Nearest_E_Series_Gone");
    let page = "- `nearest_e_series_u`: not here yet because of a reason.\n";
    assert_eq!(
        unexplained(&names, &without, page),
        vec!["nearest_e_series_u".to_string()]
    );
}

#[test]
fn missing_function_fails_and_is_named() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let page = fs::read_to_string(root().join("ada/README.md")).unwrap();
    let mut names = rust_functions();
    names.push("flux_capacitor_gain".to_string());
    assert_eq!(
        unexplained(&names, &spec, &page),
        vec!["flux_capacitor_gain".to_string()]
    );
    // A name in the page without a reason does not count.
    let bare = format!("{page}\n- `flux_capacitor_gain`:\n");
    assert_eq!(unexplained(&names, &spec, &bare).len(), 1);
}

#[test]
fn replay_checks_error_kind_and_argument_name() {
    if !tool_present("gprbuild", "--version") {
        return;
    }
    if !tool_present("python3", "--version") {
        return;
    }
    // The replay program refuses a non-finite first input of each fixture function and
    // compares the message start with "invalid: `<first argument>`" (name from the spec table).
    let src = fs::read_to_string(root().join("ada/tests/circuits_replay.adb")).unwrap();
    assert!(src.contains("\"invalid: `\" & Arg & \"`\""));
    let table = fs::read_to_string(root().join("ada/tests/replay_table.ads")).unwrap_or_default();
    let out = replay(&[]);
    assert!(out.status.success());
    let table = if table.is_empty() {
        fs::read_to_string(root().join("ada/tests/replay_table.ads")).unwrap()
    } else {
        table
    };
    assert!(table.contains("\"led_resistor\" then \"v_supply\""));
}
