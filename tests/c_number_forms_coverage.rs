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
