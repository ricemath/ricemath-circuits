//! Validate the proposed inductor and converter function list without implementing its functions.
#![cfg(test)]

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};

const DOCUMENT: &str = "docs/expansion/inductors-and-converters.md";

fn block_errors(name: &str, lines: &[&str]) -> Vec<String> {
    let mut errors = Vec::new();
    let inputs: Vec<_> = lines
        .iter()
        .filter(|line| line.starts_with("- Input:"))
        .collect();
    if inputs.is_empty()
        || inputs
            .iter()
            .any(|line| !line.contains("range: ") || !line.contains('[') || !line.contains(']'))
    {
        errors.push(format!("{name}: missing input unit or range"));
    }
    for prefix in ["Formula: ", "Result: ", "Errors: "] {
        if !lines
            .iter()
            .any(|line| line.starts_with(prefix) && line.len() > prefix.len())
        {
            errors.push(format!("{name}: missing {prefix}"));
        }
    }
    if lines
        .iter()
        .filter(|line| {
            line.starts_with("- Worked: ") && line.contains(" -> ") && line.contains("; check: ")
        })
        .count()
        < 3
    {
        errors.push(format!("{name}: fewer than three checked worked values"));
    }
    if !lines.iter().any(|line| {
        ["Source: ", "Derivation: ", "Definition: "]
            .iter()
            .any(|prefix| line.starts_with(prefix) && line.len() > prefix.len())
    }) {
        errors.push(format!("{name}: missing source, derivation or definition"));
    }
    errors
}

fn validate(text: &str, public: &BTreeSet<String>) -> Vec<String> {
    let mut errors = Vec::new();
    let mut names = BTreeSet::new();
    let mut in_part = false;
    let mut part_count = 0;
    let mut part = "";
    let mut name = None;
    let mut lines = Vec::new();
    for line in text.lines().chain(core::iter::once("## End")) {
        if line.starts_with("## ") || line.starts_with("### ") {
            if let Some(previous) = name.take() {
                errors.extend(block_errors(previous, &lines));
                lines.clear();
            }
            if let Some(section) = line.strip_prefix("## ") {
                if in_part && part_count > 14 {
                    errors.push(format!("{part}: more than 14 functions"));
                }
                in_part = section.starts_with("Part ");
                part = section;
                part_count = 0;
            } else if let Some(function) = line.strip_prefix("### ") {
                if !names.insert(function) {
                    errors.push(format!("{function}: duplicate name"));
                }
                if in_part {
                    part_count += 1;
                    if function.is_empty()
                        || !function.bytes().all(|byte| {
                            byte.is_ascii_lowercase() || byte.is_ascii_digit() || byte == b'_'
                        })
                        || !function.starts_with(|c: char| c.is_ascii_lowercase())
                    {
                        errors.push(format!("{function}: not snake_case"));
                    }
                    if public.contains(function) {
                        errors.push(format!("{function}: already public in src/"));
                    }
                    name = Some(function);
                }
            }
        } else if name.is_some() {
            lines.push(line);
        }
    }
    if names.is_empty() {
        errors.push("no function blocks".to_owned());
    }
    errors
}

fn public_functions(folder: &Path, names: &mut BTreeSet<String>) -> std::io::Result<()> {
    for entry in fs::read_dir(folder)? {
        let path = entry?.path();
        if path.is_dir() {
            public_functions(&path, names)?;
        } else if path.extension().is_some_and(|extension| extension == "rs") {
            let text = fs::read_to_string(path)?;
            for line in text.lines() {
                let line = line.trim_start();
                if let Some(tail) = line
                    .strip_prefix("pub fn ")
                    .or_else(|| line.strip_prefix("pub const fn "))
                {
                    let name: String = tail
                        .chars()
                        .take_while(|c| c.is_alphanumeric() || *c == '_')
                        .collect();
                    names.insert(name);
                }
            }
        }
    }
    Ok(())
}

fn root() -> PathBuf {
    PathBuf::from(
        std::env::var_os("CARGO_MANIFEST_DIR")
            .expect("Cargo supplies the manifest directory at run time"),
    )
}

#[test]
fn function_blocks_have_ranges_formulas_checked_values_and_derivations() {
    let path = root().join(DOCUMENT);
    let text = match fs::read_to_string(path) {
        Ok(text) => text,
        Err(error) if error.kind() == std::io::ErrorKind::NotFound => {
            eprintln!("function list absent in unpacked package; repository-only check passes");
            return;
        }
        Err(error) => panic!("cannot read function list: {error}"),
    };
    let mut public = BTreeSet::new();
    public_functions(&root().join("src"), &mut public).expect("read Rust sources");
    let errors = validate(&text, &public);
    assert!(errors.is_empty(), "{}", errors.join("\n"));
}

fn sample() -> String {
    let block = "## Part 1: Sample\n### sample_function\n- Input: x [H]; range: x > 0\nResult: y [H]\nFormula: y = x\nErrors: nonfinite x\nDefinition: identity for validator testing\n";
    format!(
        "{block}{}",
        "- Worked: x=one -> one H; check: identity\n".repeat(3)
    )
}

#[test]
fn missing_worked_value_fails_and_names_the_function() {
    let good = sample();
    assert_eq!(validate(&good, &BTreeSet::new()), Vec::<String>::new());
    let bad = good.replacen("- Worked: x=one -> one H; check: identity\n", "", 1);
    let errors = validate(&bad, &BTreeSet::new());
    assert_eq!(
        errors,
        ["sample_function: fewer than three checked worked values"]
    );
}

#[test]
fn malformed_blocks_duplicates_and_oversized_parts_fail() {
    for (needle, replacement, message) in [
        ("; range: x > 0", "", "input unit or range"),
        ("Formula: y = x", "", "Formula:"),
        (
            "Definition: identity for validator testing",
            "",
            "missing source",
        ),
    ] {
        let errors = validate(&sample().replace(needle, replacement), &BTreeSet::new());
        assert!(
            errors.iter().any(|error| error.contains(message)),
            "{errors:?}"
        );
    }
    let duplicate = sample() + &sample();
    assert!(
        validate(&duplicate, &BTreeSet::new())
            .iter()
            .any(|e| e.contains("duplicate"))
    );
    let many = sample().replace("## Part 1: Sample\n", "").repeat(15);
    assert!(
        validate(
            &("## Part 1: Sample\n".to_owned() + &many),
            &BTreeSet::new()
        )
        .iter()
        .any(|e| e.contains("more than 14"))
    );
}

#[test]
fn a_proposed_function_already_in_sources_is_rejected() {
    let public = BTreeSet::from(["sample_function".to_owned()]);
    assert!(
        validate(&sample(), &public)
            .iter()
            .any(|e| e == "sample_function: already public in src/")
    );
}

#[test]
fn proposed_function_names_are_not_public_in_sources() {
    let path = root().join(DOCUMENT);
    if !path.exists() {
        eprintln!("function list absent in unpacked package; name comparison passes");
        return;
    }
    let text = fs::read_to_string(path).expect("read function list");
    let mut public = BTreeSet::new();
    public_functions(&root().join("src"), &mut public).expect("read Rust sources");
    assert!(!public.is_empty(), "source scan must find public functions");
    let errors = validate(&text, &public);
    assert!(
        !errors.iter().any(|e| e.contains("already public")),
        "{errors:?}"
    );
}
