//! The functions page keeps its reference text and adds a navigable reading layer.
use std::fs;
use std::path::Path;
use std::process::Command;

fn page() -> Option<String> {
    fs::read_to_string(Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/pages/functions.md")).ok()
}

#[test]
fn reading_sections_and_function_connections() {
    // Given the page, when read, then each function entry has a heading and call relationships.
    let Some(text) = page() else { return };
    for heading in ["In plain words", "Words to know", "How the parts fit together"] {
        assert!(text.contains(&format!("## {heading}\n")), "{heading}");
    }
    for section in text.split("\n### ").skip(1) {
        assert!(section.contains("**How it fits:**"), "{section}");
        assert!(section.contains("](https://en.wikipedia.org/wiki/"));
        assert!(section.contains("](#"));
    }
    for entry in text.lines().filter(|line| line.starts_with("- `")) {
        for code in entry.split('`').skip(1).step_by(2) {
            if let Some((name, _)) = code.split_once('(') {
                assert!(
                    text.contains(&format!("### `{name}`\n"))
                        || text.contains(&format!("<a id=\"{name}\"></a>")),
                    "missing function target: {name}"
                );
            }
        }
    }
    for link in text.split("](#").skip(1) {
        let target = link.split(')').next().unwrap();
        assert!(
            text.contains(&format!("### `{target}`\n"))
                || text.contains(&format!("<a id=\"{target}\"></a>")),
            "broken function link: {target}"
        );
    }
}

#[test]
fn drawing_is_linked_accessible_and_self_contained() {
    // Given the page, when its drawing is read, then it has alternative text and safe SVG content.
    let Some(text) = page() else { return };
    let mut drawings = 0;
    for image in text.split("![").skip(1) {
        let (alt, rest) = image.split_once("](").unwrap();
        assert!(!alt.trim().is_empty());
        let target = rest.split(')').next().unwrap();
        let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/pages").join(target);
        let svg = fs::read_to_string(path).unwrap();
        assert!(target.starts_with("../images/") && target.ends_with(".svg"));
        assert!(svg.len() <= 40 * 1024);
        assert!(svg.contains("<title>") && svg.contains("<desc>"));
        for forbidden in ["<script", "href=", "<!ENTITY", "<foreignObject", "@font-face"] {
            assert!(!svg.contains(forbidden), "{forbidden}");
        }
        for token in svg.split_whitespace() {
            if let Some((attribute, _)) = token.split_once('=') {
                assert!(!attribute.to_ascii_lowercase().starts_with("on"));
            }
        }
        drawings += 1;
    }
    assert!((1..=4).contains(&drawings));
}

#[test]
fn original_reference_lines_remain_in_order() {
    // Given the task base, when compared with the page, then every original reference line stays intact.
    let Some(text) = page() else { return };
    let output = Command::new("git")
        .args(["cat-file", "blob", "72b4cca15c2c51177b9215a351b152a27de1d380:docs/pages/functions.md"])
        .current_dir(env!("CARGO_MANIFEST_DIR"))
        .output()
        .unwrap();
    assert!(output.status.success());
    let base = String::from_utf8(output.stdout).unwrap();
    let mut remaining = text.lines();
    for original in base.lines().filter(|line| !line.is_empty()) {
        assert!(remaining.any(|line| line == original), "changed reference line: {original}");
    }
}
