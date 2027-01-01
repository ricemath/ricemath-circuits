Will resolve the language coverage merge conflict while retaining valid exceptions.
Will fix Python number-form dispatch complexity and generated type hints at their sources.
Will run focused number-form tests and required lint checks; the merge system runs the full gate.
Split dispatch and argument marshalling; regenerated f32 hints without redundant int union members. Focused Node runner passes Python fixture and number-form checks; Rust mw-test adapter rejected its own --collect-only argument. Next reduce call complexity and run lints.

Complexity and annotation checks now pass, including call buffer preparation. Clippy, formatting, lint tables, language coverage and assistant checks pass. Expanding the focused Node runner to cover all three Python test modules before final review.
The separate assistant test discovery lacked the package import path under isolated Python. Use the existing language test discovery mode, which prepares that path and covers fixtures, assistant data and wheel loading together.
Finished: mw-test tests/python_number_forms.mjs passes in five seconds, covering all Python test modules. Generator freshness, mypy, Ruff (including C901/PYI041), lint tables, formatting, clippy, language coverage and assistant checks pass. Diff has no whitespace errors; coverage page has no conflict markers. Full gate is left to merge tests as instructed.
