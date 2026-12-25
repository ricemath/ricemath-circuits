# Changelog

## 0.1.0

First release.

- C# assembly `RiceMath.Circuits` in `csharp/` with tests and a user page.
- The gate builds the library for `thumbv7em-none-eabihf` and runs its tests as AArch64 code under `qemu-aarch64`.
- Initial dependency-free crate seed, documented identity function and offline gate.
- Types `Measured`, `Uncertain`, `Error`, `tolerance`, and the E series (E3 to E192) with nearest, below, above and membership functions.
- Resistor colour codes, number marks (`resistor_from_mark`, `capacitor_from_mark`) and AWG wire gauge functions with `wire_resistance`.
- Ohm's law, series and parallel (also exact), dividers, Wheatstone bridge, delta and wye, and the best pair of standard parts, with `_u` and `_propagate` forms.
- Reactance, impedance (series and parallel RLC), RC and RL time constants, RC charge and discharge, cutoff, filter gain and phase, resonance, quality factor, bandwidth, stored energy and `rc_pair_for_cutoff`, with `_u` and `_propagate` forms.
- LED resistor, 555 timer (astable, monostable, standard parts), operational amplifier gain and bandwidth, decibel and dBm, converter code and voltage and battery life, with `_u` and `_propagate` forms.
- User pages (`docs/pages/functions.md`, `docs/pages/examples.md`), a validation report (`docs/validation-report.json`, made by `tools/validation_report.py`) and the release files.
- Excel add-in in `excel-xll/` (crate `ricemath-circuits-xll`, not published): 54 `RM.CIRCUITS.*` worksheet functions with help text, `#NUM!` and `#VALUE!` errors, `RM.CIRCUITS.LAST_ERROR`, and a user page.
- C interface in `capi/` (crate `ricemath-circuits-capi`, not published): `rm_circuits_<name>` exports with status codes, a generated header and `docs/c-api.md`.
- Ada port in `ada/` with its user page `ada/README.md`; the gate builds it with all warnings as errors and runs the Ada tests.
- npm package `@ricemath/circuits` in `wasm/` (crate `ricemath-circuits-wasm` and `wasm/js/`, not published): a wasm file without wasm-bindgen, camelCase functions, `bigint` for big integers, a `CircuitsError` with kind, argument and reason, and work memory given back after each call.
- Python package `pyrmathcircuits` in `python/` (not published): `ctypes` calls to the C library, one function for each Rust function with the Rust names, type hints and docstrings, `_u` and `_propagate` forms, iterators for the E series, and a `CircuitsError` (a `ValueError`) with kind, name and reason.
- Java package `com.ricemath.circuits` in `java/` (not published): Foreign Function and Memory API calls to the C library, one method for each C function, records for structure results, `CircuitsException` with kind, argument and reason, and tests run by the gate.
- COBOL binding in `cobol/` (not published): copybooks for the status codes and records of the C header, GnuCOBOL tests that replay `tests/data` and call arrays, texts, records and rejected input, and a user page. The functions that take a struct by value cannot be called from COBOL; the page names them.
- Fortran module `ricemath_circuits` in `fortran/` (fpm, `iso_c_binding`, not published): an interface for each C function, plain routines with a status, tests that replay `tests/data`, and a gate step.
