//! Tests of `tools/bibliography.py --check` on a small sample tree. Each test breaks one rule of a good sample.
#[path = "../tool_present/mod.rs"]
mod tool_present;

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

const LIB: &str = "/// Adds one.\npub fn add_one(x: f64) -> f64 {\n    x + 1.0\n}\n\n/// Adds two.\npub fn add_two(x: f64) -> f64 {\n    x + 2.0\n}\n";
const WORKS: &str = "[book1990]\nkind = \"book\"\nauthors = [\"Doe, J.\"]\ntitle = \"A Book\"\nyear = 1990\nchecked = \"no\"\n";
const FUNCTIONS: &str = "[\"add_one\"]\nkind = \"textbook\"\nmethod = \"docs/methods/m.md#add_one\"\nrefs = [{ work = \"book1990\", locator = \"p. 5\", read = \"direct\", role = \"formula\" }]\n\n[\"add_two\"]\nkind = \"textbook\"\nmethod = \"docs/methods/m.md#add_two\"\nrefs = [{ work = \"book1990\", locator = \"missing\", read = \"none\", role = \"formula\" }]\n";
const METHODS: &str = "# Methods\n\n## add_one\n\nAdds 1.\n\n## add_two\n\nAdds 2.\n";

fn script() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("tools/bibliography.py")
}

fn put(root: &Path, rel: &str, text: &str) {
    let path = root.join(rel);
    fs::create_dir_all(path.parent().unwrap()).unwrap();
    fs::write(path, text).unwrap();
}

fn run(root: &Path, flag: &str) -> (bool, String) {
    let out = Command::new("python3")
        .args([
            "-I",
            script().to_str().unwrap(),
            flag,
            "--root",
            root.to_str().unwrap(),
        ])
        .output()
        .unwrap();
    (
        out.status.success(),
        String::from_utf8_lossy(&out.stderr).into_owned(),
    )
}

/// A good sample with its generated files written. The folder is removed by the caller's drop of the test name.
fn sample(name: &str) -> Option<PathBuf> {
    let manifest = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !manifest.join("tools").is_dir() {
        println!("bibliography: no tools/ folder in this package; test skipped");
        return None;
    }
    assert!(
        script().is_file(),
        "tools/ is present but tools/bibliography.py is missing"
    );
    if !tool_present::tool_present("python3", "--version") {
        return None;
    }
    let root = std::env::temp_dir().join(format!("bib-sample-{name}-{}", std::process::id()));
    let _ = fs::remove_dir_all(&root);
    put(&root, "src/lib.rs", LIB);
    put(&root, "docs/bibliography/works.toml", WORKS);
    put(&root, "docs/bibliography/functions.toml", FUNCTIONS);
    put(&root, "docs/methods/m.md", METHODS);
    put(
        &root,
        "docs/bibliography/first-gaps.txt",
        "add_two\tno source\n",
    );
    put(&root, "docs/missing-citations.txt", "add_two\tno source\n");
    assert!(run(&root, "--write").0);
    Some(root)
}

fn fails_with(root: &Path, text: &str) {
    let (ok, err) = run(root, "--check");
    assert!(!ok, "the check must fail");
    assert!(err.contains(text), "message {err:?} must contain {text:?}");
    let _ = fs::remove_dir_all(root);
}

#[test]
fn good_sample_passes() {
    let Some(root) = sample("good") else { return };
    let (ok, err) = run(&root, "--check");
    assert!(ok, "{err}");
    let _ = fs::remove_dir_all(&root);
}

#[test]
fn new_function_without_entry_fails_and_names_it() {
    let Some(root) = sample("noentry") else {
        return;
    };
    put(
        &root,
        "src/extra.rs",
        "pub fn brand_new(x: f64) -> f64 {\n    x\n}\n",
    );
    fails_with(&root, "brand_new");
}

#[test]
fn function_with_unread_work_must_be_in_gap_list() {
    let Some(root) = sample("gaplist") else {
        return;
    };
    put(&root, "docs/missing-citations.txt", "");
    fails_with(&root, "add_two: is not complete");
}

#[test]
fn gap_name_not_in_first_gaps_fails() {
    let Some(root) = sample("firstgaps") else {
        return;
    };
    put(&root, "docs/bibliography/first-gaps.txt", "");
    fails_with(&root, "first-gaps.txt");
}

#[test]
fn complete_function_in_gap_list_fails() {
    let Some(root) = sample("complete") else {
        return;
    };
    put(
        &root,
        "docs/missing-citations.txt",
        "add_two\tno source\nadd_one\tby mistake\n",
    );
    put(
        &root,
        "docs/bibliography/first-gaps.txt",
        "add_two\tx\nadd_one\tx\n",
    );
    fails_with(&root, "add_one: is complete");
}

#[test]
fn name_not_in_src_fails() {
    let Some(root) = sample("nosrc") else { return };
    put(
        &root,
        "docs/bibliography/functions.toml",
        &format!("{FUNCTIONS}\n[\"ghost\"]\nkind = \"same-as\"\nof = \"add_one\"\n"),
    );
    fails_with(&root, "ghost: not a public function");
}

#[test]
fn ref_with_unknown_work_fails() {
    let Some(root) = sample("nowork") else { return };
    put(
        &root,
        "docs/bibliography/functions.toml",
        &FUNCTIONS.replace("book1990", "other2000"),
    );
    fails_with(&root, "other2000");
}

#[test]
fn missing_via_and_missing_heading_fail() {
    let Some(root) = sample("via") else { return };
    let via = FUNCTIONS.replace("read = \"direct\"", "read = \"via\"");
    put(&root, "docs/bibliography/functions.toml", &via);
    fails_with(&root, "needs `via`");
    let Some(root) = sample("heading") else {
        return;
    };
    put(
        &root,
        "docs/methods/m.md",
        "# Methods\n\n## add_two\n\nAdds 2.\n",
    );
    fails_with(&root, "add_one: write a section");
}

#[test]
fn direct_ref_without_locator_fails() {
    let Some(root) = sample("locator") else {
        return;
    };
    put(
        &root,
        "docs/bibliography/functions.toml",
        &FUNCTIONS.replace("p. 5", "missing"),
    );
    fails_with(&root, "needs a locator");
}

#[test]
fn changed_doc_comment_fails() {
    let Some(root) = sample("generated") else {
        return;
    };
    put(&root, "src/lib.rs", LIB);
    fails_with(&root, "lib.rs: differs");
}

#[test]
fn check_writes_the_files_that_are_not_in_git() {
    let Some(root) = sample("made") else {
        return;
    };
    put(&root, "docs/bibliography/works.bib", "hand edit\n");
    let (ok, err) = run(&root, "--check");
    assert!(ok, "{err}");
    let bib = fs::read_to_string(root.join("docs/bibliography/works.bib")).unwrap();
    assert!(bib.contains("@book{book1990"), "{bib}");
    let _ = fs::remove_dir_all(&root);
}
