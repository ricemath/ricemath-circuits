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
