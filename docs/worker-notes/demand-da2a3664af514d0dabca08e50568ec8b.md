I will preserve the existing language implementations and resolve the coverage table merge.
I will fix repository-only tests so the unpacked crate can run without language folders or tools.
I will run focused tests and generator checks; the whole gate is reserved for merge tests.
Resolved the coverage conflict and added package guards to both repository-only tests. The focused mw-test file selector failed because it passes pytest options to Cargo; trying its command form.
Language coverage and page checks pass, and the main gate generator checks report current output. Continuing with focused Rust, Ada, Go and Excel replay checks and a package-shaped regression run.
All generator checks passed, including Kotlin, PHP, Swift and number forms. Direct focused tests are running because mw-test injects pytest-only options into the configured Cargo command. Testing the coverage checks with an empty package root verifies the omitted-folder behavior.
Focused Rust/Ada tests: 20 passed. Go whole-circuit tests passed with the race detector. Excel replay: 5 checks passed after building its required WebAssembly artifact. Both coverage tests passed against a package-shaped root without repository folders.
