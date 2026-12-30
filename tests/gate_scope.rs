//! The rules of `tools/gate_scope.py` hold for `tools/gate.sh`.

use std::path::Path;
use std::process::Command;

#[test]
fn gate_scope_self_test_passes() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("tools/gate_scope.py").is_file() {
        eprintln!("gate_scope: tools/gate_scope.py is not here (crate package); test passes");
        return;
    }
    let Ok(run) = Command::new("python3")
        .args(["-I", "tools/gate_scope.py", "--self-test"])
        .current_dir(root)
        .output()
    else {
        eprintln!("gate_scope: python3 is not here; test passes");
        return;
    };
    let out = String::from_utf8_lossy(&run.stdout);
    assert!(run.status.success(), "self-test failed: {out}");
}
