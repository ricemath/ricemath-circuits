# C interface

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

The folder `capi/` is a Rust crate (`ricemath-circuits-capi`, not published) that makes the library usable from C.
It builds a static library, a shared library and a Rust library. The header is `capi/include/ricemath_circuits.h`.

## Build and link

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
cc -std=c99 -o program program.c -Icapi/include target/release/libricemath_circuits_capi.a -lm -lpthread -ldl
```

The shared library is `target/release/libricemath_circuits_capi.so` (`.dylib` or `.dll` on other systems). A program finds the shared library through the name it carries: on Linux the name is `libricemath_circuits_capi.so` and on macOS it is `@rpath/libricemath_circuits_capi.dylib`, so the library is found from the folder where it is installed, not from the build folder.

## Rules for all functions

- Each function is named `rm_circuits_<name>`, where `<name>` is the name of the Rust function.
- Each function returns an `int32_t` status. `0` is success. The other values are:
  `1` invalid input, `2` length (a buffer is too small or a length is too big), `3` overflow (the exact result does not
  fit), `4` null pointer, `5` internal error.
- The last argument is an optional `rm_circuits_detail_t *`. It may be `NULL`. On an error it holds the kind, the name of
  the argument (`argument`) and the reason (`reason`), as text that ends with a zero byte. On success its kind is 0.
- On an error, scalar outputs are unchanged. Batch calls write all rows on an element error (see below).
  A null pointer is an error, also for an empty slice.
- The library keeps no state between calls, uses no thread-local storage, does not allocate, and lets no panic cross
  the boundary (a panic gives status 5). Calls from several threads at the same time are safe.
- A slice is a pointer and a length (`size_t`). Text is a pointer to UTF-8 bytes and a length (no zero byte needed).
- Numbers are `double` (unit: as in the Rust documentation: ohm, farad, henry, hertz, volt, ampere, second, watt).
- Integer types: `u64` slices (`parallel_exact`) are `uint64_t`; the result `u64` pair is two `uint64_t`; `bits` and
  `code` of the converter are `uint32_t`; the wire gauge is `int32_t`. No 128-bit integer is in the interface.
- An E series is an `int32_t`: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192.
- A colour is an `int32_t`: 0 black, 1 brown, 2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white,
  10 gold, 11 silver, 12 none.

## Batch calls

Include `ricemath_circuits_batch.h` for `ohms_law_voltage_batch`,
`voltage_divider_batch`, `rc_cutoff_hz_batch`, `lc_resonance_hz_batch`,
`led_resistor_batch` and `db_from_power_ratio_batch` (each with the
`rm_circuits_` prefix). These calls take double columns and caller-owned output.
Their other number forms belong to the scalar calls.

All columns must have the output length. A length error leaves output unchanged.
Otherwise every row is written: valid rows have the scalar bits and invalid rows
receive NaN. The status and detail describe the first invalid row; `first_error`
is its zero-based index, or `SIZE_MAX` on success or a length error. Pointer errors
leave it unchanged. Writable ranges must be disjoint from each other and all
inputs. See [batch calls and SIMD notes](benchmarks.md) for the full contract.

## The three forms of a function

For a Rust function `f` of the library there are up to three exports:

- `rm_circuits_f(inputs..., double *out, detail)`: the plain function. A function with several results writes them in
  order to `out` (an array), or to a struct.
- `rm_circuits_f_u(rm_circuits_measured_t inputs..., rm_circuits_uncertain_t *out, detail)`: measured inputs
  (`value`, `std_dev`). The result has `value`, `std_dev` and `warning` (0 none, 1 near limit, 2 outside calibration).
  A function with `M` results writes `M` items.
- `rm_circuits_f_propagate(const double *values, const double *std_devs, const double *correlation, ..., out,
  gradient, detail)`: `values` and `std_devs` have one number per input. `correlation` is a square matrix, row by row,
  or `NULL`. `gradient` (one result) or `jacobian` (`M` rows of `N` numbers) is written to the last output pointer.

## Functions

Slices: `series`, `parallel`, `capacitors_series` and `capacitors_parallel` (and their `_u` forms, up to 64 items) take
`(values, len, out, detail)`. `parallel_exact(values, len, numerator, denominator, detail)` takes `uint64_t`.

Marks: `resistor_from_mark` and `capacitor_from_mark` take `(text, len, out, detail)`.

E series: `e_series_below`, `e_series_above`, `nearest_e_series` take `(value, series, out, detail)`; `is_e_series`
writes 0 or 1 to an `int32_t`; `series_tolerance_percent(series, out, detail)` gives the tolerance in percent;
`e_series_values(series, out, capacity, needed, detail)` copies the base values (three digits each) to a `uint16_t`
buffer. `needed` always gets the count; status 2 means that `capacity` is too small. `divider_best_pair`,
`rc_pair_for_cutoff` and `timer_555_parts` write two numbers to two pointers. `resistor_best_pair` writes a
`rm_circuits_pair_t` (kind 0 single, 1 series, 2 parallel).

Colours: `resistor_from_colors(bands, len, out, detail)` writes a `rm_circuits_resistor_colors_t`;
`resistor_color_code(value, tolerance_percent, bands, out, detail)` writes `bands` colour codes.

Wire and converters: `awg_diameter_mm(gauge, ...)`, `awg_area_mm2(gauge, ...)`, `adc_code(v_in, v_ref, bits, out, ...)`
(`out` is a `uint32_t`), `adc_voltage(code, v_ref, bits, ...)`.

Structs: `timer_555_astable` writes `rm_circuits_astable555_t`; `impedance_rlc_series` and `impedance_rlc_parallel`
write `rm_circuits_impedance_t` (`real`, `imag`, `magnitude`, `phase_rad`); `delta_to_wye` and `wye_to_delta` write
3 numbers; `tolerance(value, percent, out, detail)` writes a `rm_circuits_measured_t`.

All other functions are plain, `_u` and `_propagate` forms of a function of numbers, in the order of the Rust
arguments and in the units of the Rust documentation: `reactance_capacitor`, `reactance_inductor`, `rc_time_constant`,
`rl_time_constant`, `rc_charge_voltage`, `rc_discharge_voltage`, `rc_time_to_voltage`, `rc_cutoff_hz`, `rl_cutoff_hz`,
`rc_lowpass_gain`, `rc_highpass_gain`, `rc_lowpass_phase_rad`, `rc_highpass_phase_rad`, `lc_resonance_hz`,
`quality_factor_series`, `quality_factor_parallel`, `bandwidth_hz`, `capacitor_energy_j`, `inductor_energy_j`,
`ohms_law_voltage`, `ohms_law_current`, `ohms_law_resistance`, `power_from_voltage`, `power_from_current`,
`voltage_divider`, `current_divider`, `voltage_divider_loaded`, `wheatstone_voltage`, `wheatstone_unknown`,
`awg_from_diameter_mm`, `wire_resistance`, `led_resistor`, `led_resistor_power_w`, `timer_555_monostable`,
`opamp_gain_inverting`, `opamp_gain_noninverting`, `opamp_output_difference`, `opamp_bandwidth_hz`,
`db_from_power_ratio`, `db_from_amplitude_ratio`, `power_ratio_from_db`, `amplitude_ratio_from_db`, `dbm_from_watt`,
`watt_from_dbm`, `battery_life_h`.
The header has the exact signature of each export.

`identity_u`: not exported, the C form comes with its own task.

## Errors

| Status | Name | Meaning |
|---|---|---|
| 0 | `RM_CIRCUITS_OK` | success |
| 1 | `RM_CIRCUITS_INVALID` | an input breaks a rule of the library (also a bad standard deviation or a bad code) |
| 2 | `RM_CIRCUITS_LENGTH` | a buffer is too small, or a length is too big |
| 3 | `RM_CIRCUITS_OVERFLOW` | an exact result does not fit in 64 bits |
| 4 | `RM_CIRCUITS_NULL` | a required pointer is null |
| 5 | `RM_CIRCUITS_INTERNAL` | a bug (a panic was caught) |

## Example

```c
#include <stdio.h>

