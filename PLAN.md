# ricemath-circuits plan

## Purpose

The everyday formulas of a person who builds or studies circuits: standard resistor values, colour codes, dividers, filters, resonance, timers and wire gauges. A tolerance is an uncertainty, so each result can say how far a real circuit can be from the calculated one.

Why a new library: no present ricemath library is electrical.

## The rules of the design

- `f64`, `no_std`, no memory allocation, no unsafe code. The only dependency is `libm`.
- Each number is measured (a value and a standard deviation) or exact. Each function has a plain call for a novice;
  the calls for uncertainty follow `spec/uncertainty.md`. An exact number stays exact (`spec/exact.md`).
- A number that a source measured or chose is data with its citation, never a literal in a function.
- Units: an argument with no unit in its name is SI or has no dimension. Each other unit is in the name.
- An error names the argument and the rule. No input makes a function panic.

## Tasks (a chain, in this order)

| Task | Work |
|---|---|
| `CIRCUITS-TYPES-AND-STANDARD-VALUES-RS` (done) | the types and the E series of standard values |
| `CIRCUITS-COLOR-CODES-SMD-MARKS-AND-WIRE-GAUGE-RS` (done) | resistor colour codes, number marks and wire gauges |
| `CIRCUITS-RESISTOR-NETWORKS-AND-DIVIDERS-RS` (done) | series, parallel, dividers and the best pair of standard parts |
| `CIRCUITS-REACTANCE-FILTERS-AND-RESONANCE-RS` (done) | reactance, impedance, filters and resonance |
| `CIRCUITS-LED-TIMER-AMPLIFIER-AND-DECIBEL-RS` (done) | LED resistor, 555 timer, operational amplifier and decibel |

The Go port (`go/`) is done for the network and reactance functions; the other functions have a reason on go/README.md.

After the chain: the C library, the npm package and the Python package, then the other languages, each in its own
folder of this repository, the user pages and the release files.

## Not in this library

Circuit simulation, transistor models, antennas, and safety rules for mains wiring. The library gives no advice on safety.

## Ada

The folder `ada/` holds the Ada 2022 port (`ricemath_circuits`). It has the functions on `Long_Float`; the functions that take a series, text or colours follow in a later task.

The page `ada/README.md` is the user page of the Ada port. The gate builds `ada/` with all warnings as errors, runs the Ada checks, the replay program, the coverage test and the page test, and stops when `gprbuild` or `gnatmake` is not installed.

## Perl

The folder `perl/` holds the Perl package `Math::RiceMath::Circuits`: one Perl function for each C function, an error object with kind, name and reason, POD for each function, and Test::More tests that replay `tests/data`. The page `perl/README.md` is the user page. The gate runs `perl -c`, perlcritic, podchecker and `prove`, and stops when a tool is not installed.
