# ricemath-circuits

The everyday formulas of a person who builds or studies circuits: standard resistor values, colour codes, dividers, filters, resonance, timers and wire gauges. A tolerance is an uncertainty, so each result can say how far a real circuit can be from the calculated one.

The library is `no_std`, so it needs no standard library. The library also runs on small processors without an operating system (tested build: ARM Cortex-M4F and M7, Rust target `thumbv7em-none-eabihf`).

C programs can use the library through the `capi/` folder; see docs/c-api.md.

Excel users can use the functions as `RM.CIRCUITS.<NAME>` through the add-in in the `excel-xll/` folder; see excel-xll/README.md.

Web pages and Node can use the WebAssembly package in `wasm/js/` (`@ricemath/circuits`); see wasm/js/README.md.

Python programs can use the package in `python/` (`pyrmathcircuits`); see python/README.md.
Fortran programs can use the module in `fortran/` (`ricemath_circuits`, built with fpm); see fortran/README.md.

Java programs can use the package in `java/` (`com.ricemath.circuits`); see java/README.md.

Status: not released. The functions are being written.

Licensed under MIT OR Apache-2.0, at your option; see LICENSE-MIT and LICENSE-APACHE.
Copyright (c) 2026 Kevin J. Rice.
