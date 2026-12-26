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
