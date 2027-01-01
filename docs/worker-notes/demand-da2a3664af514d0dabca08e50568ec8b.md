I will preserve the existing language implementations and resolve the coverage table merge.
I will fix repository-only tests so the unpacked crate can run without language folders or tools.
I will run focused tests and generator checks; the whole gate is reserved for merge tests.
Resolved the coverage conflict and added package guards to both repository-only tests. The focused mw-test file selector failed because it passes pytest options to Cargo; trying its command form.
Language coverage and page checks pass, and the main gate generator checks report current output. Continuing with focused Rust, Ada, Go and Excel replay checks and a package-shaped regression run.
