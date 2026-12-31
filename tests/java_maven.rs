//! Maven packaging contracts; repository files are absent from an unpacked crate.
use std::fs;
use std::path::PathBuf;
use std::process::Command;

fn root() -> Option<PathBuf> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    if !root.join("java").is_dir() {
        eprintln!("SKIP: Java package is absent from the crate archive");
        return None;
    }
    Some(root)
}

#[test]
fn maven_package_and_workflow_exist() {
    let Some(root) = root() else { return };
    let pom = fs::read_to_string(root.join("java/pom.xml")).expect("Java POM");
    for required in [
        "<groupId>com.ricemath</groupId>",
        "<artifactId>ricemath-circuits</artifactId>",
        "maven-source-plugin",
        "maven-javadoc-plugin",
        "LICENSE-MIT",
        "LICENSE-APACHE",
    ] {
        assert!(pom.contains(required), "POM lacks {required}");
    }
    assert!(!pom.contains("<dependency>"));
    let workflow =
        fs::read_to_string(root.join(".github/workflows/maven.yml")).expect("Maven workflow");
    for platform in [
        "linux-x86_64",
        "linux-aarch64",
        "macos-x86_64",
        "macos-aarch64",
        "windows-x86_64",
    ] {
        assert!(workflow.contains(platform), "workflow lacks {platform}");
    }
    assert!(workflow.contains("needs: [assemble, replay]"));
    assert!(
        workflow.contains("github.event_name == 'push' && startsWith(github.ref, 'refs/tags/v')")
    );
}

#[test]
fn gate_rejects_a_different_pom_version() {
    let Some(root) = root() else { return };
    let check = root.join("tools/check_java_version.py");
    assert!(check.is_file(), "Java gate version checker missing");
    let dir = std::env::temp_dir().join(format!("circuits-pom-{}", std::process::id()));
    fs::create_dir_all(&dir).expect("test directory");
    let pom = fs::read_to_string(root.join("java/pom.xml")).expect("POM");
    let cargo = fs::read_to_string(root.join("Cargo.toml")).expect("Cargo manifest");
    let version = cargo
        .lines()
        .find_map(|l| {
            l.strip_prefix("version = \"")
                .and_then(|s| s.strip_suffix('"'))
        })
        .expect("Cargo version");
    let bad = dir.join("pom.xml");
    fs::write(
        &bad,
        pom.replace(
            &format!("<version>{version}</version>"),
            "<version>different</version>",
        ),
    )
    .expect("changed POM");
    let run = |path: &std::path::Path| {
        Command::new("python3")
            .arg("-I")
            .arg(&check)
            .arg(root.join("Cargo.toml"))
            .arg(path)
            .output()
            .expect("version check")
    };
    assert!(run(&root.join("java/pom.xml")).status.success());
    let wrong = run(&bad);
    assert!(!wrong.status.success(), "version drift must fail");
    assert!(String::from_utf8_lossy(&wrong.stderr).contains("POM/Cargo version mismatch"));
    let commented = dir.join("commented.xml");
    fs::write(
        &commented,
        pom.replace(
            &format!("<version>{version}</version>"),
            &format!("<!-- <version>{version}</version> -->\n<version>different</version>"),
        ),
    )
    .expect("commented POM version");
    assert!(
        !run(&commented).status.success(),
        "comments cannot hide drift"
    );
    let declared = dir.join("declared.xml");
    fs::write(
        &declared,
        pom.replace("<project ", "<!DOCTYPE project []>\n<project "),
    )
    .expect("POM with DTD");
    let declaration = run(&declared);
    assert!(!declaration.status.success(), "DTD must fail");
    assert!(String::from_utf8_lossy(&declaration.stderr).contains("must not declare a DTD"));
    fs::create_dir_all(dir.join("java")).expect("test Java directory");
    fs::create_dir_all(dir.join("tools")).expect("test tools directory");
    fs::copy(&bad, dir.join("java/pom.xml")).expect("mismatched gate POM");
    fs::copy(&check, dir.join("tools/check_java_version.py")).expect("gate checker");
    fs::copy(root.join("Cargo.toml"), dir.join("Cargo.toml")).expect("gate manifest");
    let gate = Command::new("sh")
        .arg(root.join("tools/gate.d/58-java-maven.sh"))
        .current_dir(&dir)
        .output()
        .expect("Java gate part");
    assert!(!gate.status.success(), "gate must reject version drift");
    assert!(String::from_utf8_lossy(&gate.stderr).contains("POM/Cargo version mismatch"));
    fs::remove_dir_all(dir).expect("remove test directory");
}
