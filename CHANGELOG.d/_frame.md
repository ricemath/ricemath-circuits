# Changelog

## Not released

<!-- parts -->

## 0.1.0

First release.

- The development branch keeps `publish = false` in `Cargo.toml`; only the release copy on `main` removes it.

- Go port: the remaining 33 uncertainty forms for networks, dividers, RC and RL filters, resonance, bandwidth, stored energy and wire voltage drop, with reference-data replay and complete C-header coverage apart from the three record forms.

- Pages for Kotlin, PHP, Swift and Visual Basic; the Languages line links to them.

- The C library (shared file) no longer names the build folder of the machine that built it on macOS, so a program that uses it starts on another Mac; the Linux and macOS release files are checked for this name and run from a new folder.

- Python wheels include the staged C library and load it from the package's `_lib/` directory.

- Go port: `ESeriesValues`, `ESeriesBelow`, `ESeriesAbove`, `NearestESeries`, `IsESeries`, `SeriesTolerancePercent`, `DividerBestPair`, `ResistorBestPair`, `ResistorFromColors`, `ResistorColorCode`, `ResistorFromMark` and `CapacitorFromMark`, with their `U` and `Propagate` forms; they are off the list of missing functions on go/README.md.
- Go port: `ParallelExact`, `VoltageDividerLoaded`, `WheatstoneVoltage`, `WheatstoneUnknown`, `DeltaToWye`, `WyeToDelta`, `ImpedanceRlcSeries`, `ImpedanceRlcParallel`, `RcTimeToVoltage`, `QualityFactorParallel`, `Tolerance` and `RcPairForCutoff`, the uncertain-number types, and the `U` and `Propagate` forms of these and of ten older functions; the coverage test now counts `_u` and `_propagate` names. Other functions not yet in Go are named on go/README.md.
- Go port: LED resistor, 555 timer, amplifier, decibel, converter, battery and wire functions (`LedResistor`, `Timer555Astable`, `Timer555Parts`, `OpampGainInverting`, `DbmFromWatt`, `AdcCode`, `BatteryLifeH`, `AwgFromDiameterMm`, `WireResistance` and the others of these groups) with their `U` and `Propagate` forms; they are no longer on the list of missing functions in go/README.md.
- Ada port: new functions for the E series, best pairs, colour codes, marks, `parallel_exact`, `rc_pair_for_cutoff`, `timer_555_parts` and `tolerance`, with the types `Measured` and `Uncertain` and the `_u` and `_propagate` forms of the E series functions and `resistor_color_code`; the tables come from `tools/gen_ada_tables.py`; the coverage test now compares full names. The `_u` and `_propagate` forms of the older functions are not in Ada yet.

- User pages: each page has the language line and the footer with the user-page mark; `docs/pages/under-construction.md` is new; README.md has Install, Quick start, Functions and Release notes; `tools/check_pages.py` checks the pages in `tools/gate.sh`. No result changes.
- New function `divider_from_e_series` (the two resistors of a voltage divider from an E series with the real output, the error, the current, the powers and the source resistance, as `DividerChoice`). It is in the C interface, WebAssembly and the other languages.
- New functions `led_resistor_from_e_series` (the LED resistor from an E series with the real current and the powers, as `LedResistorChoice`) and `wire_voltage_drop` and `wire_voltage_drop_u` (the voltage drop, load voltage and loss of a cable, as `WireVoltageDrop`, with `WireCircuit`). They are in the C interface (without `_u`), WebAssembly and the other languages.

- Free sources replace IEC 60062 and IEC 60063 in the data and docs. `Error::NoValue` is new: `resistor_from_colors` gives it for the sixth band black, green, blue, violet or grey, and `series_tolerance_percent` now returns a `Result` and gives it for E3 (no free source gives these values). Every language form reports an error for these calls.
- Perl package `Math::RiceMath::Circuits` in `perl/`: FFI::Platypus calls to the C library, one function for each C function, `Math::RiceMath::Circuits::Error` with kind, name and reason, POD, Test::More tests that replay `tests/data`, a user page, and a gate step (`perl -c`, perlcritic, podchecker, `prove`).

