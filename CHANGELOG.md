# Changelog

## Unreleased

- The GitHub check runs in the shared tool image.

- Go port: the remaining 33 uncertainty forms for networks, dividers, RC and RL filters, resonance, bandwidth, stored energy and wire voltage drop, with reference-data replay and complete C-header coverage apart from the three record forms.

- The tests of the crate package run on every system from the unpacked package; tests of the repository itself (documents, lint, generators) are no longer in the package.

- The Python wheels workflow publishes pyrmathcircuits to PyPI from a py-v tag (trusted publishing, environment pypi).

- Pages for Kotlin, PHP, Swift and Visual Basic (packages in preparation); the Languages line links to them.

- The C library (shared file) no longer names the build folder of the machine that built it on macOS, so a program that uses it starts on another Mac; the Linux and macOS release files are checked for this name and run from a new folder.

- Python wheels include the staged C library and load it from the package's `_lib/` directory.

- Go port: `ESeriesValues`, `ESeriesBelow`, `ESeriesAbove`, `NearestESeries`, `IsESeries`, `SeriesTolerancePercent`, `DividerBestPair`, `ResistorBestPair`, `ResistorFromColors`, `ResistorColorCode`, `ResistorFromMark` and `CapacitorFromMark`, with their `U` and `Propagate` forms; they are off the list of missing functions on go/README.md.
- Go port: `ParallelExact`, `VoltageDividerLoaded`, `WheatstoneVoltage`, `WheatstoneUnknown`, `DeltaToWye`, `WyeToDelta`, `ImpedanceRlcSeries`, `ImpedanceRlcParallel`, `RcTimeToVoltage`, `QualityFactorParallel`, `Tolerance` and `RcPairForCutoff`, the uncertain-number types, and the `U` and `Propagate` forms of these and of ten older functions; the coverage test now counts `_u` and `_propagate` names. Other functions not yet in Go are named on go/README.md.
- Go port: LED resistor, 555 timer, amplifier, decibel, converter, battery and wire functions (`LedResistor`, `Timer555Astable`, `Timer555Parts`, `OpampGainInverting`, `DbmFromWatt`, `AdcCode`, `BatteryLifeH`, `AwgFromDiameterMm`, `WireResistance` and the others of these groups) with their `U` and `Propagate` forms; they are no longer on the list of missing functions in go/README.md.
- Ada port: new functions for the E series, best pairs, colour codes, marks, `parallel_exact`, `rc_pair_for_cutoff`, `timer_555_parts` and `tolerance`, with the types `Measured` and `Uncertain` and the `_u` and `_propagate` forms of the E series functions and `resistor_color_code`; the tables come from `tools/gen_ada_tables.py`; the coverage test now compares full names. The `_u` and `_propagate` forms of the older functions are not in Ada yet.

- User pages: each page has the language line and the footer with the user-page mark; `docs/pages/under-construction.md` is new; README.md has Install, Quick start, Functions and Release notes; `tools/check_pages.py` checks the pages in `tools/gate.sh`. No result changes.
- New function `divider_from_e_series` (the two resistors of a voltage divider from an E series with the real output, the error, the current, the powers and the source resistance, as `DividerChoice`). It is in the C interface, WebAssembly and the other languages.
- New functions `led_resistor_from_e_series` (the LED resistor from an E series with the real current and the powers, as `LedResistorChoice`) and `wire_voltage_drop` and `wire_voltage_drop_u` (the voltage drop, load voltage and loss of a cable, as `WireVoltageDrop`, with `WireCircuit`). They are in the C interface (without `_u`), WebAssembly and the other languages.

- Rust API change, for release 0.2.0 (the package version does not change): `Measured`, `Warning`, `WarningKind`, `Uncertain`, `Unavailable` and `Field` are now the shared types of `ricemath-core` (`num_core::measured`), so a measured value goes between the ricemath libraries with no conversion. `Fraction` is exported too, for `Measured::from_fraction`. `Measured::new` now gives the shared error `num_core::measured::UncertainError`; the error of this library has `From` for it, with the same texts. `Measured::exact` is still `const`. No value, warning or error text changes.

