Read repository rules and resolve the retained merge conflicts without changing the task plan.
Preserve existing batch behavior and repair generated binding or coverage drift found by focused checks.
Run focused tests through mw-test; the full gate is reserved for merge testing by the run instructions.
Resolved conflict markers while preserving batch exclusions and C number-form exports; generation exposed batch rows incorrectly treated as scalar C exports. Excel page regenerated; focused tests started.
A failing Rust regression confirmed C generation rejected batch rows with no alternate number forms. Fixed selection before scalar lookup and documented all six C batch exceptions. mw-test adds pytest-only flags to Cargo; focused Cargo commands are used after that wrapper failure.
Focused checks pass: Rust batch 8, Ada coverage 5, plain words 5, C coverage 3, Fortran/Python coverage 3, C batch 7, C number forms 4, generated C examples 564, and Python batch 1. Generators and lint checks pass; WebAssembly build/replay is next.
WebAssembly release build passed. Number-form index, public API names, user pages and native/WebAssembly bit checks passed. Excel batch exclusions now explain the caller-buffer requirement in plain words; Node replay and batch checks are running.
Node WebAssembly batch checks and all 7 replay checks passed, including 576 bit comparisons; Excel replay passed all 5 checks. Tightened C generator selection to verify batch declarations before omitting alternate forms, retaining export validation. Final focused regression and lint recheck are running.
