//! The development branch keeps `publish = false` in the package `ricemath-circuits`,
//! and the release notes hold no person's address and no home folder path.
//! The test reads the repository, so it is not in the crate package.

use std::fs;
use std::path::PathBuf;

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

#[test]
fn package_has_publish_false() {
    let text = fs::read_to_string(root().join("Cargo.toml")).expect("Cargo.toml");
    let package = text
        .split_once("[package]")
        .and_then(|(_, rest)| rest.split_once("\n[").map(|(head, _)| head))
        .expect("package table");
    assert!(
        package.lines().any(|line| line.trim() == "publish = false"),
        "package ricemath-circuits lacks publish = false"
    );
}

#[test]
fn release_notes_hold_no_person_address_or_home_path() {
    let text = fs::read_to_string(root().join("docs/release-0.1.0.md")).expect("release notes");
    for line in text.lines() {
        assert!(!line.contains("/home/"), "home folder path in: {line}");
        assert!(!line.contains("/Users/"), "home folder path in: {line}");
        for word in line.split_whitespace() {
            let word = word.trim_matches(|c: char| "`()<>,.;:\"'".contains(c));
            // An address is local@domain.tld with a letters-only top-level domain;
            // a package spec such as name@0.1.0 is not an address.
            if let Some(at) = word.find('@') {
                let (local, domain) = (&word[..at], &word[at + 1..]);
                let local_ok = !local.is_empty()
                    && local
                        .chars()
                        .all(|c| c.is_ascii_alphanumeric() || "._%+-".contains(c));
                let tld = domain.rsplit_once('.').map(|(_, tld)| tld).unwrap_or("");
                let address = local_ok
                    && domain.contains('.')
                    && tld.len() >= 2
                    && tld.chars().all(|c| c.is_ascii_alphabetic());
                assert!(!address, "e-mail address in: {line}");
            }
        }
    }
}
