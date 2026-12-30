//! The C release workflow builds Windows on ARM and the x86-64 level archives.

use std::fs;

fn workflow() -> String {
    fs::read_to_string(concat!(
        env!("CARGO_MANIFEST_DIR"),
        "/../.github/workflows/c-release.yml"
    ))
    .unwrap_or_default()
}

fn entries(text: &str) -> Vec<String> {
    let matrix = text.split("        include:\n").nth(1).unwrap_or("");
    let matrix = matrix.split("    runs-on:").next().unwrap_or("");
    matrix
        .split("          - target: ")
        .skip(1)
        .map(str::to_owned)
        .collect()
}

#[test]
fn matrix_has_arm_windows_and_levels() {
    let text = workflow();
    let list = entries(&text);
    assert_eq!(list.len(), 10, "matrix entries");
    assert!(
        list.iter()
            .any(|e| e.starts_with("aarch64-pc-windows-msvc\n")
                && e.contains("os: windows-11-arm")
                && e.contains("shared: dll")
                && e.contains("static: lib")
                && e.contains("level: baseline"))
    );
    assert_eq!(
        list.iter()
            .filter(|e| e.contains("level: baseline"))
            .count(),
        6
    );
    for target in ["x86_64-unknown-linux-gnu", "x86_64-pc-windows-msvc"] {
        for level in ["x86-64-v3", "x86-64-v4"] {
            let hit = list
                .iter()
                .filter(|e| {
                    e.starts_with(&format!("{target}\n"))
                        && e.contains(&format!("level: {level}\n"))
                })
                .count();
            assert_eq!(hit, 1, "{target} {level}");
        }
    }
}

#[test]
fn rustflags_never_use_native_and_turn_fma_off() {
    let text = workflow();
    assert!(!text.contains("target-cpu=native"));
    let list = entries(&text);
    for e in list.iter().filter(|e| !e.contains("level: baseline")) {
        let level = if e.contains("level: x86-64-v3") {
            "x86-64-v3"
        } else {
            "x86-64-v4"
        };
        let want = format!("rustflags: \"-C target-cpu={level} -C target-feature=-fma\"");
        assert!(e.contains(&want), "missing {want}");
    }
    assert_eq!(list.iter().filter(|e| e.contains("rustflags")).count(), 4);
}

#[test]
fn archive_names_count_and_steps() {
    let text = workflow();
    assert!(text.contains("package=\"${package}-${LEVEL}\""));
    assert!(text.contains("-eq 10"));
    assert!(text.contains("-arch=$($env:VS_ARCH)"));
    assert!(text.contains("'arm64'"));
    assert!(text.contains("Replay the fixtures"));
    assert!(text.contains("--test fixtures"));
    assert!(text.contains("built but not run"));
    assert!(text.contains("mkdir -p dist"));
}
