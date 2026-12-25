//! Checks that README.md names the tested microcontroller target and does not claim tests run on it.

const README: &str = include_str!("../README.md");

#[test]
fn readme_names_the_tested_target_and_says_build_only() {
    assert!(README.contains("`no_std`"));
    assert!(README.contains("small processors without an operating system"));
    assert!(
        README.contains("tested build: ARM Cortex-M4F and M7, Rust target `thumbv7em-none-eabihf`")
    );
    assert!(!README.to_lowercase().contains("tests run on"));
    assert!(!README.to_lowercase().contains("tested on the processor"));
}
