//! The JavaScript forms must cover the shared number-form list.
#[test]
fn javascript_forms_cover_the_number_form_list() {
    let declarations = include_str!("../wasm/js/index.d.ts");
    for row in include_str!("../docs/number-forms.tsv").lines().skip(1) {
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
