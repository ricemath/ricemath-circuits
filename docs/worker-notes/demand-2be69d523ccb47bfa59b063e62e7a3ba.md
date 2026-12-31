Continue the C number forms implementation and resolve the retained review failures.
Read repository rules and required specifications before changing code.
Check the Fortran generator, packaged test helper, and user page footer failures.
Run focused tests through mw-test; leave the whole gate to merge testing as instructed.
Confirmed the retained Fortran fixes are present. Reproduced the footer layout fault by inspection and moved Number types before Technical notes; mw-test initially selected no Rust tests, so checking its focused-command interface next.
Moved the number-type section and recorded the layout fix in the existing changelog part. Focused Rust tests are running with mw-test --full; its configured command already supplies --offline. The C generator check found stale generated output, so regenerating and inspecting its differences next.
