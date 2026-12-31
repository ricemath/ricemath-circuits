//! Checks plain-word function pages and the missing-text regression cases.

use std::path::Path;
use std::process::Command;

#[test]
fn plain_words_checker_and_coverage() {
    // Given the function pages, when checked, then every page has distinct plain text or a later-row entry.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let output = Command::new("python3")
        .args(["-I", "tools/check_plain_words.py"])
        .current_dir(root)
        .output()
        .expect("Python runs the function-page checker");
    assert!(
        output.status.success(),
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
