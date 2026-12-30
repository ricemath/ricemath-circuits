//! Every package file that has a version says the same version as the root `Cargo.toml`.
//! The test reads the repository, so it is not in the crate package.

use std::fs;
use std::path::PathBuf;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn read(path: &str) -> String {
    if path == "CHANGELOG.md" {
        let out = std::process::Command::new("python3")
            .args(["-I", "tools/parts.py", "--show", path])
            .current_dir(root())
            .output()
            .unwrap();
        assert!(out.status.success(), "{path}: parts.py --show failed");
        return String::from_utf8(out.stdout).unwrap();
    }
    fs::read_to_string(root().join(path)).unwrap_or_else(|e| panic!("{path}: {e}"))
}

/// First line that starts with `prefix` (after trimming); the text between the first pair of
/// `quote` characters after it, or the rest of the line when `quote` is a space.
fn after(text: &str, prefix: &str, quote: char) -> Option<String> {
    let line = text
        .lines()
        .map(str::trim)
        .find(|l| l.starts_with(prefix))?;
    let rest = &line[prefix.len()..];
    if quote == ' ' {
        return Some(rest.trim().to_string());
    }
    let mut parts = rest.split(quote);
    parts.next();
    parts.next().map(str::to_string)
}

/// The version of each package file, as (file, version found).
fn versions() -> Vec<(String, Option<String>)> {
    let mut out = Vec::new();
    for f in [
        "Cargo.toml",
        "capi/Cargo.toml",
        "wasm/Cargo.toml",
        "excel-xll/Cargo.toml",
        "ada/alire.toml",
        "fortran/fpm.toml",
    ] {
        out.push((f.to_string(), after(&read(f), "version = ", '"')));
    }
    out.push((
        "python/pyproject.toml".into(),
        after(&read("python/pyproject.toml"), "version = ", '"'),
    ));
    for f in ["excel/package.json", "wasm/js/package.json", ".zenodo.json"] {
        out.push((f.to_string(), after(&read(f), "\"version\":", '"')));
    }
    out.push((
        "r/DESCRIPTION".into(),
        after(&read("r/DESCRIPTION"), "Version:", ' '),
    ));
    out.push((
        "perl/META.json".into(),
        after(&read("perl/META.json"), "\"version\" :", '"'),
    ));
    for f in ["", "/Error", "/Functions", "/Measured", "/Signatures"] {
        let p = format!("perl/lib/Math/RiceMath/Circuits{f}.pm");
        out.push((p.clone(), after(&read(&p), "our $VERSION = ", '\'')));
    }
    out.push(("csharp/src/RiceMath.Circuits.csproj".into(), {
        let t = read("csharp/src/RiceMath.Circuits.csproj");
        after(&t, "<Version>", ' ').and_then(|s| s.split('<').next().map(str::to_string))
    }));
    out.push((
        "CITATION.cff".into(),
        after(&read("CITATION.cff"), "version:", '"')
            .or_else(|| after(&read("CITATION.cff"), "version:", ' ')),
    ));
    // Cargo.lock: each package of this repository.
    let lock = read("Cargo.lock");
    for name in [
        "ricemath-circuits",
        "ricemath-circuits-capi",
        "ricemath-circuits-wasm",
        "ricemath-circuits-xll",
    ] {
        let block = lock
            .split("[[package]]")
            .find(|b| b.contains(&format!("name = \"{name}\"\n")))
            .unwrap_or("");
        out.push((
            format!("Cargo.lock {name}"),
            after(block, "version = ", '"'),
        ));
    }
    out
}

fn disagreeing(list: &[(String, Option<String>)], want: &str) -> Vec<String> {
    list.iter()
        .filter(|(_, v)| v.as_deref() != Some(want))
        .map(|(f, v)| format!("{f}: {v:?}"))
        .collect()
}

#[test]
fn every_package_file_says_0_1_0() {
    let list = versions();
    assert!(
        list.len() >= 20,
        "too few package files read: {}",
        list.len()
    );
    let bad = disagreeing(&list, "0.1.0");
    assert!(
        bad.is_empty(),
        "package files with another version: {bad:?}"
    );
}

#[test]
fn a_wrong_version_fails_the_check() {
    let mut list = versions();
    list.push(("fake".into(), Some("0.1.1".into())));
    list.push(("missing".into(), None));
    assert_eq!(disagreeing(&list, "0.1.0").len(), 2);
}

#[test]
fn changelog_has_one_0_1_0_section_and_no_unreleased() {
    let t = read("CHANGELOG.md");
    assert_eq!(t.lines().filter(|l| l.starts_with("## 0.1.0")).count(), 1);
    assert!(!t.contains("Unreleased"));
}

#[test]
fn release_page_names_tags_and_workflows() {
    let t = read("docs/release-0.1.0.md");
    for s in [
        "`v0.1.0`",
        "`c-v0.1.0`",
        "`py-v0.1.0`",
        "`go/v0.1.0`",
        "npm",
        "never delete",
        "`release-ci`",
        "`C archives`",
        "`release`",
    ] {
        assert!(t.to_lowercase().contains(&s.to_lowercase()), "missing {s}");
    }
}
