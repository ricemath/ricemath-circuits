//! The two e-series functions of `whole_task` carry a reason, not `to do`, in the number-forms list.
#![cfg(test)]

#[test]
fn no_to_do_mark_for_task_functions() {
    let root = std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let dir = root.join("docs/number-forms");
    if !dir.is_dir() {
        eprintln!("docs/number-forms/ is absent: skipped");
        return;
    }
    let funcs = [
        ("whole_task", "divider_from_e_series"),
        ("whole_task", "led_resistor_from_e_series"),
    ];
    for (module, name) in funcs {
        let text = std::fs::read_to_string(dir.join(format!("{module}.tsv"))).unwrap();
        let line = text
            .lines()
            .find(|l| l.split('\t').next() == Some(name))
            .unwrap_or_else(|| panic!("{module}::{name}: line is absent"));
        let reason = line.split('\t').nth(8).unwrap_or("");
        assert!(
            !reason.contains("to do"),
            "{module}::{name}: reason has `to do`"
        );
    }
}
