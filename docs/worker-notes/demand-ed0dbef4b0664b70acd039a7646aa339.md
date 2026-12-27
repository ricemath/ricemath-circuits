Plan: find repo-only tests, exclude from include, add gate package step, update release-ci.yml, test, changelog.
moved color spec test, edited Cargo include; next: gate step + yml
- 2026-12-27T22:15:49Z launcher: no commit for 60 s; 182 s elapsed. Files changed so far: .github/cross.toml, .github/workflows/platform-tests.yml, Cargo.toml, capi/tests/package_workflow.rs, docs/worker-notes/demand-ed0dbef4b0664b70acd039a7646aa339.md, tests/color_spec_table.rs, tests/color_wire.rs, tools/gate.sh.
gate step ok, yml done, running tests
Test files left out of the package (still run by tools/gate.sh through cargo test --workspace; no longer run on platforms): tests/ada_port_library.rs, ada_port_page.rs, ada_port_replay.rs, check_exact.rs, color_spec_table.rs (moved out of color_wire.rs), examples_pages.rs, guide_uncertainty.rs, lint_standard.rs, user_pages.rs, workflows.rs, tests/bibliography/, tests/tool_present/.
Done: full tools/gate.sh not run (needs many tools); package step, clippy, fmt, aarch64 check, new tests pass.