#include "ricemath_circuits.h"

int main(void) {
    double resistor = 0.0;
    double nearest = 0.0;
    rm_circuits_detail_t detail;

    /* A red LED (2 V) on a 5 V supply at 20 mA: the resistor in ohm. */
    if (rm_circuits_led_resistor(5.0, 2.0, 0.02, &resistor, &detail) != RM_CIRCUITS_OK) {
        printf("error: %s %s\n", detail.argument, detail.reason);
        return 1;
    }
    printf("resistor: %.1f ohm\n", resistor);

    /* The nearest E12 value (series 2). */
    if (rm_circuits_nearest_e_series(resistor, 2, &nearest, &detail) != RM_CIRCUITS_OK) {
        return 1;
    }
    printf("nearest E12: %.1f ohm\n", nearest);

    /* A rejected input: the supply is below the forward voltage. */
    if (rm_circuits_led_resistor(1.0, 2.0, 0.02, &resistor, &detail) != RM_CIRCUITS_OK) {
        printf("error %d: %s %s\n", (int)detail.kind, detail.argument, detail.reason);
    }
    return 0;
}
```

Output:

```text
resistor: 150.0 ohm
nearest E12: 150.0 ohm
error 1: v_supply must be above v_forward
```

## Use a prebuilt archive

A version tag (`v*` or `c-v*`) makes the `c-release` workflow build the archives of the table below and attach them to the tag release with `SHA256SUMS.txt`. Nothing else publishes an archive.

| Archive name ends with | Target | Use |
|---|---|---|
| `<target>` | each of the six targets, with Windows on ARM (`aarch64-pc-windows-msvc`) | Normal archive. Recommended. Runs on every processor of its target. |
| `<target>-x86-64-v3` | `x86_64-unknown-linux-gnu`, `x86_64-pc-windows-msvc` | Only for processors of level x86-64-v3 (AVX2, BMI2, FMA). |
| `<target>-x86-64-v4` | `x86_64-unknown-linux-gnu`, `x86_64-pc-windows-msvc` | Only for processors of level x86-64-v4 (AVX-512). |

The level archives give the same result bits as the normal archive: the build turns fused multiply-add off, and the fixtures are replayed on each library before it is packed. When the build machine has no x86-64-v4 processor, the archive is built but not run, and the release text says so.

To see the level of a processor: on Linux, run `grep -ow 'avx2\|bmi2\|fma\|avx512f\|avx512bw\|avx512cd\|avx512dq\|avx512vl' /proc/cpuinfo | sort -u`. Level v3 needs `avx2`, `bmi2` and `fma`; level v4 also needs the five `avx512` names. On Windows, use a tool such as CPU-Z, or call `IsProcessorFeaturePresent` with 40 (AVX2) and 41 (AVX-512). When you are not sure, use the normal archive.

1. Download the archive for your target and `SHA256SUMS.txt`. Run `sha256sum -c SHA256SUMS.txt`.
2. Unpack it. It holds `include/ricemath_circuits.h`, `lib/` (shared and static libraries; on Windows also `ricemath_circuits_capi.dll.lib`), and the licence files.
3. Compile with `cc -std=c99 -I <dir>/include prog.c <dir>/lib/libricemath_circuits_capi.a -lm` (add `-ldl -lpthread` on Linux), or link the shared library with `-L <dir>/lib -lricemath_circuits_capi` and put `<dir>/lib` on `LD_LIBRARY_PATH` (`DYLD_LIBRARY_PATH` on macOS, `PATH` on Windows).

## Release notes

- 0.1.0: not released yet. First version.

## Number types

The plain calls take `double`. The `_f32` calls take `float` and give `float`;
the calculation uses `double` and rounds the result once. A result outside the
range of `float` gives an error. Records with float fields end in `_f32_t`.

A `_ratio` call takes `rm_ratio`, a numerator and denominator of type `int64_t`.
A denominator of zero gives an error. An exact form gives an `rm_ratio` result;
if its reduced numerator or denominator does not fit in `int64_t`, it gives
an overflow error. Other ratio forms give the same output type as the plain
call and round ratios to `double` once. An integer that `double` cannot hold
exactly gives an error in these rounded forms, including a ratio with denominator 1.

The `_i64` calls take `int64_t` and give what `_ratio` gives. They are necessary
because C changes an `int64_t` to `double` with no message, also above 2^53.
An `int32_t` goes into `_i64` with no loss. Lists use a pointer and a length;
number forms accept at most 64 items, using stack work memory. There is no heap allocation.
Output buffers stay unchanged on error. Lists and records keep the calling
pattern of the plain function. Array outputs need the same number of elements.

```c
float single = 0.0f;
rm_ratio ratio = {0, 1};
rm_ratio integer = {0, 1};
rm_circuits_led_resistor_f32(5.0f, 2.0f, 0.02f, &single, NULL);
rm_circuits_led_resistor_ratio((rm_ratio){5, 1}, (rm_ratio){2, 1},
                              (rm_ratio){1, 50}, &ratio, NULL);
