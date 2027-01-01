Read repository rules and resolve the retained merge conflicts without changing the task plan.
Preserve existing batch behavior and repair generated binding or coverage drift found by focused checks.
Run focused tests through mw-test; the full gate is reserved for merge testing by the run instructions.
Resolved conflict markers while preserving batch exclusions and C number-form exports; generation exposed batch rows incorrectly treated as scalar C exports. Excel page regenerated; focused tests started.
A failing Rust regression confirmed C generation rejected batch rows with no alternate number forms. Fixed selection before scalar lookup and documented all six C batch exceptions. mw-test adds pytest-only flags to Cargo; focused Cargo commands are used after that wrapper failure.
