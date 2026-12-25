Plan: add src/network.rs (Ohm, series/parallel, dividers, bridge, delta/wye) and src/pairs.rs (best pairs), forms via a macro.
Oracle tools/oracle/networks.py (mpmath/Fraction) writes tests/data/networks.tsv; tests/networks.rs reads it.
Docs: functions.md lines, spec/functions/*.yaml, CHANGELOG, PLAN, docs/expansion note for _u/_propagate of best-pair functions.
Wrote src/network.rs, src/pairs.rs, oracle, tests, docs; running gate
Gate green; committing final.
