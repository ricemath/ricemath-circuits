Plan: fix variance sum in src/propagate.rs via private helper (scaled fallback), add tests, check go/ada copies, changelog.
turn4: fixing src/propagate.rs std_dev with sum_plain/sum_scaled helpers; Go uncertain.go stdDev has same sum
turn5: src/propagate.rs rewritten; next: cargo test --lib propagate, then Go stdDev
turn7: Rust+Go fixed, tests pass; next changelog, commit
- Ada: no variance sum exists in ada/ (checked); Go stdDev corrected with go/uncertain_overflow_test.go.
