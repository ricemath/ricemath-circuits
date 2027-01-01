Continue the existing batch calls and benchmark page without changing the work packet.
Read the repository rules and inspect the retained WebAssembly failure and acceptance tests.
Fix demonstrated defects through their generators, then run focused checks with mw-test.
Leave whole-gate validation to the merge checks, as required by this run.
Focused batch and Python tests started; the combined invocation needed explicit package selection. WebAssembly output_signature retains number-form suffixes, so three-result network transforms are described as scalar outputs; next add a regression and repair generator metadata.
The new Rust regression failed on deltaToWyeRatio: its descriptor reserved one double for three C outputs. Strip number-form suffixes when classifying outputs and regenerate the JavaScript package. mw-test requires --full to disable Python-only affected-test selection; focused invocations now use it.
