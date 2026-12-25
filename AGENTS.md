# Repository rules

Read README.md and PLAN.md first. CLAUDE.md points here.
Keep the crate `no_std`; no unsafe code. The folder `capi/` uses `unsafe` only at the C boundary, each time with a `// SAFETY:` comment. The folder `wasm/` exports the C interface to WebAssembly and uses `unsafe` only for work memory, with a `// SAFETY:` comment. The folder `python/` calls the C interface with `ctypes`; its generated files come from `tools/gen_python.py`. The folder `csharp/` calls the C interface with source-generated P/Invoke; its generated files come from `tools/gen_csharp.py`. Licence: MIT OR Apache-2.0.
Copyright (c) 2026 Kevin J. Rice. Do not change the licence text.
The folder `fortran/` is an fpm package (`iso_c_binding`) over the C interface; `tools/gen_fortran.py` writes its generated files.
Read only sources recorded in PROVENANCE.md; record each new source before using it.
Do not read, download, run or copy Numerical Recipes, GSL or other GPL/LGPL code.
Write Rust code from the mathematics; never port upstream code.
Never type fixture values: generate them with tools/oracle/ generators.
A citation has a source, locator and read value (direct, via or none).
Write `missing` for any locator that was not read.
A row names its files and starts with a failing Rust test; keep changes scoped.
New files belong in folders. Use Rust tests; this crate has no pytest tests.
Generated reports go in docs/ (for example docs/validation-report.json), never the root.
Code and comments contain no private paths, hosts, secrets or development branches.
Do not publish or push. Keep tools/gate.sh green; its final line is GATE GREEN.
Run builds with nice -n 10 and cargo -j 2, --offline and --locked.
Run no other project's tests. Pin every CI action by its full commit hash.

## Rules of this library

These rules go before the rules above when the two differ.

Read spec/uncertainty.md and spec/exact.md before the first change. Do not change these two files.
`f64` only. All transcendental mathematics goes through `libm`. No other dependency.
No memory allocation: the caller gives the work memory. No file, network, clock or environment access.
A number that a source measured or chose is data in spec/ with its citation. Never write one from memory.
Copy no sentence and no page of a source. A fetched document goes to docs/sources/ and is never in the package.
A function specification is spec/functions/<name>.yaml. Other data files in spec/ end in .tsv or .md, never in .yaml.
Each language is a folder of this repository. A language task may change its folder, tools/ and the files that it names.
README.md is for users of the library: plain words, examples that run, nothing about the development work.
Perl package: perl/ holds Math-RiceMath-Circuits (FFI::Platypus over capi/). tools/gen_perl.py writes perl/lib/Math/RiceMath/Circuits/Functions.pm and perl/README.md from the C header; the gate checks them.
The folder `matlab/` is generated from `capi/include/ricemath_circuits.h` by `tools/gen_matlab.py` (gateway and page are committed; the `.m` files are written at build time and are not committed). `tools/build_matlab.sh` builds the MEX gateway and runs `matlab/tests/run_tests.m` under Octave.

## Ada

The folder `ada/` is the Ada port. `ada/README.md` is its user page: plain words, no text about the development work. `tools/gate.sh` builds it with all warnings as errors and runs the Ada tests; it stops and names a missing tool (`gprbuild`, `gnatmake`).
