# ricemath-circuits

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Rust: standard resistor values, colour codes, dividers, filters, resonance, 555 timers, decibels and wire gauges.

A part has a tolerance. This library treats a tolerance as an uncertainty, so a result can say how far a real circuit can be from the calculated one.

The library is `no_std`, so it needs no standard library. The library also runs on small processors without an operating system (tested build: ARM Cortex-M4F and M7, Rust target `thumbv7em-none-eabihf`).

C programs can use the library through the `capi/` folder; see docs/c-api.md.
For table columns, see the [batch calls and SIMD notes](docs/benchmarks.md).
Go programs can use the Go port in the `go/` folder; see go/README.md.

Excel users can use the functions as `RM.CIRCUITS.<NAME>` through the add-in in the `excel-xll/` folder; see excel-xll/README.md.

Web pages and Node can use the WebAssembly package in `wasm/js/` (`@ricemath/circuits`); see wasm/js/README.md.

Python programs can use the package in `python/` (`pyrmathcircuits`); see python/README.md.
Fortran programs can use the module in `fortran/` (`ricemath_circuits`, built with fpm); see fortran/README.md.

Perl programs can use the package in `perl/` (`Math::RiceMath::Circuits`); see perl/README.md.

Java programs can use the package in `java/` (`com.ricemath.circuits`); see java/README.md.

The crate is `no_std`, uses `f64` only and does not allocate memory.

## Install

```text
cargo add ricemath-circuits
```

This command works after the first release. Until then, use the repository.

## Quick start

```rust
use ricemath_circuits::{led_resistor, nearest_e_series, Series};

fn main() {
    // A 5 V supply, an LED of 2 V and 20 mA.
    let ohm = led_resistor(5.0, 2.0, 0.02).unwrap();
    println!("resistor: {ohm} ohm");
    // The nearest standard value of the E12 series.
    let standard = nearest_e_series(ohm, Series::E12).unwrap();
    println!("E12 value: {standard} ohm");
}
```

Output:

```text
resistor: 150 ohm
E12 value: 150 ohm
```

Most functions come in three forms: `name` gives a number, `name_u` takes numbers with a standard deviation and gives a number with a standard deviation, and `name_propagate` also gives the derivatives.

Each function `name` takes `f64`; `name_f32` takes `f32` and rounds one time; `name_u` takes measured numbers; and `name_ratio` takes integers and exact ratios. A ratio result is exact when its calculation fits the exact fraction type. A 64-bit integer that `f64` cannot hold is an error. The number forms list is in `docs/number-forms.tsv`. For example, `led_resistor(5.0, 2.0, 0.02)` gives `150`, `led_resistor_f32(5.0, 2.0, 0.02)` gives `150`, `led_resistor_u(...)` gives an uncertain result, and `led_resistor_ratio(5, 2, (2, 100))` gives the exact fraction `150`.

## Functions

The page [docs/pages/functions.md](docs/pages/functions.md) lists each function with its units, range and errors.

## More

Find a task in the [how-to guides](docs/guide/index.md).

- `docs/pages/examples.md` has worked examples.
- `docs/guide/numbers-with-an-uncertainty.md` explains numbers with an uncertainty, exact numbers, warnings and linked inputs.
- `docs/validation-report.json` shows the largest error of each function against independent reference values.
- Sources and methods: see [docs/pages/bibliography.md](docs/pages/bibliography.md).

The [bibliography](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/bibliography.md) names the source of each function.

## Release notes

There is no release yet. The list of changes is in [CHANGELOG.md](CHANGELOG.md).

## Licence

MIT OR Apache-2.0, at your option; see LICENSE-MIT and LICENSE-APACHE.
Copyright (c) 2026 Kevin J. Rice.

## Ada

An Ada 2022 port is in `ada/`. Its page is `ada/README.md`.

The `Measured` type (a number with a standard deviation) is shared by the ricemath libraries, so a value from one library goes into a `_u` function of another with no conversion.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
