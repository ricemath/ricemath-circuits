I will resolve the language coverage merge conflict and inspect the existing Python number forms.
I will fix the reported typing, lint and duplicated dispatch issues in their generator and tests.
I will run focused Python tests and relevant lint checks without invoking the whole gate.
The existing coverage document has no conflict markers. Fixed protocol stubs, checked the dynamic import, and updated the generator to bind shared dispatch with functools.partial.
Focused Node behavior/replay tests and Rust coverage passed. Clippy, formatting, lint policy and assistant checks passed; fixed older Python narrowing and test-class naming findings exposed by broader lint runs.
Final checks passed: mw-test Node behavior/replay and Rust coverage, Pyright, mypy, Ruff, Refurb, Vulture, generator freshness, language coverage, assistant checks, cargo fmt, clippy and lint policy. The whole gate is reserved for merge tests.
