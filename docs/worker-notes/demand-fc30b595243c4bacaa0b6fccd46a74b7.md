Inspect the current lint exceptions and retained changes.
Correct avoidable exceptions without changing public behavior.
Update only writer-owned baseline and change-log parts.
Run focused checks through mw-test; leave the full gate to merge tests.
The graph index is empty; inspected the baseline directly. Remaining exceptions include avoidable indexing, unchecked test failures, and boundary documentation gaps.
Added a failing Rust regression check. Removed broad attributes for diagnosis; Clippy now identifies the concrete fixes. Array patterns replace LED/timer indexing without changing arithmetic.
Core color indexing is corrected; timer arithmetic uses array destructuring. Kept the shared callback reference exception with a specific type-contract reason. Running Clippy to expose boundary and example issues.
Focused color and timer fixture tests are running. C interface now has export safety contracts and documented fields; pointer writes each use one unsafe operation.
- 2026-12-31T14:15:00Z launcher: no commit for 60 s; 304 s elapsed. Files changed so far: capi/src/lib.rs, capi/tests/fixtures.rs, docs/worker-notes/demand-fc30b595243c4bacaa0b6fccd46a74b7.md, examples/guide_uncertainty.rs, examples/guide_warnings.rs, examples/pages_demo.rs, examples/validation_report.rs, excel-xll/src/lib.rs, excel-xll/src/table.rs, excel-xll/tests/fixtures.rs, src/color.rs, src/led_timer.rs.
C fixture dispatch now uses one typed case table instead of three long matches. Test-only helpers use the existing test lint policy. Color and timer tests passed (21 tests).
C fixture tests passed (5), Excel fixture tests passed (8), baseline checker reports four exceptions. C header generation is unchanged. Resolving final Clippy findings in examples.
The base diff includes retained core refactors and earlier baseline changes. Preserve those refactors; restore the protected baseline frame from the declared base and keep current counts in writer parts.
Eleven focused Rust integration targets passed, including numerical properties and lint baseline checks. Clippy requires splitting the invalid-input C test after unsafe operations were separated; no exception will be added.
Number-form regeneration was attempted as required but added previously absent public forms, violating API scope; reverted those new files and links. Existing public forms and signatures remain unchanged. Added report tests using generated fixture rows, including their trailing derivative columns.
Finished: workspace Clippy passes with warnings denied; C fixtures (7), Excel fixtures (8), report tests (2), lint regression and numerical/guide integration tests pass. Baseline and exact-number checks pass; C header unchanged. Four required exceptions remain with specific reasons. The full gate is reserved for merge tests and was not run.
