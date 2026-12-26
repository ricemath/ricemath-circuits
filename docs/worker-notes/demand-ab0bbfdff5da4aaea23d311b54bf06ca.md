Plan: add native bits dump test in wasm crate writing under target/, make replay.mjs compare hex bits exactly, keep reference comparison, prove one-bit failure, gate green.
- turn 5: writing tests/wasm_bits.rs (native dump of fn rows, reactance first) + replay.mjs bit comparison + gate checks for node/wasm target
- turn 7: native dump + replay bit check written; now building wasm and running node replay
- turn 8: replay passes 252 rows bit-exact; one-bit flip check done (see gate log)
- turn 10: extending bit dump to led_timer and networks fn rows (all 3 files with fn rows)
- turn 11: 576 rows bit-exact (reactance, led_timer, networks); next fmt/clippy and gate
- turn 13: changelog written; running full gate in background to docs/worker-notes-independent log target/gate.log
