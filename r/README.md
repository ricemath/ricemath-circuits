# ricemathcircuits

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

Everyday electronics formulas for R: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result. The code is the Rust library `ricemath-circuits`, called through its C interface.


## Install

Install from the source folder. You need R 4.0 or newer, GNU make and a C compiler.

```sh
R CMD INSTALL r
```

The package links the static C library of the library, built with `cargo build -p ricemath-circuits-capi`. To use another build, set `RICEMATH_CIRCUITS_INCLUDE` (the folder of `ricemath_circuits.h`) and `RICEMATH_CIRCUITS_LIB` (the path of the `.a` file) before you install.

## Example

```r
library(ricemathcircuits)

print(rc_cutoff_hz(r = 10000, c = 1e-8))
print(resistor_color_code(value = 4700, tolerance_percent = 5, bands = 4))
str(bandwidth_hz_u(center_hz = c(1000, 10), q = c(5, 0.1)))
err <- tryCatch(rc_cutoff_hz(r = -1, c = 1e-8), error = function(e) e)
print(c(err$kind, err$name, err$reason))
```

Output:

```text
[1] 1591.549
[1] "yellow" "violet" "red"    "gold"  
List of 3
 $ value  : num 200
 $ std_dev: num 4.47
 $ warning: chr "none"
[1] "invalid"         "r"               "must be above 0"
```

## Values

- Each function has the name of the library function, and its argument names are the library argument names. Units are volt, ohm, farad, henry, hertz, second and watt.
- A number is a numeric of length one. A result is a number, a logical, a complex number (an impedance), a character vector (colours) or a list.
- A list of numbers is a numeric vector. A series is `"E3"`, `"E6"`, `"E12"`, `"E24"`, `"E48"`, `"E96"` or `"E192"`. A colour is a name such as `"red"`, or `"none"`. Text (`resistor_from_mark`) is one string.
- A value with a tolerance is a pair `c(value, std_dev)`. A function that ends in `_u` takes such pairs and gives `list(value, std_dev, warning)`; the warning is `"none"`, `"near_limit"` or `"outside_calibration"`.
- A function that ends in `_propagate` takes `values`, `std_devs` and an optional `correlation` (an n by n matrix, or a flat vector row by row). It gives `list(result, gradient)`.
- A function with several results returns a named list in the order of the table below.
- `parallel_exact` gives `list(numerator, denominator)`. A whole number larger than 2^53 does not fit and is refused.
- The identity function is `circuits_identity`, so that it does not hide `identity` of base R.
- The functions use no global state.

## Errors

A rejected input stops with an error of class `ricemath_circuits_error`. When a number does not fit, the class is also `ricemath_circuits_overflow_error`. Catch it with `tryCatch`. The error has:

- `kind`: `"invalid"` (a value outside its range, or a name that is not known), `"length"` (a list of the wrong size), `"overflow"`, `"null"` or `"internal"` (a fault of the library).
- `name`: the name of the argument.
- `reason`: the rule, in plain words.

R does not stop; the next call works as usual.

## Functions

Every function of the library is listed, with its `_u` and `_propagate` forms. For each function the help page (`?name`) gives the units and the valid input. A value of a part is in ohm, farad or henry, from 1e-12 to 1e15. A function with a real input has the plain form, a `_u` form and a `_propagate` form.

