I will inspect the six named functions and existing uncertainty forms before changing code.
I will preserve plain results and document exclusions where uncertainty has no useful meaning.
I will add focused Rust tests for any new behavior and use the repository's focused test runner.
The full gate is reserved for merge checks by the task instructions.
The four selectors return discrete part choices; tolerance already constructs Measured. Identity needs an analytic form; the protected specification forbids the supplied finite-difference helper. Added the initial failing focused test.
Focused uncertainty tests pass (3 tests, under a second of execution). The first runner invocation duplicated its built-in offline flag; corrected to the configured command. Root identity is now included in the number-form index, and generated exact identity exposes an unused-result warning to fix in the generator.
The generator regression first failed on the unused must-use result, then passed after the generator fix. Focused tests for the named modules, plain API bits and shared measured types pass. Lint tables and Python lint pass; checking Rust lint and C export coverage next.
Rust clippy, exact-number checks, bibliography and complete number-form checks pass. The C export coverage test and both identity documentation examples pass. The full gate remains reserved for merge checks; reviewing documentation placement and the final diff.
Complete: all six names have a tested form or a documented reason. Final focused tests, generated identity unit test, documentation examples, user-page checks, C coverage, formatting, lint, bibliography and number-form checks pass; no plain result or fixture changed. The full gate was not run, as required, and remains a merge check.
