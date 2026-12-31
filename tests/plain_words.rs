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

#[test]
fn named_pages_have_short_distinct_descriptions() {
    // Given the named pages, when their paragraphs are read, then each is short and starts with an action.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let page = std::fs::read_to_string(root.join("docs/pages/plain-words/part-1.md"))
        .expect("the named function descriptions exist");
    assert_eq!(page.matches("\n### ").count(), 40);
    assert!(page.contains("[functions.md](../functions.md)"));
    let forms = std::fs::read_to_string(root.join("docs/pages/plain-words/number-forms.md"))
        .expect("the additional function descriptions exist");
    for section in page
        .split("\n### ")
        .skip(1)
        .chain(forms.split("\n### ").skip(1))
    {
        let (_, text) = section
            .split_once("**In plain words:** ")
            .expect("each named function has a labelled paragraph");
        let text = text.trim();
        assert!(text.split_whitespace().count() <= 45, "{section}");
        assert!((2..=3).contains(&text.matches('.').count()), "{section}");
        assert!(
            ["Tells ", "Gives ", "Finds ", "Estimates ", "Describes "]
                .iter()
                .any(|verb| text.starts_with(verb)),
            "{section}"
        );
        assert!(!text.chars().any(|c| c.is_ascii_digit()), "{section}");
        assert!(!text.contains(['`', '=', '*', '/', '<', '>']), "{section}");
    }
}

#[test]
fn later_row_and_gate_step_are_connected() {
    // Given the later row and gate parts, when inspected, then the deferred names and checker are connected.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    let todo = std::fs::read_to_string(root.join("tools/plain-words-todo/2.txt"))
        .expect("the later row has its name list");
    let names: std::collections::BTreeSet<_> = todo.lines().collect();
    assert_eq!(names.len(), 40);
    assert_eq!(names.len(), todo.lines().count());
    let gate = std::fs::read_to_string(root.join("tools/gate.sh")).expect("the gate exists");
    assert!(gate.contains("for part in tools/gate.d/[0-9][0-9]-*.sh; do"));
    assert!(gate.contains("(. \"./$part\")"));
    let part = std::fs::read_to_string(root.join("tools/gate.d/96-plain-words.sh"))
        .expect("the checker has a gate part");
    assert!(
        part.lines()
            .any(|line| line == "python3 -I tools/check_plain_words.py")
    );
}
