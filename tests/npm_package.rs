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
