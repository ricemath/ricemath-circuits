Plan: pin libm =0.2.16; write tests/plain_api.rs, edge_inputs.rs, properties.rs, api_names.rs adapted to circuits API; fix faults found. Wed Dec 30 08:39:47 PM UTC 2026
edge_inputs written, passes with no faults; libm pinned. next plain_api, properties, api_names
- 2026-12-30T20:43:12Z launcher: no commit for 60 s; 212 s elapsed. Files changed so far: Cargo.toml, docs/worker-notes/demand-cd6ac76de5de4c92bd0b47b2bf98e630.md, tests/data/plain_api.tsv, tests/edge_inputs.rs, tests/plain_api.rs, tests/properties.rs.
- 2026-12-30T20:44:13Z launcher: no commit for 60 s; 272 s elapsed. Files changed so far: Cargo.toml, docs/worker-notes/demand-cd6ac76de5de4c92bd0b47b2bf98e630.md, tests/data/plain_api.tsv, tests/edge_inputs.rs, tests/plain_api.rs, tests/properties.rs.
properties pass; next api_names + gaps tsv + changelog + gate run
gate rerun after cleaning package-test target
- 2026-12-30T20:50:15Z launcher: no commit for 60 s; 634 s elapsed. Files changed so far: CHANGELOG.d/60-exact-libm-edge-property-and-pin-tests.md, Cargo.toml, docs/validation-gaps.tsv, docs/worker-notes/demand-cd6ac76de5de4c92bd0b47b2bf98e630.md, tests/api_names.rs, tests/data/plain_api.tsv, tests/edge_inputs.rs, tests/plain_api.rs, tests/properties.rs.
- 2026-12-30T20:51:15Z launcher: no commit for 60 s; 695 s elapsed. Files changed so far: CHANGELOG.d/60-exact-libm-edge-property-and-pin-tests.md, Cargo.toml, docs/validation-gaps.tsv, docs/worker-notes/demand-cd6ac76de5de4c92bd0b47b2bf98e630.md, tests/api_names.rs, tests/data/plain_api.tsv, tests/edge_inputs.rs, tests/plain_api.rs, tests/properties.rs.
fixed ada replay glob; running gate again
