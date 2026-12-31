Continue the C number forms implementation and resolve the retained review failures.
Read repository rules and required specifications before changing code.
Check the Fortran generator, packaged test helper, and user page footer failures.
Run focused tests through mw-test; leave the whole gate to merge testing as instructed.
Confirmed the retained Fortran fixes are present. Reproduced the footer layout fault by inspection and moved Number types before Technical notes; mw-test initially selected no Rust tests, so checking its focused-command interface next.
Moved the number-type section and recorded the layout fix in the existing changelog part. Focused Rust tests are running with mw-test --full; its configured command already supplies --offline. The C generator check found stale generated output, so regenerating and inspecting its differences next.
The page test exposed the same footer error in the generated MATLAB page; fixed its generator and regenerated the page. C generation added the index's missing identity forms and their generated examples. Added those names to existing Kotlin/PHP/Swift omission tables and regenerated PHP declarations. Running focused tests again after generation has finished.
Focused page and Fortran checks pass. C tests pass: 564 generated form checks plus all four boundary/coverage regressions and the fixture target. Generator checks, formatting, lint-standard checks and targeted ruff pass; workspace clippy is running. Full gate and cross-language coverage remain reserved for merge tests by the final run instruction.
