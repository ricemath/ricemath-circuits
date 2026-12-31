# Repository rules

Read README.md and PLAN.md first. CLAUDE.md points here.
The Go port is the folder `go/` (package `circuits`, standard library only); its user page is go/README.md and tools/gate.sh builds and tests it.
Keep the crate `no_std`; no unsafe code. The folder `capi/` uses `unsafe` only at the C boundary, each time with a `// SAFETY:` comment. The folder `wasm/` exports the C interface to WebAssembly and uses `unsafe` only for work memory, with a `// SAFETY:` comment. The folder `python/` calls the C interface with `ctypes`; its generated files come from `tools/gen_python.py`. The folder `csharp/` calls the C interface with source-generated P/Invoke; its generated files come from `tools/gen_csharp.py`. Licence: MIT OR Apache-2.0.
Copyright (c) 2026 Kevin J. Rice. Do not change the licence text.
The folder `fortran/` is an fpm package (`iso_c_binding`) over the C interface; `tools/gen_fortran.py` writes its generated files.
Read only sources recorded in PROVENANCE.md and allowed by the Sources section; record each new source before using it.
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
The folder `matlab/` is generated from `capi/include/ricemath_circuits.h` by `tools/gen_matlab.py` (gateway and page are committed; the `.m` files are written at build time and are not committed). `tools/build_matlab.sh` builds the MEX gateway and runs `matlab/tests/run_tests.m` under Octave.

A new public function comes with its entry in docs/bibliography/functions.toml and its method section in docs/methods/. Run `python3 -I tools/bibliography.py --write`; `--check` runs in tools/gate.sh. See docs/bibliography/README.md.

## Lint

The crate has lint standard v1: the tables are in the root `Cargo.toml` (`[workspace.lints.*]`), the thresholds are in `tools/lint/clippy.toml`, and `tools/lint/check_lints.py` checks them. New code in `src/` has no `[i]` index, no unwrap, no panic and no `#[allow]`. An exception is an `expect` with a reason, and its line in `tools/lint/baseline.d/WRITER.txt` (`python3 -I tools/lint/check_lints.py --write` writes the frame). A new Python file has no ruff finding (`tools/lint/ruff.toml`; old findings are in `tools/lint/ruff-baseline.toml`).

## Ada

The folder `ada/` is the Ada port. `ada/README.md` is its user page: plain words, no text about the development work. `tools/gate.sh` builds it with all warnings as errors and runs the Ada tests; it stops and names a missing tool (`gprbuild`, `gnatmake`).

## Perl

The folder `perl/` is the Perl distribution `Math-RiceMath-Circuits` (FFI::Platypus over the C library of `capi/`). `perl/README.md` is its user page: plain words, no text about the development work. `tools/gen_perl.py` writes `perl/lib/Math/RiceMath/Circuits/Signatures.pm`, `perl/lib/Math/RiceMath/Circuits/Functions.pm` and the function table of the page. `tools/gate.sh` runs `perl -c`, perlcritic (`perl/.perlcriticrc`), podchecker and `prove` over `perl/t`; it stops and names a missing tool (`perl`, `perlcritic`, `podchecker`, `prove`, FFI::Platypus).

## Sources

Owner decision of 2026-12-25. Use only public academic papers, government publications, and open source works whose licence fits MIT OR Apache-2.0. Do not read or use a paid standard (ISO, IEC, ASTM and others), a draft or a copy of one, or code with a licence that conflicts with MIT or Apache-2.0. Trace each formula and number to a source that was read; a number from memory is not a source. A free paper gives us the formula, not the right to copy its text, tables or figures.

Owner exception 2026-12-25: the library may also depend on the shared number crate (alias `num_core`): the checked copy in `vendor/generated/num-core/`, written only by the factory import step, with `[patch.crates-io]` until version 0.1.3 is published, then its registry version. No other dependency.

## Kotlin, PHP, Swift and Visual Basic

The folders `kotlin/`, `php/`, `swift/` and `vb/` each have their package, their tests, their page and their own `gate.sh`. A task of one language changes only its folder and its generator in `tools/`.

## One file for each writer

Many tasks run side by side, and two tasks never write the same file. The folder NAME.d/ makes the file NAME.EXT:
`python3 -I tools/parts.py --write` joins `_frame.EXT` and the parts. Run it before you read a joined file or run a tool alone.
Never commit a joined file and never change a `_frame` file: write your own part. WRITER is the name of your module or language;
a later task for the same module uses the last part of its own task name. A part that says the same key as the frame replaces it.

| For | Your file |
|---|---|
| a source that was read | `PROVENANCE.d/WRITER.KEY.md` (one table row) and `docs/bibliography/works.d/WRITER.KEY.toml` |
| a remark on the sources | `PROVENANCE.d/WRITER.md` |
| the change log | `CHANGELOG.d/WRITER.md` (lines that start with `- `) |
| the register of the functions | `docs/bibliography/functions.d/WRITER.toml` |
| a function with no source | `docs/missing-citations.d/WRITER.txt` (`name<TAB>reason`; `-name` removes a line of another file) |
| lint exceptions | `tools/lint/baseline.d/WRITER.txt` (`PATH COUNT`; `-PATH` removes a line) |
| the functions that a language does not have yet | `tools/language_gaps/LANGUAGE.txt`: change only the file of your language, with `python3 -I tools/check_language_functions.py --write`. After a merge conflict in `tools/language_gaps.txt` or in this folder: take the version of the base (when the base does not have the file, `git rm` it), then run the same command. Never join both sides: this brings back lines of finished functions. |
| a gate step | `tools/gate.d/NN-WRITER.sh` |
| the rules of a language folder | `AGENTS.md` in that folder |

A function cites only works of its own WRITER, of `seed` or of the frame. When another module has the source already, write your
own file with the same KEY; the join keeps one. src/lib.rs, Cargo.toml, Cargo.lock, README.md, the pages in docs/ and this file have no part: only a
task whose text names the file changes it, and two such tasks never run at the same time. A task for a new module needs a task
before it that adds the empty module to src/lib.rs.
After a merge of the base that stops in a joined file or in a `_frame` file: take the side of the base (a joined file is not in
git), and put the lines that your branch added into your own part. In src/MODULE.rs of your module take the side of your branch.

## Lint script

`tools/lint.sh` lints the languages other than Rust and Python (`--all` in the gate; with no argument it takes the languages that the branch changed). A missing tool is an error. `tests/lint_script.sh` tests it with false linters. Ada metric findings in old code are exempt with `pragma Annotate (Gnatcheck, Exempt_On, ...)` and a reason; the rules are in `ada/gnatcheck.rules`.

## Number forms

Each public function with real numbers has the forms `name` (`f64`), `name_f32`, `name_u` (measured numbers) and `name_ratio`
(integers of 32 and 64 bits and exact ratios). `tools/gen_number_forms.py --write MODULE` writes `name_f32` and `name_ratio` to
src/generated/ and the list to docs/number-forms/MODULE.tsv. Edit only the columns formula, example and reason of that list. Never
edit a generated file. When you change a public function, run `--write` for its module, then `--join` when
docs/number-forms.tsv exists.
