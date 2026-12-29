//! Checks the workflow files under .github/workflows: pinned actions, own files only, current runners, own names.

use std::fs;
use std::path::Path;

fn workflows() -> Vec<(String, String)> {
    let dir = Path::new(env!("CARGO_MANIFEST_DIR")).join(".github/workflows");
    let mut found = Vec::new();
    for entry in fs::read_dir(dir).expect("workflow folder") {
        let path = entry.expect("entry").path();
        if path.extension().is_some_and(|e| e == "yml") {
            let name = path
                .file_name()
                .expect("name")
                .to_string_lossy()
                .into_owned();
            found.push((name, fs::read_to_string(&path).expect("read")));
        }
    }
    found.sort();
    found
}

fn read(path: &str) -> String {
    fs::read_to_string(Path::new(env!("CARGO_MANIFEST_DIR")).join(path)).expect("read")
}

#[test]
fn own_workflows_exist() {
    let names: Vec<String> = workflows().into_iter().map(|w| w.0).collect();
    for want in [
        "platform-tests.yml",
        "platform-wheels.yml",
        "release-ci.yml",
        "wheels.yml",
        "c-release.yml",
    ] {
        assert!(names.iter().any(|n| n == want), "missing {want}");
    }
}

#[test]
fn every_action_has_a_full_commit_id() {
    for (name, text) in workflows() {
        for line in text.lines() {
            let line = line.trim_start().trim_start_matches("- ");
            let Some(rest) = line.strip_prefix("uses:") else {
                continue;
            };
            let target = rest.split_whitespace().next().unwrap_or("");
            if target.starts_with("./") {
                continue;
            }
            let (_, id) = target
                .split_once('@')
                .unwrap_or_else(|| panic!("{name}: no id in {target}"));
            assert!(
                id.len() == 40 && id.bytes().all(|b| b.is_ascii_hexdigit()),
                "{name}: {target}"
            );
        }
    }
}

#[test]
fn no_workflow_of_another_repository_or_retired_runner() {
    for (name, text) in workflows() {
        assert!(
            !text.contains("uses: ricemath/"),
            "{name} uses a ricemath workflow"
        );
        for runner in ["macos-13", "macos-14"] {
            assert!(!text.contains(runner), "{name} names {runner}");
        }
    }
}

#[test]
fn names_are_those_of_this_repository() {
    let cargo = read("Cargo.toml");
    let py = read("python/pyproject.toml");
    let capi = read("capi/Cargo.toml");
    let wasm = read("wasm/Cargo.toml");
    for (file, name) in [
        (&cargo, "ricemath-circuits"),
        (&capi, "ricemath-circuits-capi"),
        (&wasm, "ricemath-circuits-wasm"),
        (&py, "pyrmathcircuits"),
    ] {
        assert!(file.contains(&format!("name = \"{name}\"")), "{name}");
    }
    let all = workflows();
    let get = |n: &str| all.iter().find(|w| w.0 == n).expect("file").1.clone();
    let ci = get("release-ci.yml");
    for want in [
        "crate-name: ricemath-circuits",
        "c-library-package: ricemath-circuits-capi",
        "wasm-package: ricemath-circuits-wasm",
        "uses: ./.github/workflows/platform-tests.yml",
    ] {
        assert!(ci.contains(want), "release-ci.yml lacks {want}");
    }
    let wh = get("wheels.yml");
    for want in [
        "package-kind: ctypes",
        "library-stem: ricemath_circuits_capi",
        "python-package: pyrmathcircuits",
        "c-library-package: ricemath-circuits-capi",
        "c-library-dir: capi",
        "python/tests",
        "uses: ./.github/workflows/platform-wheels.yml",
    ] {
        assert!(wh.contains(want), "wheels.yml lacks {want}");
    }
    for forbidden in ["publish", "twine", "pypi"] {
        assert!(
            !wh.to_lowercase().contains(forbidden),
            "wheels.yml has {forbidden}"
        );
    }
    let cr = get("c-release.yml");
    for want in [
        "LIB_CAPI_PACKAGE: ricemath-circuits-capi",
        "LIB_CAPI_FILE: ricemath_circuits_capi",
        "LIB_HEADER: ricemath_circuits.h",
    ] {
        assert!(cr.contains(want), "c-release.yml lacks {want}");
    }
    for (name, text) in all {
        for other in [
            "ricemath-roots",
            "ricemath-beams",
            "ricemath_roots",
            "ricemath_beams",
        ] {
            assert!(!text.contains(other), "{name} names {other}");
        }
    }
}


#[test]
fn github_gate_uses_shared_image_and_fetches_locked_crates() {
    let ci = read(".github/workflows/ci.yml");
    for want in [
        "permissions:\n  contents: read",
        "runs-on: ubuntu-24.04",
        "image: ghcr.io/ricemath/ricemath-gate@sha256:228e761ebd0252ddda32759ecacd9cf058e94b2e3def95fdd3ce17352bf61bed",
        "run: bash .github/workflows/gate-setup.sh",
        "run: tools/gate.sh",
        "fetch-depth: 0",
    ] {
        assert!(ci.contains(want), "ci.yml lacks {want}");
    }
    assert!(ci.find("gate-setup.sh").unwrap() < ci.find("run: tools/gate.sh").unwrap());
    let setup = read(".github/workflows/gate-setup.sh");
    for want in [
        "git ls-files '*Cargo.lock'",
        r#"cargo fetch --locked --manifest-path "$folder/Cargo.toml""#,
    ] {
        assert!(setup.contains(want), "gate-setup.sh lacks {want}");
    }
}
