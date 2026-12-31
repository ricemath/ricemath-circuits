This task checks the thirteen named Ada, Excel, and Go language gaps.
I will preserve the packet scope and use existing implementations and generated replay data.
I will add implementations or documented language names and regenerate the gap lists.
I will run focused checks; the launcher reserves the full gate for merge testing.
The existing omissions are record results that Ada and Go can represent; implementations are being added. Excel keeps two documented input-shape limits. The first mw-test invocation failed in its selection wrapper, so the focused Rust run uses --full.
- 2026-12-31T22:34:39Z launcher: no commit for 60 s; 228 s elapsed. Files changed so far: docs/language-coverage.md, docs/worker-notes/demand-c430b7f0dff042cca5a265f7081ba67b.md, excel/README.md, excel/functions.json, excel/src/generated.ts, go/README.md, go/whole_task.go, tests/language_last_functions.rs, tools/gen_excel.py.
Added all Ada and Go implementations and enabled Excel record rows through its generator. Ada's first build caught an array conversion and aggregate syntax; both are fixed. Replay coverage now uses generated whole_task.tsv outputs and wire Jacobians.
Go tests pass and Ada whole-task replay passes 2736 checks. Coverage regeneration reports all language gaps accounted for. Excel replay found its WASM binary absent; next I build that generated test dependency and rerun focused checks.
All 19 focused Rust checks pass, including Ada replay, builds and documentation. Go lint passes. Removed stale test exemptions for the newly implemented record functions, and made Ada uncertainty accumulation use the existing scaled hypotenuse helper.
Excel replay passes all five checks after building its WASM test dependency. Go, Ada and Excel lint pass. Final verification now reruns focused Rust/Ada, Excel replay, Go race tests, generator checks and the monotonic gap comparison against the assigned base.
