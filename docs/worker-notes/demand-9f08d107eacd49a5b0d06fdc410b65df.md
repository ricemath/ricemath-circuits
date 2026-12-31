Continue the existing C number forms implementation without changing its plan.
Read the repository contracts and inspect the Fortran generator failure caused by float declarations.
Add a focused regression test, repair affected binding generation, and run available focused checks.
Full gate execution is reserved for merge tests by this work packet.
Regression test added for the Fortran generator and declaration coverage; comparing the existing language deferral policy before the fix.
Reproduced KeyError: float in the new Rust regression test, then deferred only added forms with a matching plain C function; legacy ratio names remain covered.
Focused Rust regression now passes (2 tests); Fortran --check is current with no generated changes. mw-test cannot run Cargo here because it injects --collect-only; using explicit Cargo test targets.
C tests passed: 560 generated examples/edge cases, 4 number-form regressions, 6 fixture checks; Rust index and API-name tests also passed. Gate-configured Ruff and lint baseline passed; additional strict Ruff reports legacy findings in the old generator.
Workspace Clippy with -D warnings, cargo fmt, lint standard v1, and gate-configured Ruff all passed. Added the Fortran compatibility fix to the task changelog part; checking all affected generators before completion.
Completion: fixed and tested the retained Fortran generator failure; all focused C, Rust, binding generator, formatting and gate lint checks passed. Full gate and language coverage execution remain reserved for merge tests; no publication or git writes performed.
Final verification: Fortran generator --check and configured Ruff remain clean after the documentation clarification; 578 focused Rust tests passed in total. Work is complete; full gate is for merge tests.
