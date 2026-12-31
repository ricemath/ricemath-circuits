//! npm publication must stay limited to matching tags; manual runs only pack a dry run.
use std::{fs, path::Path};

#[test]
fn npm_manual_run_cannot_publish() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join(".github").is_dir() {
        eprintln!("npm workflow check skipped: .github is absent from the crate archive");
        return;
    }
    let text = fs::read_to_string(root.join(".github/workflows/npm.yml")).expect("npm workflow");
    let (build, publish) = text.split_once("\n  publish:\n").expect("publish job");
    for required in [
        "tags: ['npm-v*']",
        "workflow_dispatch:",
        "if: github.event_name == 'workflow_dispatch'",
        "run: npm publish --dry-run --access public",
        "bash wasm/build-npm.sh",
        "node --test wasm/js/test/package.mjs",
        "node wasm/js/test/replay.mjs",
        "npm-v${v}",
    ] {
        assert!(build.contains(required), "missing {required}");
    }
    assert!(!build.contains("id-token:"));
    assert_eq!(build.matches("npm publish").count(), 1);
    for required in [
        "needs: build",
        "if: github.ref_type == 'tag' && startsWith(github.ref_name, 'npm-v')",
        "environment: npm",
        "id-token: write",
        "run: npm publish --provenance --access public",
    ] {
        assert!(publish.contains(required), "missing {required}");
    }
    assert!(!text.contains("secrets."));
    assert_eq!(text.matches("id-token: write").count(), 1);
}

#[test]
fn npm_tag_must_match_the_package_version() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join(".github").is_dir() {
        eprintln!("npm tag check skipped: .github is absent from the crate archive");
        return;
    }
    let text = fs::read_to_string(root.join(".github/workflows/npm.yml")).expect("npm workflow");
    let (_, step) = text.split_once("      - name: tag is ").expect("tag step");
    let (step, _) = step.split_once("\n      - run:").expect("next step");
    let (_, script) = step.split_once("        run: |\n").expect("tag script");
    let script = script
        .lines()
        .map(|line| line.strip_prefix("          ").expect("script indentation"))
        .collect::<Vec<_>>()
        .join("\n");
    let version = std::process::Command::new("node")
        .args(["-p", "require('./wasm/js/package.json').version"])
        .current_dir(root)
        .output()
        .expect("node");
    assert!(version.status.success());
    let version = String::from_utf8(version.stdout).expect("version text");
    for (tag, expected) in [
        (format!("npm-v{}", version.trim()), true),
        (format!("npm-v{}-wrong", version.trim()), false),
        (format!("v{}", version.trim()), false),
        (String::new(), false),
    ] {
        let result = std::process::Command::new("sh")
            .args(["-eu", "-c", &script])
            .env("REF_NAME", &tag)
            .current_dir(root)
            .output()
            .expect("tag check");
        assert_eq!(result.status.success(), expected, "tag {tag}");
    }
}
