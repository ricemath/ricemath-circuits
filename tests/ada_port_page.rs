//! The user page ada/README.md and the Ada step of tools/gate.sh.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;
#[path = "tool_present/mod.rs"]
mod tool_present;
use tool_present::tool_present;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

fn page() -> String {
    fs::read_to_string(root().join("ada/README.md")).unwrap()
}

fn block(text: &str, fence: &str) -> String {
    let start = text.find(&format!("```{fence}\n")).expect("block") + fence.len() + 4;
    let end = start + text[start..].find("```").unwrap();
    text[start..end].to_string()
}

#[test]
fn page_has_all_sections() {
    let text = page();
    for h in [
        "## What the library does",
        "## Install",
        "## Example",
        "## Errors",
        "## Functions",
        "## Release notes",
    ] {
        assert!(text.lines().any(|l| l == h), "missing heading {h}");
    }
}

#[test]
fn each_function_documented() {
    let spec = fs::read_to_string(root().join("ada/src/ricemath_circuits.ads")).unwrap();
    let text = page();
    let flat = spec.split_whitespace().collect::<Vec<_>>().join(" ");
    let mut count = 0;
    for part in flat.split("function ").skip(1) {
        let name = part.split([' ', '(']).next().unwrap();
        let line = text
            .lines()
            .find(|l| l.starts_with(&format!("- `{name} (")))
            .unwrap_or_else(|| panic!("{name} is not on the page"));
        let after = line.split("`: ").nth(1).unwrap_or("");
        assert!(after.contains(';'), "{name}: inputs and result needed");
        count += 1;
    }
    assert!(count > 50);
}

#[test]
fn example_output_is_true() {
    if !tool_present("gnatmake", "-v") {
        return;
    }
    let text = page();
    let dir = std::env::temp_dir().join(format!("ada_page_{}", std::process::id()));
    fs::create_dir_all(&dir).unwrap();
    fs::write(dir.join("demo.adb"), block(&text, "ada")).unwrap();
    let src = root().join("ada/src");
    let built = Command::new("gnatmake")
        .current_dir(&dir)
        .args(["-q", "-gnat2022", "-gnatwa", "-gnatwe"])
        .arg(format!("-I{}", src.display()))
        .arg("demo.adb")
        .output()
        .expect("gnatmake is not installed");
    assert!(
        built.status.success(),
        "{}",
        String::from_utf8_lossy(&built.stderr)
    );
    let run = Command::new(dir.join("demo")).output().unwrap();
    assert_eq!(String::from_utf8_lossy(&run.stdout), block(&text, "text"));
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn user_text_only() {
    let text = page().to_lowercase();
    for word in ["gate", "task", "plan", "worker"] {
        let found = text
            .split(|c: char| !c.is_alphanumeric())
            .any(|w| w == word || w == format!("{word}s"));
        assert!(!found, "page mentions {word}");
    }
}

#[cfg(unix)]
#[test]
fn missing_tool_stops_the_gate() {
    let out = Command::new("/bin/sh")
        .arg(root().join("tools/gate.sh"))
        .env("PATH", "/nonexistent")
        .output()
        .unwrap();
    let err = String::from_utf8_lossy(&out.stderr);
    assert!(!out.status.success());
    assert!(err.contains("gprbuild"), "{err}");
    assert!(!String::from_utf8_lossy(&out.stdout).contains("GATE GREEN"));
}
