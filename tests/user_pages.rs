//! The user-page check (`tools/check_pages.py`): it passes on this repository and fails on a page without the footer.

#[path = "tool_present/mod.rs"]
mod tool_present;

use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

#[test]
fn check_passes_on_the_repository() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let out = Command::new("python3")
        .arg("-I")
        .arg(root().join("tools/check_pages.py"))
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    assert!(String::from_utf8_lossy(&out.stdout).contains("user pages: ok"));
}

#[test]
fn check_fails_for_a_page_without_the_footer() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let dir = std::env::temp_dir().join(format!("user_pages_{}", std::process::id()));
    std::fs::create_dir_all(dir.join("tools")).unwrap();
    std::fs::create_dir_all(dir.join("docs/pages")).unwrap();
    std::fs::copy(
        root().join("tools/check_pages.py"),
        dir.join("tools/check_pages.py"),
    )
    .unwrap();
    std::fs::write(dir.join("README.md"), "# x\n\n## Release notes\n").unwrap();
    for name in ["functions.md", "under-construction.md"] {
        let page = std::fs::read_to_string(root().join("docs/pages").join(name)).unwrap();
        std::fs::write(dir.join("docs/pages").join(name), page).unwrap();
    }
    let out = Command::new("python3")
        .arg("-I")
        .arg(dir.join("tools/check_pages.py"))
        .output()
        .unwrap();
    std::fs::remove_dir_all(&dir).unwrap();
    assert!(!out.status.success());
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(err.contains("README.md: missing: justanyone.com"), "{err}");
}

#[test]
fn language_pages_keep_build_work_in_technical_notes() {
    // Given the C and MATLAB user pages, when read, then build-work words stay in Technical notes.
    for name in ["docs/c-api.md", "matlab/README.md"] {
        let text = std::fs::read_to_string(root().join(name)).unwrap();
        let (user, notes) = text.split_once("\n## Technical notes\n").unwrap();
        let (notes, footer) = notes.split_once("\n---\n").unwrap();
        assert!(!notes.contains("\n## "), "{name}: notes must be last");
        assert!(footer.trim_end().ends_with("<!-- user-page -->"));
        let mut code = false;
        for line in user.lines() {
            if line.starts_with("```") {
                code = !code;
            }
            if code {
                continue;
            }
            let lower = line.to_lowercase();
            for words in [
                "the gate",
                "gate.sh",
                "gate green",
                "owner step",
                "owner check",
                "the owner",
                "owner decision",
                "later task",
                "later row",
                "(d54)",
                "(d55)",
            ] {
                for (start, _) in lower.match_indices(words) {
                    let after = &lower[start + words.len()..];
                    assert!(after.starts_with(char::is_alphanumeric), "{name}: {line}");
                }
            }
            assert!(
                ![
                    "## Status",
                    "## Lint and tests",
                    "## Lint",
                    "## Tests",
                    "## Test"
                ]
                .contains(&line),
                "{name}: {line}"
            );
        }
        assert!(!text.to_lowercase().contains("(owner steps)"));
    }
}
