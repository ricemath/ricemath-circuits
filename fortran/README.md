# ricemath-circuits for Fortran

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

Everyday electronics formulas for Fortran: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. The code is the Rust library `ricemath-circuits`. This module calls its C interface through `iso_c_binding`. The module needs Fortran 2008 (tested with gfortran) and [fpm](https://fpm.fortran-lang.org).

## Install

Build the C library once, then give its folder to fpm:

```sh
cargo build --release -p ricemath-circuits-capi
mkdir -p lib && cp target/release/libricemath_circuits_capi.a lib/
cd fortran
fpm test --link-flag "-L$PWD/../lib"
```

To use the module in your own program, copy `fortran/src/ricemath_circuits.f90` into your project, add `use ricemath_circuits`, and link with `-lricemath_circuits_capi -lm -lpthread -ldl`.

## Example

```fortran
program rc_cutoff
  use, intrinsic :: iso_c_binding
  use ricemath_circuits
  implicit none
  real(c_double) :: fc
  integer(c_int32_t) :: status

  fc = 0.0_c_double
  call circuits_rc_cutoff_hz(10000.0_c_double, 1.0e-8_c_double, fc, status)
  print "(a, i0, a, f10.4)", "status ", status, ", cutoff Hz ", fc
  call circuits_rc_cutoff_hz(-1.0_c_double, 1.0e-8_c_double, fc, status)
  print "(a, i0, a, f10.4)", "status ", status, ", cutoff Hz ", fc
end program rc_cutoff
```

Output:

```text
status 0, cutoff Hz  1591.5494
status 1, cutoff Hz  1591.5494
```

## Errors

A call never stops your program. Each routine gives a `status`: `0` is success. The other values are `CIRCUITS_INVALID` (1, an input is not valid), `CIRCUITS_LENGTH` (2), `CIRCUITS_OVERFLOW` (3), `CIRCUITS_NULL` (4) and `CIRCUITS_INTERNAL` (5). On an error the result argument keeps its old value (in the example, the second call leaves `fc` as it was).

For the reason in words, call the C name `rm_circuits_<name>` and give `c_loc(detail)` of a `circuits_detail_t` as the last argument. It then holds `kind`, the name of the argument (`argument`) and the reason (`reason`) as text that ends with a zero byte.

## Routines

- `circuits_<name>(inputs, out, status)` is the plain call of each function that takes numbers and gives one number. The inputs are `real(c_double)` and are in the order of the list below.
- `rm_circuits_<name>(...)` is the C function itself, for all functions, also the forms with uncertainty (`_u`, `_propagate`), groups, structs and text. Its arguments are those of the C header; see the C interface page. Series are `integer(c_int32_t)`: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192.
- Units: ohm, farad, henry, hertz, volt, ampere, second, watt. Valid part values are 1e-12 to 1e15.

Each line below: the function, its inputs and its result.

- `tolerance(value, percent)`: a part with a tolerance as a `Measured` number. Rule: uniform distribution, standard deviation `percent / 100 * |value| / sqrt(3)`. Errors: `value` or `percent` not finite, `percent` negative.
- `e_series_values(series)`: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.
- `nearest_e_series(value, series)`: the series value nearest by ratio. Forms: `nearest_e_series_u`, `nearest_e_series_propagate`. Errors: `value` out of range.
- `e_series_below(value, series)`: the largest series value at most `value`. Forms: `e_series_below_u`, `e_series_below_propagate`.
- `e_series_above(value, series)`: the smallest series value at least `value`. Forms: `e_series_above_u`, `e_series_above_propagate`.
- `is_e_series(value, series)`: true when `value` is a series value in some decade.
- `series_tolerance_percent(series)`: usual tolerance in percent (E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; E3 gives an error because no free source gives its value; data in `spec/e_series.tsv`).
- `resistor_from_colors(bands)`: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in `spec/color_codes.tsv`. The sixth band black, green, blue, violet or grey gives an error (no free source gives its value). Errors: `bands`.
- `resistor_color_code(value, tolerance_percent, bands, out)`: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: `_u`, `_propagate` (a step function: derivative 0, `Unavailable` when the colours change within 2 standard deviations). Errors: `value`, `tolerance_percent`, `bands`, `out`. Not given: 6 bands (no temperature argument).
- `resistor_from_mark(text)`: ohm from `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`.
- `capacitor_from_mark(text)`: picofarad from `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`.
- `awg_diameter_mm(gauge)`, `awg_area_mm2(gauge)`: gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`.
- `awg_from_diameter_mm(diameter_mm)`: the fractional gauge. Forms: `_u`, `_propagate` (derivative -39 / (ln 92 * d)). Errors: `diameter_mm`.
- `wire_resistance(length_m, area_m2, resistivity_ohm_m)`: rho L / A, the resistivity is an argument. Forms: `_u`, `_propagate` (gradient R/L, -R/A, R/rho). Errors: each argument.
- `ohms_law_voltage(current, resistance)`: I R (V). Errors: `current`, `resistance` (not negative).
- `ohms_law_current(voltage, resistance)`: V / R (A). Errors: `resistance` above 0.
- `ohms_law_resistance(voltage, current)`: V / I (ohm). Errors: `current` above 0.
- `power_from_voltage(voltage, resistance)`: V^2 / R (W). `power_from_current(current, resistance)`: I^2 R (W).
- `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.
- `parallel_exact(values)`: integers in, the exact parallel value as `(numerator, denominator)` in lowest terms; an error on 0, an empty slice or an overflow of `u64`. Example: `[2, 3]` gives `(6, 5)`.
- `voltage_divider(v_in, r_top, r_bottom)`: v_in r_bottom / (r_top + r_bottom).
- `voltage_divider_loaded(v_in, r_top, r_bottom, r_load)`: the divider with a load across `r_bottom`.
- `current_divider(i_in, r_branch, r_other)`: the current in `r_branch`: i_in r_other / (r_branch + r_other).
- `divider_best_pair(ratio, series, total_min, total_max)`: `(r_top, r_bottom)` of the series with the smallest relative error of `r_bottom / (r_top + r_bottom)` and a total in range; an equal error takes the smaller total. No `_u` or `_propagate` form (a step function; see `docs/expansion/networks.md`).
- `resistor_best_pair(value, series)`: one part, two in series or two in parallel; the result is a `ResistorPair` (`kind`, `first`, `second`, `value`). An equal error takes fewer parts. No `_u` or `_propagate` form.
- `wheatstone_voltage(v_in, r1, r2, r3, r4)`: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. `wheatstone_unknown(r1, r2, r3)`: r2 r3 / r1.
- `delta_to_wye(r_ab, r_bc, r_ca)` and `wye_to_delta(r_a, r_b, r_c)`: three results. The `_u` forms give three `Uncertain` numbers; the `_propagate` forms give a `PropagatedSet` with the Jacobian (the results are correlated).
- `reactance_capacitor(frequency_hz, capacitance_f)`: 1 / (2 pi f C) in ohm. `reactance_inductor(frequency_hz, inductance_h)`: 2 pi f L in ohm.
- `impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)` and `impedance_rlc_parallel(...)`: an `Impedance` with `real`, `imag`, `magnitude` (ohm) and `phase_rad`. At resonance the series impedance is `r`. The `_u` forms give four `Uncertain` numbers (real, imag, magnitude, phase); the `_propagate` forms give a `PropagatedSet` with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.
- `rc_time_constant(r, c)`: R C in second. `rl_time_constant(inductance_h, r)`: L / R.
- `rc_charge_voltage(v_in, r, c, time_s)`: v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude.
- `rc_cutoff_hz(r, c)`: 1 / (2 pi R C). `rl_cutoff_hz(r, inductance_h)`: R / (2 pi L).
- `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).
- `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.
- `capacitor_energy_j(capacitance_f, voltage)`: C V^2 / 2. `inductor_energy_j(inductance_h, current)`: L I^2 / 2.
- `rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f)`: `(r, c)` of the series with the smallest relative error of the cutoff and `c` in range; an equal error takes the smaller `c`, then the smaller `r`. No `_u` or `_propagate` form (a step function; see `docs/expansion/reactance.md`).
- `led_resistor(v_supply, v_forward, current_a)`: (v_supply - v_forward) / current_a, in ohm. Example: `led_resistor(5.0, 2.0, 0.02)` is 150. `led_resistor_power_w(...)`: the heat in the resistor, in watt. Errors: `v_supply` not above `v_forward`, `current_a` not above 0.
- `timer_555_astable(ra, rb, c)`: `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function).
- `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.
- `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `adc_code(v_in, v_ref, bits)`: floor(v_in / v_ref 2^bits), at most 2^bits - 1; `bits` 1 to 24; `v_in` from 0 to `v_ref`; no `_u` form (a step function). `adc_voltage(code, v_ref, bits)`: code / 2^bits v_ref, the lower edge of the code; `adc_voltage_u(code, v_ref, bits)` takes a `Measured` `v_ref`; `adc_voltage_propagate(code, bits, values, std_devs, correlation)` takes one value.
- `battery_life_h(capacity_ah, current_a)`: capacity_ah / current_a in hour, an ideal value.

## Release notes

- First release: the C interface as an `iso_c_binding` module, plain routines for the functions with numbers only, status codes.

## Source

https://github.com/ricemath/ricemath-circuits/tree/main/fortran

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
