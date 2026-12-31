//! The functions page keeps its reference text and adds a navigable reading layer.
use std::fs;
use std::path::Path;

fn page() -> Option<String> {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    // User packages omit repository documentation.
    if !root.join("docs").exists() {
        return None;
    }
    Some(fs::read_to_string(root.join("docs/pages/functions.md")).unwrap())
}

#[test]
fn reading_sections_and_function_connections() {
    // Given the page, when read, then each function entry has a heading and call relationships.
    let Some(text) = page() else { return };
    for heading in [
        "In plain words",
        "Words to know",
        "How the parts fit together",
    ] {
        assert!(text.contains(&format!("## {heading}\n")), "{heading}");
    }
    assert!(text.contains("\n### "), "missing function sections");
    for section in text.split("\n### ").skip(1) {
        assert!(section.contains("**How it fits:**"), "{section}");
        assert!(section.contains("](https://en.wikipedia.org/wiki/"));
        assert!(section.contains("](#"));
    }
    for entry in text.lines().filter(|line| line.starts_with("- `")) {
        for code in entry.split('`').skip(1).step_by(2) {
            if let Some((name, _)) = code.split_once('(') {
                if name.is_empty()
                    || !name.chars().all(|character| {
                        character.is_ascii_lowercase()
                            || character.is_ascii_digit()
                            || character == '_'
                    })
                {
                    continue;
                }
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
        assert_ne!(alt.trim(), "");
        let target = rest.split(')').next().unwrap();
        let path = Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("docs/pages")
            .join(target);
        let svg = fs::read_to_string(path).unwrap();
        assert!(
            target.starts_with("../images/")
                && Path::new(target)
                    .extension()
                    .is_some_and(|extension| extension.eq_ignore_ascii_case("svg"))
        );
        assert!(svg.len() <= 40 * 1024);
        assert!(svg.contains("<title") && svg.contains("<desc"));
        for forbidden in [
            "<script",
            "href=",
            "<!ENTITY",
            "<foreignObject",
            "@font-face",
        ] {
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
