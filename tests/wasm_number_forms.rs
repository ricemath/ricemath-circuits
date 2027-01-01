//! The JavaScript forms must cover the shared number-form list.
#[test]
fn javascript_forms_cover_the_number_form_list() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    // The crate archive has no language bindings or repository documentation.
    if !root.join("wasm").is_dir() && !root.join("docs").is_dir() {
        eprintln!("SKIP: JavaScript bindings are absent from the crate archive");
        return;
    }
    let declarations = std::fs::read_to_string(root.join("wasm/js/index.d.ts"))
        .expect("JavaScript declarations in the repository");
    let forms = std::fs::read_to_string(root.join("docs/number-forms.tsv"))
        .expect("number-form list in the repository");
    for row in forms.lines().skip(1) {
        let cells: Vec<_> = row.split('\t').collect();
        let Some(name) = cells.get(1) else { continue };
        let mut parts = name.split('_');
        let mut camel = parts.next().unwrap_or_default().to_string();
        for part in parts {
            let mut chars = part.chars();
            if let Some(first) = chars.next() {
                camel.extend(first.to_uppercase());
                camel.push_str(chars.as_str());
            }
        }
        for (column, suffix) in [(3, "F32"), (5, "Ratio"), (6, "I64")] {
            if cells.get(column).is_some_and(|value| *value != "-") {
                assert!(
                    declarations.contains(&format!("export function {camel}{suffix}(")),
                    "missing JavaScript form {camel}{suffix}"
                );
            }
        }
    }
}
