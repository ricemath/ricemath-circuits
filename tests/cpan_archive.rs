//! The CPAN distribution contains its installer and an isolated archive gate.
use std::fs;
use std::path::Path;

#[test]
fn cpan_archive_has_installer_manifest_and_isolated_gate() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("perl").is_dir() {
        eprintln!("SKIP: Perl distribution is absent from the crate package");
        return;
    }
    for name in ["Makefile.PL", "MANIFEST", "Changes", "LICENSE", "README.md"] {
        assert!(root.join("perl").join(name).is_file(), "missing {name}");
    }
    let step = fs::read_to_string(root.join("tools/gate.d/56-cpan-archive.sh"))
        .expect("CPAN archive gate step");
    assert!(step.contains("tools/test_cpan_archive.sh"));
}

#[test]
fn cpan_workflow_keeps_publication_behind_test_and_tag_checks() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join(".github").is_dir() {
        eprintln!("SKIP: workflows are absent from the crate package");
        return;
    }
    let workflow =
        fs::read_to_string(root.join(".github/workflows/cpan.yml")).expect("CPAN workflow");
    let (test, publish) = workflow.split_once("\n  publish:\n").expect("publish job");
    assert!(test.contains("make distcheck"));
    assert!(test.contains("make dist"));
    assert!(test.contains("RICEMATH_CIRCUITS_LIB="));
    assert!(!test.contains("PAUSE_PASSWORD"));
    for required in [
        "needs: test",
        "github.event_name == 'push'",
        "refs/tags/v",
        "refs/tags/perl-v",
        "environment: cpan",
        "Verify tag version",
        "Skip an existing MetaCPAN release",
        "if: steps.metacpan.outputs.exists != 'true'",
    ] {
        assert!(publish.contains(required), "publish job lacks {required}");
    }
}

#[test]
fn cpan_tag_verification_rejects_wrong_missing_and_multiple_archives() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join(".github").is_dir() {
        eprintln!("SKIP: workflows are absent from the crate package");
        return;
    }
    let workflow =
        fs::read_to_string(root.join(".github/workflows/cpan.yml")).expect("CPAN workflow");
    let start = workflow
        .find("      - name: Verify tag version")
        .expect("version step");
    let step = workflow[start..]
        .split("      - name: Skip")
        .next()
        .expect("step");
    let script: String = step
        .split_once("        run: |\n")
        .expect("script")
        .1
        .lines()
        .fold(String::new(), |mut text, line| {
            text.push_str(line.trim_start());
            text.push('\n');
            text
        });
    let dir = std::env::temp_dir().join(format!("cpan-version-{}", std::process::id()));
    let run = |files: &[&str], tag: &str| {
        if dir.exists() {
            fs::remove_dir_all(&dir).expect("remove own previous test tree");
        }
        fs::create_dir_all(dir.join("dist")).expect("dist folder");
        for file in files {
            fs::write(dir.join("dist").join(file), b"").expect("archive placeholder");
        }
        std::process::Command::new("bash")
            .args(["-eu", "-c", &script])
            .env("GITHUB_REF_NAME", tag)
            .current_dir(&dir)
            .status()
            .expect("bash")
            .success()
    };
    for tag in ["v0.1.0", "perl-v0.1.0"] {
        assert!(run(&["Math-RiceMath-Circuits-0.1.0.tar.gz"], tag));
    }
    assert!(!run(&["Math-RiceMath-Circuits-0.2.0.tar.gz"], "v0.1.0"));
    assert!(!run(&[], "v0.1.0"));
    assert!(!run(
        &[
            "Math-RiceMath-Circuits-0.1.0.tar.gz",
            "Math-RiceMath-Circuits-0.2.0.tar.gz"
        ],
        "v0.1.0"
    ));
    fs::remove_dir_all(dir).expect("remove own test tree");
}
