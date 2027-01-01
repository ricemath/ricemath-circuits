//! Checks plain-word function pages and the missing-text regression cases.

use std::path::Path;
use std::process::Command;

fn repository_root() -> Option<&'static Path> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    repository_files_available(root).then_some(root)
}

fn repository_files_available(root: &Path) -> bool {
    if root.join("tools").is_dir() {
        return true;
    }
    assert!(
        root.join("Cargo.toml.orig").is_file(),
        "repository tools are missing outside an unpacked crate archive"
    );
    false
}

#[test]
fn repository_checks_recognize_an_unpacked_archive() {
    // Given an archive without repository tools, when classified, then no external checker is needed.
    let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join("plain-words-archive");
    std::fs::create_dir_all(&root).expect("the archive test folder exists");
    std::fs::write(root.join("Cargo.toml.orig"), "").expect("the archive marker exists");
    assert!(!repository_files_available(&root));
    let checkout = root.join("checkout");
    std::fs::create_dir_all(checkout.join("tools")).expect("the checkout tools exist");
    assert!(repository_files_available(&checkout));
}

#[test]
#[should_panic(expected = "repository tools are missing outside an unpacked crate archive")]
fn missing_checkout_tools_are_an_error() {
    // Given a checkout without its tools, when classified, then it fails instead of skipping checks.
    let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join("plain-words-missing-tools");
    std::fs::create_dir_all(&root).expect("the missing-tools test folder exists");
    repository_files_available(&root);
}

#[test]
fn plain_words_checker_and_coverage() {
    // Given the function pages, when checked, then every page has distinct plain text or a later-row entry.
    let Some(root) = repository_root() else {
        return; // Function pages and their checker are not part of the crate archive.
    };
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
    let Some(root) = repository_root() else {
        return; // Function pages are checked in the repository, not in the crate archive.
    };
    let page = std::fs::read_to_string(root.join("docs/pages/plain-words/part-1.md"))
        .expect("the named function descriptions exist");
    assert_eq!(page.matches("\n### ").count(), 40);
    assert!(page.contains("[functions.md](../functions.md)"));
    let second_page = std::fs::read_to_string(root.join("docs/pages/plain-words/part-2.md"))
        .expect("the second set of function descriptions exists");
    assert!(second_page.contains("[functions.md](../functions.md)"));
    let forms = std::fs::read_to_string(root.join("docs/pages/plain-words/number-forms.md"))
        .expect("the additional function descriptions exist");
    for section in page
        .split("\n### ")
        .skip(1)
        .chain(second_page.split("\n### ").skip(1))
        .chain(forms.split("\n### ").skip(1))
    {
        let (_, text) = section
            .split_once("**In plain words:** ")
            .expect("each named function has a labelled paragraph");
        let text = text.trim();
        assert!(text.split_whitespace().count() <= 45, "{section}");
        assert!(
            (1..=3).contains(&text.matches(['.', '?', '!']).count()),
            "{section}"
        );
        assert!(
            [
                "Tells ",
                "Gives ",
                "Finds ",
                "Estimates ",
                "Describes ",
                "Answers ",
                "Turns ",
                "Picks ",
            ]
            .iter()
            .any(|verb| text.starts_with(verb)),
            "{section}"
        );
        assert!(!text.chars().any(|c| c.is_ascii_digit()), "{section}");
        assert!(!text.contains(['`', '=', '*', '/', '<', '>']), "{section}");
    }
}

#[test]
fn completed_page_and_gate_step_are_connected() {
    // Given the completed second page, when inspected, then its names are distinct and the checker stays connected.
    let Some(root) = repository_root() else {
        return; // Gate parts and function pages are not part of the crate archive.
    };
    assert!(!root.join("tools/plain-words-todo/2.txt").exists());
    let page = std::fs::read_to_string(root.join("docs/pages/plain-words/part-2.md"))
        .expect("the completed second page exists");
    let headings: Vec<_> = page
        .lines()
        .filter_map(|line| line.strip_prefix("### "))
        .collect();
    let names: std::collections::BTreeSet<_> = headings.iter().copied().collect();
    assert_eq!(names.len(), 40);
    assert_eq!(names.len(), headings.len());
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