rm_circuits_led_resistor_i64(5, 2, 1, &integer, NULL);
printf("%.0f %lld/%lld %lld/%lld\n", (double)single,
       (long long)ratio.num, (long long)ratio.den,
       (long long)integer.num, (long long)integer.den);
/* Output: 150 150/1 3/1 */
```

The following functions have forms omitted by the number-form index.
All other indexed forms are available; the header gives their signatures.

| Function | Forms absent | Reason |
| --- | --- | --- |
| `resistor_from_colors` | f32, ratio, i64 | no real number |
| `resistor_from_mark` | ratio, i64 | no real parameter |
| `capacitor_from_mark` | ratio, i64 | no real parameter |
| `parallel_exact` | f32, ratio, i64 | no real number |
| `e_series_values` | f32, ratio, i64 | no real number |
| `is_e_series` | f32 | uncertain: the result is not a real number; f32: generated boolean wrapper fails clippy let_and_return |
| `series_tolerance_percent` | ratio, i64 | no real parameter |
| `wire_voltage_drop` | f32, ratio, i64 | f32 and ratio: generator does not import the WireCircuit input type |
| `awg_diameter_mm` | ratio, i64 | no real parameter |
| `awg_area_mm2` | ratio, i64 | no real parameter |

## Technical notes

`tools/gen_capi.py` writes the header from `capi/src/lib.rs`; the gate fails when the committed header differs.

The gate builds and runs this program and compares its output with the block after it.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