- C# assembly `RiceMath.Circuits` in `csharp/` with tests and a user page.
- The gate builds the library for `thumbv7em-none-eabihf` and runs its tests as AArch64 code under `qemu-aarch64`.
- Types `Measured`, `Uncertain`, `Error`, `tolerance`, and the E series (E3 to E192) with nearest, below, above and membership functions.
- Resistor colour codes, number marks (`resistor_from_mark`, `capacitor_from_mark`) and AWG wire gauge functions with `wire_resistance`.
- Ohm's law, series and parallel (also exact), dividers, Wheatstone bridge, delta and wye, and the best pair of standard parts, with `_u` and `_propagate` forms.
- Reactance, impedance (series and parallel RLC), RC and RL time constants, RC charge and discharge, cutoff, filter gain and phase, resonance, quality factor, bandwidth, stored energy and `rc_pair_for_cutoff`, with `_u` and `_propagate` forms.
- LED resistor, 555 timer (astable, monostable, standard parts), operational amplifier gain and bandwidth, decibel and dBm, converter code and voltage and battery life, with `_u` and `_propagate` forms.
- Go port in `go/` (package `circuits`): network, divider, reactance and filter functions, an error type with kind and argument name, and a user page, go/README.md.
- User pages (`docs/pages/functions.md`, `docs/pages/examples.md`), a validation report (`docs/validation-report.json`, made by `tools/validation_report.py`) and the release files.
- Excel add-in in `excel-xll/` (crate `ricemath-circuits-xll`): 54 `RM.CIRCUITS.*` worksheet functions with help text, `#NUM!` and `#VALUE!` errors, `RM.CIRCUITS.LAST_ERROR`, and a user page.
- Guide page `docs/guide/numbers-with-an-uncertainty.md`: plain call, `std_dev`, exact numbers, warnings, linked inputs, with examples in Rust, Python and JavaScript that the gate runs.
- C interface in `capi/` (crate `ricemath-circuits-capi`): `rm_circuits_<name>` exports with status codes, a generated header and `docs/c-api.md`.
- MATLAB and Octave package in `matlab/` (namespace `ricemath.circuits`, generated by `tools/gen_matlab.py` over the C interface; the `_u` and `_propagate` forms are not in it), with Octave tests in the gate and the user page `matlab/README.md`.
- Ada port in `ada/` with its user page `ada/README.md`; the gate builds it with all warnings as errors and runs the Ada tests.
- npm package `@ricemath/circuits` in `wasm/` (crate `ricemath-circuits-wasm` and `wasm/js/`): a wasm file without wasm-bindgen, camelCase functions, `bigint` for big integers, a `CircuitsError` with kind, argument and reason, and work memory given back after each call.
- Excel add-in in `excel/`: custom functions in the namespace `RICEMATH.CIRCUITS` over the wasm package, a generated `functions.json` and manifest, `#VALUE!` and `#NUM!` errors that name the input, and a user page.
- Python package `pyrmathcircuits` in `python/`: `ctypes` calls to the C library, one function for each Rust function with the Rust names, type hints and docstrings, `_u` and `_propagate` forms, iterators for the E series, and a `CircuitsError` (a `ValueError`) with kind, name and reason.
- Java package `com.ricemath.circuits` in `java/`: Foreign Function and Memory API calls to the C library, one method for each C function, records for structure results, `CircuitsException` with kind, argument and reason, and tests run by the gate.
- COBOL binding in `cobol/`: copybooks for the status codes and records of the C header, GnuCOBOL tests that replay `tests/data` and call arrays, texts, records and rejected input, and a user page. The functions that take a struct by value cannot be called from COBOL; the page names them.
- Fortran module `ricemath_circuits` in `fortran/` (fpm, `iso_c_binding`): an interface for each C function, plain routines with a status, tests that replay `tests/data`, and a gate step.
- Review gate: with SKYBUILD_REVIEW_BASE set, tools/gate.sh leaves out the steps of languages that the change does not touch (tools/gate_scope.py).
