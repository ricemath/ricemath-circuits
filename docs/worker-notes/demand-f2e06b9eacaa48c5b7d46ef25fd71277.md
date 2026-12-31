I will inspect the repository rules and Perl distribution before changing packaging.
I will add isolated archive checks and loader coverage, then complete the CPAN metadata and workflow.
I will keep changes within the authorized paths and run focused tests and lint checks.
The full project gate is reserved for merge verification as instructed.
The initial Rust packaging test fails because Makefile.PL is absent. Added metadata, installer and loader search; next add isolated tests and the workflow.
Added the isolated archive step and loader tests for priority, missing libraries and platform filenames. The first mw-test command syntax was wrong; reran with the test file selector and am checking its result.