<!-- functions:begin (written by tools/gen_r.py) -->
| Function | Arguments | Result |
| --- | --- | --- |
| `adc_code` | `v_in, v_ref, bits` | a whole number |
| `adc_voltage` | `code, v_ref, bits` | a number |
| `adc_voltage_propagate` | `code, bits, values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `adc_voltage_u` | `code, v_ref, bits` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `amplitude_ratio_from_db` | `db` | a number |
| `amplitude_ratio_from_db_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `amplitude_ratio_from_db_u` | `db` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `awg_area_mm2` | `gauge` | a number |
| `awg_diameter_mm` | `gauge` | a number |
| `awg_from_diameter_mm` | `diameter_mm` | a number |
| `awg_from_diameter_mm_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `awg_from_diameter_mm_u` | `diameter_mm` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `bandwidth_hz` | `center_hz, q` | a number |
| `bandwidth_hz_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `bandwidth_hz_u` | `center_hz, q` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `battery_life_h` | `capacity_ah, current_a` | a number |
| `battery_life_h_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `battery_life_h_u` | `capacity_ah, current_a` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `capacitor_energy_j` | `capacitance_f, voltage` | a number |
| `capacitor_energy_j_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `capacitor_energy_j_u` | `capacitance_f, voltage` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `capacitor_from_mark` | `text` | a number |
| `capacitors_parallel` | `values` | a number |
| `capacitors_parallel_u` | `values` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `capacitors_series` | `values` | a number |
| `capacitors_series_u` | `values` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `current_divider` | `i_in, r_branch, r_other` | a number |
| `current_divider_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `current_divider_u` | `i_in, r_branch, r_other` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `db_from_amplitude_ratio` | `ratio` | a number |
| `db_from_amplitude_ratio_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `db_from_amplitude_ratio_u` | `ratio` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `db_from_power_ratio` | `ratio` | a number |
| `db_from_power_ratio_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `db_from_power_ratio_u` | `ratio` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `dbm_from_watt` | `watt` | a number |
| `dbm_from_watt_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `dbm_from_watt_u` | `watt` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `delta_to_wye` | `r_ab, r_bc, r_ca` | a numeric vector |
| `delta_to_wye_propagate` | `values, std_devs, correlation` | a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector |
| `delta_to_wye_u` | `r_ab, r_bc, r_ca` | a list of list(value, std_dev, warning) |
| `divider_best_pair` | `ratio, series, total_min, total_max` | a named list: top: a number; bottom: a number |
| `divider_from_e_series` | `v_in, v_out, series, total_min, total_max` | c(r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm) |
| `e_series_above` | `value, series` | a number |
| `e_series_above_propagate` | `series, values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `e_series_above_u` | `value, series` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `e_series_below` | `value, series` | a number |
| `e_series_below_propagate` | `series, values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `e_series_below_u` | `value, series` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `e_series_values` | `series` | an integer vector |
| `circuits_identity` | `value` | a number |
| `impedance_rlc_parallel` | `frequency_hz, r, inductance_h, capacitance_f` | a complex number (real, imag) |
| `impedance_rlc_parallel_propagate` | `values, std_devs, correlation` | a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector |
| `impedance_rlc_parallel_u` | `frequency_hz, r, inductance_h, capacitance_f` | a list of list(value, std_dev, warning) |
| `impedance_rlc_series` | `frequency_hz, r, inductance_h, capacitance_f` | a complex number (real, imag) |
| `impedance_rlc_series_propagate` | `values, std_devs, correlation` | a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector |
| `impedance_rlc_series_u` | `frequency_hz, r, inductance_h, capacitance_f` | a list of list(value, std_dev, warning) |
| `inductor_energy_j` | `inductance_h, current` | a number |
| `inductor_energy_j_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `inductor_energy_j_u` | `inductance_h, current` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `is_e_series` | `value, series` | TRUE or FALSE |
| `lc_resonance_hz` | `inductance_h, capacitance_f` | a number |
| `lc_resonance_hz_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `lc_resonance_hz_u` | `inductance_h, capacitance_f` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `led_resistor` | `v_supply, v_forward, current_a` | a number |
| `led_resistor_from_e_series` | `v_supply, v_forward, current_a, leds_in_series, series` | c(exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency) |
| `led_resistor_power_w` | `v_supply, v_forward, current_a` | a number |
| `led_resistor_power_w_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `led_resistor_power_w_u` | `v_supply, v_forward, current_a` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `led_resistor_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `led_resistor_u` | `v_supply, v_forward, current_a` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `nearest_e_series` | `value, series` | a number |
| `nearest_e_series_propagate` | `series, values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `nearest_e_series_u` | `value, series` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `ohms_law_current` | `voltage, resistance` | a number |
| `ohms_law_current_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `ohms_law_current_u` | `voltage, resistance` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `ohms_law_resistance` | `voltage, current` | a number |
| `ohms_law_resistance_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `ohms_law_resistance_u` | `voltage, current` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `ohms_law_voltage` | `current, resistance` | a number |
| `ohms_law_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `ohms_law_voltage_u` | `current, resistance` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `opamp_bandwidth_hz` | `gain_bandwidth_hz, noise_gain` | a number |
| `opamp_bandwidth_hz_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `opamp_bandwidth_hz_u` | `gain_bandwidth_hz, noise_gain` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `opamp_gain_inverting` | `r_f, r_in` | a number |
| `opamp_gain_inverting_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `opamp_gain_inverting_u` | `r_f, r_in` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `opamp_gain_noninverting` | `r_f, r_g` | a number |
| `opamp_gain_noninverting_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `opamp_gain_noninverting_u` | `r_f, r_g` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `opamp_output_difference` | `gain, v_plus, v_minus` | a number |
| `opamp_output_difference_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `opamp_output_difference_u` | `gain, v_plus, v_minus` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `parallel` | `values` | a number |
| `parallel_exact` | `values` | list(numerator, denominator), the exact value as a fraction |
| `parallel_u` | `values` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `power_from_current` | `current, resistance` | a number |
| `power_from_current_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `power_from_current_u` | `current, resistance` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `power_from_voltage` | `voltage, resistance` | a number |
| `power_from_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `power_from_voltage_u` | `voltage, resistance` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `power_ratio_from_db` | `db` | a number |
| `power_ratio_from_db_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `power_ratio_from_db_u` | `db` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `quality_factor_parallel` | `r, inductance_h, capacitance_f` | a number |
| `quality_factor_parallel_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `quality_factor_parallel_u` | `r, inductance_h, capacitance_f` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `quality_factor_series` | `r, inductance_h, capacitance_f` | a number |
| `quality_factor_series_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `quality_factor_series_u` | `r, inductance_h, capacitance_f` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_charge_voltage` | `v_in, r, c, time_s` | a number |
| `rc_charge_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_charge_voltage_u` | `v_in, r, c, time_s` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_cutoff_hz` | `r, c` | a number |
| `rc_cutoff_hz_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_cutoff_hz_u` | `r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_discharge_voltage` | `v_start, r, c, time_s` | a number |
| `rc_discharge_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_discharge_voltage_u` | `v_start, r, c, time_s` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_highpass_gain` | `frequency_hz, r, c` | a number |
| `rc_highpass_gain_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_highpass_gain_u` | `frequency_hz, r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_highpass_phase_rad` | `frequency_hz, r, c` | a number |
| `rc_highpass_phase_rad_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_highpass_phase_rad_u` | `frequency_hz, r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_lowpass_gain` | `frequency_hz, r, c` | a number |
| `rc_lowpass_gain_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_lowpass_gain_u` | `frequency_hz, r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_lowpass_phase_rad` | `frequency_hz, r, c` | a number |
| `rc_lowpass_phase_rad_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_lowpass_phase_rad_u` | `frequency_hz, r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_pair_for_cutoff` | `frequency_hz, series, c_min_f, c_max_f` | a named list: r: a number; c: a number |
| `rc_time_constant` | `r, c` | a number |
| `rc_time_constant_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_time_constant_u` | `r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rc_time_to_voltage` | `v_in, r, c, v_target` | a number |
| `rc_time_to_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rc_time_to_voltage_u` | `v_in, r, c, v_target` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `reactance_capacitor` | `frequency_hz, capacitance_f` | a number |
| `reactance_capacitor_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `reactance_capacitor_u` | `frequency_hz, capacitance_f` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `reactance_inductor` | `frequency_hz, inductance_h` | a number |
| `reactance_inductor_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `reactance_inductor_u` | `frequency_hz, inductance_h` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `resistor_best_pair` | `value, series` | list(kind, first, second, value); kind is "single", "series" or "parallel" |
| `resistor_color_code` | `value, tolerance_percent, bands` | a character vector of colour names |
| `resistor_color_code_propagate` | `tolerance_percent, bands, values, std_devs, correlation` | a named list: colors: a character vector of colour names; result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `resistor_color_code_u` | `value, tolerance_percent, bands` | a named list: colors: a character vector of colour names; result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `resistor_from_colors` | `bands` | list(value, tolerance_percent, temp_coeff_ppm); temp_coeff_ppm is NA when there is none |
| `resistor_from_mark` | `text` | a number |
| `rl_cutoff_hz` | `r, inductance_h` | a number |
| `rl_cutoff_hz_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rl_cutoff_hz_u` | `r, inductance_h` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `rl_time_constant` | `inductance_h, r` | a number |
| `rl_time_constant_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `rl_time_constant_u` | `inductance_h, r` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `series` | `values` | a number |
| `series_tolerance_percent` | `series` | a number |
| `series_u` | `values` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `timer_555_astable` | `ra, rb, c` | c(time_high_s, time_low_s, period_s, frequency_hz, duty) |
| `timer_555_astable_propagate` | `values, std_devs, correlation` | a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector |
| `timer_555_astable_u` | `ra, rb, c` | a list of list(value, std_dev, warning) |
| `timer_555_monostable` | `r, c` | a number |
| `timer_555_monostable_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `timer_555_monostable_u` | `r, c` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `timer_555_parts` | `frequency_hz, duty, series, c` | a named list: ra: a number; rb: a number |
| `tolerance` | `value, percent` | c(value, std_dev) |
| `voltage_divider` | `v_in, r_top, r_bottom` | a number |
| `voltage_divider_loaded` | `v_in, r_top, r_bottom, r_load` | a number |
| `voltage_divider_loaded_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `voltage_divider_loaded_u` | `v_in, r_top, r_bottom, r_load` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `voltage_divider_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `voltage_divider_u` | `v_in, r_top, r_bottom` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `watt_from_dbm` | `dbm` | a number |
| `watt_from_dbm_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `watt_from_dbm_u` | `dbm` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `wheatstone_unknown` | `r1, r2, r3` | a number |
| `wheatstone_unknown_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `wheatstone_unknown_u` | `r1, r2, r3` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `wheatstone_voltage` | `v_in, r1, r2, r3, r4` | a number |
| `wheatstone_voltage_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `wheatstone_voltage_u` | `v_in, r1, r2, r3, r4` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `wire_resistance` | `length_m, area_m2, resistivity_ohm_m` | a number |
| `wire_resistance_propagate` | `values, std_devs, correlation` | a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector |
| `wire_resistance_u` | `length_m, area_m2, resistivity_ohm_m` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `wire_voltage_drop` | `current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit` | c(resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w) |
| `wire_voltage_drop_u` | `current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit` | list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration" |
| `wye_to_delta` | `r_a, r_b, r_c` | a numeric vector |
| `wye_to_delta_propagate` | `values, std_devs, correlation` | a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector |
| `wye_to_delta_u` | `r_a, r_b, r_c` | a list of list(value, std_dev, warning) |
<!-- functions:end -->

## Release notes

- 0.1.0: first release. One R function for each function of the C interface.

## Source

The source folder is <https://github.com/ricemath/ricemath-circuits/tree/main/r>.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