- The WebAssembly gate compares bits, not tolerances: `tests/wasm_bits.rs` writes the native bits of each `fn` row of `tests/data/reactance.tsv`, `led_timer.tsv` and `networks.tsv` to `target/wasm-bits/native.tsv`, and `wasm/js/test/replay.mjs` makes the same calls through the WebAssembly file and compares the 16-digit hex bits exactly (a NaN as `NaN`). A missing row or a changed bit fails. The reference-value comparison with its 1e-12 tolerance is kept. No bit difference was found, so no library code changed. Not yet bit-compared: the rows of other kinds in the reference files (exact, slice, divider, pair).
- The Python type check (`mypy --strict python/pyrmathcircuits`) passes: the generated functions cast the result of `call` to the declared type. `tools/gate.sh` now fails and names mypy when it is missing, and no longer skips the step.
- The GitHub gate (`.github/workflows/ci.yml`) runs for pushes to `main`, `dev-*` and `release/**`, for tags and for pull requests, not for each `task/...` branch push; a newer push to the same branch cancels the older run except for tags and release branches.
- Free sources replace IEC 60062 and IEC 60063 in the data and docs. `Error::NoValue` is new: `resistor_from_colors` gives it for the sixth band black, green, blue, violet or grey, and `series_tolerance_percent` now returns a `Result` and gives it for E3 (no free source gives these values). Every language form reports an error for these calls.
- Source rule of 2026-12-25 in `AGENTS.md` (Sources): only free papers, government publications and open source works with a compatible licence. The 18 functions whose only named source is a paid standard (IEC 60062, IEC 60063) stay in `docs/missing-citations.txt` with that reason; their code has a comment. No result changes.
- Perl package `Math::RiceMath::Circuits` in `perl/` (not published): FFI::Platypus calls to the C library, one function for each C function, `Math::RiceMath::Circuits::Error` with kind, name and reason, POD, Test::More tests that replay `tests/data`, a user page, and a gate step (`perl -c`, perlcritic, podchecker, `prove`).
- Tests that start another program (`python3`, `gprbuild`, `gnatmake`, `/bin/sh`) print a `SKIP` line and pass when it is missing; `tests/tool_present/mod.rs` checks it. `tools/gate.sh` sets `RICEMATH_REPO_TESTS=1`, so a missing program fails the gate.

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
- Go port in `go/` (package `circuits`): network, divider, reactance and filter functions, an error type with kind and argument name, and a user page, go/README.md.
- User pages (`docs/pages/functions.md`, `docs/pages/examples.md`), a validation report (`docs/validation-report.json`, made by `tools/validation_report.py`) and the release files.
- Excel add-in in `excel-xll/` (crate `ricemath-circuits-xll`, not published): 54 `RM.CIRCUITS.*` worksheet functions with help text, `#NUM!` and `#VALUE!` errors, `RM.CIRCUITS.LAST_ERROR`, and a user page.
- Guide page `docs/guide/numbers-with-an-uncertainty.md`: plain call, `std_dev`, exact numbers, warnings, linked inputs, with examples in Rust, Python and JavaScript that the gate runs.
- C interface in `capi/` (crate `ricemath-circuits-capi`, not published): `rm_circuits_<name>` exports with status codes, a generated header and `docs/c-api.md`.
- MATLAB and Octave package in `matlab/` (namespace `ricemath.circuits`, generated by `tools/gen_matlab.py` over the C interface; the `_u` and `_propagate` forms are not in it), with Octave tests in the gate and the user page `matlab/README.md`.
- Ada port in `ada/` with its user page `ada/README.md`; the gate builds it with all warnings as errors and runs the Ada tests.
- npm package `@ricemath/circuits` in `wasm/` (crate `ricemath-circuits-wasm` and `wasm/js/`, not published): a wasm file without wasm-bindgen, camelCase functions, `bigint` for big integers, a `CircuitsError` with kind, argument and reason, and work memory given back after each call.
- Excel add-in in `excel/` (not published): custom functions in the namespace `RICEMATH.CIRCUITS` over the wasm package, a generated `functions.json` and manifest, `#VALUE!` and `#NUM!` errors that name the input, and a user page.
- Python package `pyrmathcircuits` in `python/` (not published): `ctypes` calls to the C library, one function for each Rust function with the Rust names, type hints and docstrings, `_u` and `_propagate` forms, iterators for the E series, and a `CircuitsError` (a `ValueError`) with kind, name and reason.
- Java package `com.ricemath.circuits` in `java/` (not published): Foreign Function and Memory API calls to the C library, one method for each C function, records for structure results, `CircuitsException` with kind, argument and reason, and tests run by the gate.
- COBOL binding in `cobol/` (not published): copybooks for the status codes and records of the C header, GnuCOBOL tests that replay `tests/data` and call arrays, texts, records and rejected input, and a user page. The functions that take a struct by value cannot be called from COBOL; the page names them.
- Fortran module `ricemath_circuits` in `fortran/` (fpm, `iso_c_binding`, not published): an interface for each C function, plain routines with a status, tests that replay `tests/data`, and a gate step.
