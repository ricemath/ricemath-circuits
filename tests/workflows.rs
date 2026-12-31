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
        "npm.yml",
        "cpan.yml",
        "nuget.yml",
        "maven.yml",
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
    assert!(
        wh.contains("tags: ['py-v*']"),
        "wheels.yml lacks the py-v tag"
    );
    assert!(!wh.contains("'v*'"), "wheels.yml still starts on v*");
    let (head, publish) = wh.split_once("\n  publish:\n").expect("publish job");
    assert!(head.contains("uses: ./.github/workflows/platform-wheels.yml"));
    for want in [
        "    needs: wheels\n",
        "    if: startsWith(github.ref, 'refs/tags/py-v')\n",
        "    environment: pypi\n",
        "    permissions:\n      id-token: write\n",
        "pattern: wheels-*",
        "packages-dir: dist",
    ] {
        assert!(publish.contains(want), "publish job lacks {want}");
    }
    assert_eq!(wh.matches("id-token: write").count(), 1, "id-token");
    assert!(!head.contains("id-token"), "wheels job has id-token");
    assert!(
        !head.to_lowercase().contains("twine"),
        "wheels.yml names twine"
    );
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

#[test]
fn publish_checks_the_wheel_version_against_the_tag() {
    let wh = read(".github/workflows/wheels.yml");
    let start = wh
        .find("      - name: The version of each wheel")
        .expect("step");
    let body: Vec<&str> = wh[start..].lines().skip(1).collect();
    let mut script = String::new();
    for line in body {
        if line.trim_start().starts_with("- uses:") || line.trim_start().starts_with("- name:") {
            break;
        }
        if line.trim_start() == "run: |" {
            continue;
        }
        script.push_str(line.trim_start());
        script.push('\n');
    }
    let dir = std::env::temp_dir().join(format!("wheels-version-{}", std::process::id()));
    let run = |files: &[&str], tag: &str| -> bool {
        let _ = fs::remove_dir_all(&dir);
        fs::create_dir_all(dir.join("dist")).expect("dist");
        for f in files {
            fs::write(dir.join("dist").join(f), b"").expect("wheel");
        }
        fs::write(dir.join("script.sh"), &script).expect("script");
        std::process::Command::new("sh")
            .arg("script.sh")
            .current_dir(&dir)
            .env("GITHUB_REF_NAME", tag)
            .status()
            .expect("sh")
            .success()
    };
    let ok = run(&["pyrmathcircuits-0.1.0-py3-none-any.whl"], "py-v0.1.0");
    let wrong = run(&["pyrmathcircuits-0.2.0-py3-none-any.whl"], "py-v0.1.0");
    let empty = run(&[], "py-v0.1.0");
    let _ = fs::remove_dir_all(&dir);
    assert!(ok, "matching version must pass");
    assert!(!wrong, "wheel of another version must fail");
    assert!(!empty, "no wheel must fail");
}

#[test]
fn pyproject_names_the_repository_and_keeps_the_version() {
    let py = read("python/pyproject.toml");
    assert!(py.contains("[project.urls]"));
    assert!(py.contains("Homepage = \"https://ricemath.com\""));
    assert!(py.contains("Repository = \"https://github.com/ricemath/ricemath-circuits\""));
    assert!(py.contains("version = \"0.1.0\""));
}
