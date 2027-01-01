Will resolve the language coverage merge conflict while retaining valid exceptions.
Will fix Python number-form dispatch complexity and generated type hints at their sources.
Will run focused number-form tests and required lint checks; the merge system runs the full gate.
Split dispatch and argument marshalling; regenerated f32 hints without redundant int union members. Focused Node runner passes Python fixture and number-form checks; Rust mw-test adapter rejected its own --collect-only argument. Next reduce call complexity and run lints.
