//! C number forms deferred by other language packages keep their coverage and pages consistent.
use std::path::Path;

#[test]
fn kotlin_deferred_c_forms_have_page_reasons() {
    // Given deferred C forms, when Kotlin coverage reads its page, then each name has a reason.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("kotlin").is_dir() {
        return;
    }
    let page = std::fs::read_to_string(root.join("kotlin/README.md")).unwrap();
    let omissions = std::fs::read_to_string(root.join("kotlin/not-in-this-package.tsv")).unwrap();
    let header = std::fs::read_to_string(root.join("capi/include/ricemath_circuits.h")).unwrap();
    let mut count = 0;
    for row in omissions
        .lines()
        .filter(|line| !line.is_empty() && !line.starts_with('#'))
    {
        let (symbol, reason) = row.split_once('\t').unwrap();
        let name = symbol.strip_prefix("rm_circuits_").unwrap();
        assert!(
            header.contains(&format!("{symbol}(")),
            "stale omission: {symbol}"
        );
        assert!(
            page.contains(&format!("`{name}`")),
            "the page does not name {name}"
        );
        assert!(page.contains(reason), "the page does not explain {name}");
        count += 1;
    }
    assert!(count > 0, "the C number forms are deferred by Kotlin");
}

#[test]
fn php_deferred_c_forms_use_coverage_names() {
    // Given deferred C forms, when PHP reads its omissions, then the names match its header parser.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("php").is_dir() {
        return;
    }
    let omissions = std::fs::read_to_string(root.join("php/not-in-this-package.tsv")).unwrap();
    let header = std::fs::read_to_string(root.join("capi/include/ricemath_circuits.h")).unwrap();
    let names: std::collections::BTreeSet<_> = header
        .lines()
        .filter_map(|line| line.strip_prefix("int32_t rm_circuits_"))
        .filter_map(|line| line.split_once('(').map(|(name, _)| name))
        .collect();
    let mut omitted = std::collections::BTreeSet::new();
    for row in omissions
        .lines()
        .filter(|line| !line.is_empty() && !line.starts_with('#'))
    {
        let (name, reason) = row.split_once('\t').unwrap();
        assert!(
            names.contains(name),
            "PHP omission is not a bare header name: {name}"
        );
        assert!(!reason.is_empty(), "PHP omission needs a reason: {name}");
        assert!(omitted.insert(name), "duplicate PHP omission: {name}");
    }
    for name in &names {
        if ["_f32", "_ratio", "_i64"].iter().any(|suffix| {
            name.strip_suffix(suffix)
                .is_some_and(|base| names.contains(base))
        }) {
            assert!(omitted.contains(name), "PHP omission missing: {name}");
        }
    }
}

#[test]
fn php_coverage_accepts_deferred_c_forms() {
    // Given the extended C header, when PHP coverage runs, then deferred forms have valid reasons.
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("php").is_dir() {
        return;
    }
    let output = std::process::Command::new("php")
        .arg("php/tests/coverage_test.php")
        .current_dir(root)
        .output()
        .expect("run the PHP header coverage test");
    assert!(
        output.status.success(),
        "PHP coverage must accept deferred C number forms: {}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
