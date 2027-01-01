//! The JavaScript forms must cover the shared number-form list.
fn repository_files_available(root: &std::path::Path) -> bool {
    if root.join("tools").is_dir() {
        return true;
    }
    assert!(
        root.join("Cargo.toml.orig").is_file(),
        "repository tools are missing outside an unpacked crate archive"
    );
    false
}

#[test]
fn archive_with_benchmark_docs_needs_no_javascript_bindings() {
    // Given packaged benchmark docs, when classified, then the archive needs no JavaScript bindings.
    let root = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("wasm-forms-archive");
    std::fs::create_dir_all(root.join("docs")).expect("the archive docs folder exists");
    std::fs::write(root.join("Cargo.toml.orig"), "").expect("the archive marker exists");
    assert!(!repository_files_available(&root));
    let checkout = root.join("checkout");
    std::fs::create_dir_all(checkout.join("tools")).expect("the checkout tools exist");
    assert!(repository_files_available(&checkout));
}

#[test]
#[should_panic(expected = "repository tools are missing outside an unpacked crate archive")]
fn missing_checkout_tools_are_an_error() {
    // Given missing checkout tools, when classified, then the coverage check cannot silently skip.
    let root = std::path::Path::new(env!("CARGO_TARGET_TMPDIR")).join("wasm-forms-missing-tools");
    std::fs::create_dir_all(&root).expect("the missing-tools test folder exists");
    repository_files_available(&root);
}

#[test]
fn javascript_forms_cover_the_number_form_list() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    // The crate archive has benchmark documentation, but no language bindings.
    if !repository_files_available(root) {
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

#[test]
fn network_transform_number_forms_keep_three_output_slots() {
    // Given network number forms, when marshalled, then their output buffers retain all three values.
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    if !repository_files_available(root) {
        return;
    }
    let output = std::process::Command::new("node")
        .args([
            "--input-type=module",
            "-e",
            r#"import assert from 'node:assert/strict';
import { signatures } from './wasm/js/signatures.js';
for (const base of ['deltaToWye', 'wyeToDelta']) {
    for (const suffix of ['F32', 'Ratio', 'I64']) {
        assert.deepEqual(signatures[base + suffix].outs, signatures[base].outs,
            base + suffix + ' must reserve three output slots');
    }
}"#,
        ])
        .current_dir(root)
        .output()
        .expect("Node checks the generated output descriptors");
    assert!(
        output.status.success(),
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
}
