//! The platform workflow that `release-ci.yml` calls tests the unpacked crate package on every system.
#![cfg(test)]

use std::fs;
use std::path::Path;

fn text(name: &str) -> String {
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../.github/workflows")
        .join(name);
    fs::read_to_string(&path).expect("workflow file is readable")
}

/// Text of one job: from its header line up to the next job header.
fn job(file: &str, name: &str) -> String {
    let header = format!("\n  {name}:\n");
    let start = file.find(&header).expect("job exists");
    let rest = file.get(start + header.len()..).expect("job has a body");
    let end = rest
        .lines()
        .skip(1)
        .scan(0_usize, |at, line| {
            let here = *at;
            *at += line.len() + 1;
            Some((here, line))
        })
        .find(|(_, line)| line.starts_with("  ") && !line.starts_with("   ") && line.ends_with(':'))
        .map_or(rest.len(), |(at, _)| at);
    rest.get(..end).expect("job text").to_string()
}

#[test]
fn release_ci_calls_the_platform_workflow() {
    let release = text("release-ci.yml");
    assert!(release.contains("uses: ./.github/workflows/platform-tests.yml"));
    assert!(release.contains("crate-name: ricemath-circuits"));
}

#[test]
fn each_job_tests_the_unpacked_package() {
    let file = text("platform-tests.yml");
    for name in ["native", "musl", "emulated"] {
        let body = job(&file, name);
        assert!(
            body.contains("cargo package --no-verify --allow-dirty"),
            "{name}: no package"
        );
        assert!(body.contains("tar -xzf"), "{name}: no unpack");
        assert!(body.contains("unpacked"), "{name}: no unpacked folder");
        assert!(
            body.contains("PATCH_CONFIG"),
            "{name}: no patch of the number crate"
        );
    }
    assert!(job(&file, "native").contains("cargo test --release"));
    assert!(job(&file, "musl").contains("cargo test --release"));
    assert!(job(&file, "emulated").contains("cross test --release"));
}

#[test]
fn native_and_alpine_check_for_one_crate_file() {
    let file = text("platform-tests.yml");
    for name in ["native", "musl", "emulated"] {
        assert!(
            job(&file, name).contains("expected exactly one .crate file"),
            "{name}: no check for one .crate file"
        );
    }
}

#[test]
fn windows_path_goes_through_cygpath() {
    let native = job(&text("platform-tests.yml"), "native");
    assert!(native.contains("cygpath -u"));
    assert!(native.contains("RUNNER_OS\" = Windows"));
}

#[test]
fn emulated_job_uses_the_cross_config_file() {
    let body = job(&text("platform-tests.yml"), "emulated");
    assert!(body.contains("CROSS_CONFIG=\"$GITHUB_WORKSPACE/.github/cross.toml\""));
    let config =
        fs::read_to_string(Path::new(env!("CARGO_MANIFEST_DIR")).join("../.github/cross.toml"))
            .expect("cross.toml exists");
    for target in [
        "i686-unknown-linux-gnu",
        "armv7-unknown-linux-gnueabihf",
        "s390x-unknown-linux-gnu",
        "riscv64gc-unknown-linux-gnu",
        "powerpc64le-unknown-linux-gnu",
    ] {
        assert!(config.contains(&format!("[target.{target}]")), "{target}");
        assert!(body.contains(target) || text("platform-tests.yml").contains(target));
    }
    for target in ["s390x-unknown-linux-gnu", "powerpc64le-unknown-linux-gnu"] {
        let table = config
            .split("[target.")
            .find(|t| t.starts_with(target))
            .expect("table");
        assert!(table.contains("runner = \"native\""), "{target}");
    }
}
