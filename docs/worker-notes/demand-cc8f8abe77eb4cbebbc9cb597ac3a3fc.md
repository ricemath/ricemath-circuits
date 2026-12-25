Plan: add capi/ crate with C exports for public fns, gen_capi.py header, smoke.c, docs, gate. Starting by listing pub API.
Tried: surveyed API (45 scalar families, plus specials). Writing capi/src/lib.rs with macros; gen_capi.py parses macro lines + extern fns. Next: lib, header, smoke.c, tests, docs, gate.
Done: capi lib.rs (171 exports), header generator. Next: Rust tests (fixtures/coverage/threads), smoke.c, gate, docs, AGENTS.
Done: tests (fixtures.rs), smoke.c, smoke_calls.h. Next: docs/c-api.md, gate, AGENTS/README/CHANGELOG, fmt, run gate.
Done: docs, gate edits. Running gate.
Final: gate green (GATE GREEN). All criteria done.
