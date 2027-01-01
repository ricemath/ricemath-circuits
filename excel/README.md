# Ricemath circuits for Excel

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas as Excel functions. Each function sits in the namespace `RICEMATH.CIRCUITS`.
Type `=RICEMATH.CIRCUITS.RC_CUTOFF_HZ(` in a cell and Excel shows the inputs. The maths runs inside the add-in on
your computer. No data leaves the workbook.

## What it does

The library gives the value of a part from its colour bands or its mark, the nearest standard value (E3 to E192),
dividers, filters, reactance, impedance, 555 timers, LED resistors, decibels and more. All values are plain numbers
in SI units: ohm, farad, henry, volt, ampere, watt, hertz, second.

## Install

1. Build the add-in files with `npm install` and `npm run check` in this folder. The check needs TypeScript and eslint.
2. Put `functions.json`, `manifest.xml` and the built `dist/functions.js` on a web server that Excel can reach over HTTPS.
3. In Excel choose Insert, Add-ins, My Add-ins, Upload My Add-in, and pick `manifest.xml`.

## Example

Cell `A1` holds `=RICEMATH.CIRCUITS.RC_CUTOFF_HZ(1000, 0.0000001)`. The cell shows the cutoff of a 1 kohm and
100 nF filter:

```text
1591.5494309189537
```

A function with more than one result gives a row of cells. `=RICEMATH.CIRCUITS.RESISTOR_COLOR_CODE(4700, 5, 4)`
fills four cells:

```text
yellow  violet  red  gold
```

A range works as a list: `=RICEMATH.CIRCUITS.PARALLEL(A1:A2)` with 100 and 100 in the cells gives `50`.

## Errors

A cell that shows an error has a message with the name of the input.

- `#VALUE!`: an input has the wrong kind, for example text where a number is needed, or a series name that is
  not E3, E6, E12, E24, E48, E96 or E192.
- `#NUM!`: the input is a number, but the library refuses it, for example a negative resistance. The message
  gives the input name and the reason, such as `r: must be above 0`.

## Functions

Inputs are in the order shown. A range input takes a column or a row of cells.

<!-- functions:begin (written by tools/gen_excel.py) -->
| Function | Inputs | Result |
| --- | --- | --- |
| `ADC_CODE` | `v_in`, `v_ref`, `bits` | one value. floor(v_in / v_ref 2^bits), at most 2^bits - 1; bits 1 to 24; v_in from 0 to v_ref; no _u form (a step function) |
| `ADC_VOLTAGE` | `code`, `v_ref`, `bits` | one value. code / 2^bits v_ref, the lower edge of the code |
| `AMPLITUDE_RATIO_FROM_DB` | `db` | one value. the inverses |
| `AWG_AREA_MM2` | `gauge` | one value. gauge -3 (4/0) to 60; 1/0 is 0 |
| `AWG_DIAMETER_MM` | `gauge` | one value. gauge -3 (4/0) to 60; 1/0 is 0 |
| `AWG_FROM_DIAMETER_MM` | `diameter_mm` | one value. the fractional gauge |
| `BANDWIDTH_HZ` | `center_hz`, `q` | one value. center_hz / q |
| `BATTERY_LIFE_H` | `capacity_ah`, `current_a` | one value. capacity_ah / current_a in hour, an ideal value |
| `CAPACITOR_ENERGY_J` | `capacitance_f`, `voltage` | one value. C V^2 / 2 |
| `CAPACITOR_FROM_MARK` | `text` | one value. picofarad from 47, 104, 4n7, 4p7, 4u7 |
| `CAPACITORS_PARALLEL` | `values` | one value. sum, or one over the sum of the reciprocals |
| `CAPACITORS_SERIES` | `values` | one value. sum, or one over the sum of the reciprocals |
| `CURRENT_DIVIDER` | `i_in`, `r_branch`, `r_other` | one value. the current in r_branch: i_in r_other / (r_branch + r_other) |
| `DB_FROM_AMPLITUDE_RATIO` | `ratio` | one value. 20 log10 |
| `DB_FROM_POWER_RATIO` | `ratio` | one value. 10 log10 |
| `DBM_FROM_WATT` | `watt` | one value. see the list of the library |
| `DELTA_TO_WYE` | `r_ab`, `r_bc`, `r_ca` | an array (a row). three results |
| `DIVIDER_BEST_PAIR` | `ratio`, `series`, `total_min`, `total_max` | an array (a row). (r_top, r_bottom) of the series with the smallest relative error of r_bottom / (r_top + r_bottom) and a total in range; an equal error takes the smaller total |
| `DIVIDER_FROM_E_SERIES` | `v_in`, `v_out`, `series`, `total_min`, `total_max` | an array (a row). see the list of the library |
| `E_SERIES_ABOVE` | `value`, `series` | one value. the smallest series value at least value |
| `E_SERIES_BELOW` | `value`, `series` | one value. the largest series value at most value |
| `E_SERIES_VALUES` | `series` | an array (a row). the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192 |
| `IDENTITY` | `value` | one value. returns the input unchanged, including signed zero and non-finite values |
| `IMPEDANCE_RLC_PARALLEL` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | an array (a row). an Impedance with real, imag, magnitude (ohm) and phase_rad |
| `IMPEDANCE_RLC_SERIES` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | an array (a row). an Impedance with real, imag, magnitude (ohm) and phase_rad |
| `INDUCTOR_ENERGY_J` | `inductance_h`, `current` | one value. L I^2 / 2 |
| `IS_E_SERIES` | `value`, `series` | one value. true when value is a series value in some decade |
| `LC_RESONANCE_HZ` | `inductance_h`, `capacitance_f` | one value. 1 / (2 pi sqrt(L C)) |
| `LED_RESISTOR` | `v_supply`, `v_forward`, `current_a` | one value. (v_supply - v_forward) / current_a, in ohm |
| `LED_RESISTOR_FROM_E_SERIES` | `v_supply`, `v_forward`, `current_a`, `leds_in_series`, `series` | an array (a row). see the list of the library |
| `LED_RESISTOR_POWER_W` | `v_supply`, `v_forward`, `current_a` | one value. the heat in the resistor, in watt |
| `NEAREST_E_SERIES` | `value`, `series` | one value. the series value nearest by ratio |
| `OHMS_LAW_CURRENT` | `voltage`, `resistance` | one value. V / R (A) |
| `OHMS_LAW_RESISTANCE` | `voltage`, `current` | one value. V / I (ohm) |
| `OHMS_LAW_VOLTAGE` | `current`, `resistance` | one value. I R (V) |
| `OPAMP_BANDWIDTH_HZ` | `gain_bandwidth_hz`, `noise_gain` | one value. gain_bandwidth_hz / noise_gain |
| `OPAMP_GAIN_INVERTING` | `r_f`, `r_in` | one value. -r_f / r_in |
| `OPAMP_GAIN_NONINVERTING` | `r_f`, `r_g` | one value. 1 + r_f / r_g |
| `OPAMP_OUTPUT_DIFFERENCE` | `gain`, `v_plus`, `v_minus` | one value. gain (v_plus - v_minus), not clipped to the supply |
| `PARALLEL` | `values` | one value. sum, or one over the sum of the reciprocals |
| `POWER_FROM_CURRENT` | `current`, `resistance` | one value. I^2 R (W) |
| `POWER_FROM_VOLTAGE` | `voltage`, `resistance` | one value. V^2 / R (W) |
| `POWER_RATIO_FROM_DB` | `db` | one value. the inverses |
| `QUALITY_FACTOR_PARALLEL` | `r`, `inductance_h`, `capacitance_f` | one value. R sqrt(C / L) |
| `QUALITY_FACTOR_SERIES` | `r`, `inductance_h`, `capacitance_f` | one value. sqrt(L / C) / R |
| `RC_CHARGE_VOLTAGE` | `v_in`, `r`, `c`, `time_s` | one value. v_in (1 - exp(-t / (R C))) |
| `RC_CUTOFF_HZ` | `r`, `c` | one value. 1 / (2 pi R C) |
| `RC_DISCHARGE_VOLTAGE` | `v_start`, `r`, `c`, `time_s` | one value. v_start exp(-t / (R C)) |
| `RC_HIGHPASS_GAIN` | `frequency_hz`, `r`, `c` | one value. the gain, 1 / sqrt(2) at the cutoff |
| `RC_HIGHPASS_PHASE_RAD` | `frequency_hz`, `r`, `c` | one value. see the list of the library |
| `RC_LOWPASS_GAIN` | `frequency_hz`, `r`, `c` | one value. the gain, 1 / sqrt(2) at the cutoff |
| `RC_LOWPASS_PHASE_RAD` | `frequency_hz`, `r`, `c` | one value. see the list of the library |
| `RC_PAIR_FOR_CUTOFF` | `frequency_hz`, `series`, `c_min_f`, `c_max_f` | an array (a row). (r, c) of the series with the smallest relative error of the cutoff and c in range; an equal error takes the smaller c, then the smaller r |
| `RC_TIME_CONSTANT` | `r`, `c` | one value. R C in second |
| `RC_TIME_TO_VOLTAGE` | `v_in`, `r`, `c`, `v_target` | one value. the time to charge from 0 V to v_target, -R C ln(1 - v_target / v_in); v_target must be below v_in in magnitude |
| `REACTANCE_CAPACITOR` | `frequency_hz`, `capacitance_f` | one value. 1 / (2 pi f C) in ohm |
| `REACTANCE_INDUCTOR` | `frequency_hz`, `inductance_h` | one value. 2 pi f L in ohm |
| `RESISTOR_BEST_PAIR` | `value`, `series` | an array (a row). one part, two in series or two in parallel; the result is a ResistorPair (kind, first, second, value) |
| `RESISTOR_COLOR_CODE` | `value`, `tolerance_percent`, `bands` | an array (a row). the bands (3, 4 or 5) of an exact value; reading them gives the value back |
| `RESISTOR_FROM_COLORS` | `bands` | an array (a row). value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands |
| `RESISTOR_FROM_MARK` | `text` | one value. ohm from 472, 4702, 4R7, 4K7, 4M7 |
| `RL_CUTOFF_HZ` | `r`, `inductance_h` | one value. R / (2 pi L) |
| `RL_TIME_CONSTANT` | `inductance_h`, `r` | one value. L / R |
| `SERIES` | `values` | one value. sum, or one over the sum of the reciprocals |
| `SERIES_TOLERANCE_PERCENT` | `series` | one value. usual tolerance in percent (E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; E3 gives an error because no free source gives its value; data in spec/e_series.tsv) |
| `TIMER_555_ASTABLE` | `ra`, `rb`, `c` | an array (a row). Astable555 with time_high_s ln 2 (ra + rb) c, time_low_s ln 2 rb c, period_s (the sum), frequency_hz and duty (above 1/2) |
| `TIMER_555_MONOSTABLE` | `r`, `c` | one value. ln 3 r c |
| `TIMER_555_PARTS` | `frequency_hz`, `duty`, `series`, `c` | an array (a row). (ra, rb) of the series nearest to the ideal values, for a duty above 1/2 and below 1; no _u form (a step function) |
| `TOLERANCE` | `value`, `percent` | an array (a row). a part with a tolerance as a Measured number |
| `VOLTAGE_DIVIDER` | `v_in`, `r_top`, `r_bottom` | one value. v_in r_bottom / (r_top + r_bottom) |
| `VOLTAGE_DIVIDER_LOADED` | `v_in`, `r_top`, `r_bottom`, `r_load` | one value. the divider with a load across r_bottom |
| `WATT_FROM_DBM` | `dbm` | one value. see the list of the library |
| `WHEATSTONE_UNKNOWN` | `r1`, `r2`, `r3` | one value. r2 r3 / r1 |
| `WHEATSTONE_VOLTAGE` | `v_in`, `r1`, `r2`, `r3`, `r4` | one value. v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4 |
| `WIRE_RESISTANCE` | `length_m`, `area_m2`, `resistivity_ohm_m` | one value. rho L / A, the resistivity is an argument |
| `WIRE_VOLTAGE_DROP` | `current_a`, `length_m`, `area_mm2`, `resistivity_ohm_m`, `v_supply`, `circuit` | an array (a row). see the list of the library |
| `WYE_TO_DELTA` | `r_a`, `r_b`, `r_c` | an array (a row). three results |

Functions that Excel cannot call, with the reason:

- uses a JavaScript number form; worksheet cells use the plain double-precision function, and do not carry bigint or exact fraction records: `adc_code_f32`, `adc_code_i64`, `adc_code_ratio`, `adc_voltage_f32`, `adc_voltage_i64`, `adc_voltage_ratio`, `amplitude_ratio_from_db_f32`, `amplitude_ratio_from_db_i64`, `amplitude_ratio_from_db_ratio`, `awg_area_mm2_f32`, `awg_diameter_mm_f32`, `awg_from_diameter_mm_f32`, `awg_from_diameter_mm_i64`, `awg_from_diameter_mm_ratio`, `bandwidth_hz_f32`, `bandwidth_hz_i64`, `bandwidth_hz_ratio`, `battery_life_h_f32`, `battery_life_h_i64`, `battery_life_h_ratio`, `capacitor_energy_j_f32`, `capacitor_energy_j_i64`, `capacitor_energy_j_ratio`, `capacitor_from_mark_f32`, `capacitors_parallel_f32`, `capacitors_parallel_i64`, `capacitors_parallel_ratio`, `capacitors_series_f32`, `capacitors_series_i64`, `capacitors_series_ratio`, `current_divider_f32`, `current_divider_i64`, `current_divider_ratio`, `db_from_amplitude_ratio_f32`, `db_from_amplitude_ratio_i64`, `db_from_amplitude_ratio_ratio`, `db_from_power_ratio_f32`, `db_from_power_ratio_i64`, `db_from_power_ratio_ratio`, `dbm_from_watt_f32`, `dbm_from_watt_i64`, `dbm_from_watt_ratio`, `delta_to_wye_f32`, `delta_to_wye_i64`, `delta_to_wye_ratio`, `divider_best_pair_f32`, `divider_best_pair_i64`, `divider_best_pair_ratio`, `divider_from_e_series_f32`, `divider_from_e_series_i64`, `divider_from_e_series_ratio`, `e_series_above_f32`, `e_series_above_i64`, `e_series_above_ratio`, `e_series_below_f32`, `e_series_below_i64`, `e_series_below_ratio`, `identity_f32`, `identity_i64`, `identity_ratio`, `impedance_rlc_parallel_f32`, `impedance_rlc_parallel_i64`, `impedance_rlc_parallel_ratio`, `impedance_rlc_series_f32`, `impedance_rlc_series_i64`, `impedance_rlc_series_ratio`, `inductor_energy_j_f32`, `inductor_energy_j_i64`, `inductor_energy_j_ratio`, `is_e_series_i64`, `is_e_series_ratio`, `lc_resonance_hz_f32`, `lc_resonance_hz_i64`, `lc_resonance_hz_ratio`, `led_resistor_f32`, `led_resistor_from_e_series_f32`, `led_resistor_from_e_series_i64`, `led_resistor_from_e_series_ratio`, `led_resistor_i64`, `led_resistor_power_w_f32`, `led_resistor_power_w_i64`, `led_resistor_power_w_ratio`, `led_resistor_ratio`, `nearest_e_series_f32`, `nearest_e_series_i64`, `nearest_e_series_ratio`, `ohms_law_current_f32`, `ohms_law_current_i64`, `ohms_law_current_ratio`, `ohms_law_resistance_f32`, `ohms_law_resistance_i64`, `ohms_law_resistance_ratio`, `ohms_law_voltage_f32`, `ohms_law_voltage_i64`, `ohms_law_voltage_ratio`, `opamp_bandwidth_hz_f32`, `opamp_bandwidth_hz_i64`, `opamp_bandwidth_hz_ratio`, `opamp_gain_inverting_f32`, `opamp_gain_inverting_i64`, `opamp_gain_inverting_ratio`, `opamp_gain_noninverting_f32`, `opamp_gain_noninverting_i64`, `opamp_gain_noninverting_ratio`, `opamp_output_difference_f32`, `opamp_output_difference_i64`, `opamp_output_difference_ratio`, `parallel_f32`, `parallel_i64`, `parallel_ratio`, `power_from_current_f32`, `power_from_current_i64`, `power_from_current_ratio`, `power_from_voltage_f32`, `power_from_voltage_i64`, `power_from_voltage_ratio`, `power_ratio_from_db_f32`, `power_ratio_from_db_i64`, `power_ratio_from_db_ratio`, `quality_factor_parallel_f32`, `quality_factor_parallel_i64`, `quality_factor_parallel_ratio`, `quality_factor_series_f32`, `quality_factor_series_i64`, `quality_factor_series_ratio`, `rc_charge_voltage_f32`, `rc_charge_voltage_i64`, `rc_charge_voltage_ratio`, `rc_cutoff_hz_f32`, `rc_cutoff_hz_i64`, `rc_cutoff_hz_ratio`, `rc_discharge_voltage_f32`, `rc_discharge_voltage_i64`, `rc_discharge_voltage_ratio`, `rc_highpass_gain_f32`, `rc_highpass_gain_i64`, `rc_highpass_gain_ratio`, `rc_highpass_phase_rad_f32`, `rc_highpass_phase_rad_i64`, `rc_highpass_phase_rad_ratio`, `rc_lowpass_gain_f32`, `rc_lowpass_gain_i64`, `rc_lowpass_gain_ratio`, `rc_lowpass_phase_rad_f32`, `rc_lowpass_phase_rad_i64`, `rc_lowpass_phase_rad_ratio`, `rc_pair_for_cutoff_f32`, `rc_pair_for_cutoff_i64`, `rc_pair_for_cutoff_ratio`, `rc_time_constant_f32`, `rc_time_constant_i64`, `rc_time_constant_ratio`, `rc_time_to_voltage_f32`, `rc_time_to_voltage_i64`, `rc_time_to_voltage_ratio`, `reactance_capacitor_f32`, `reactance_capacitor_i64`, `reactance_capacitor_ratio`, `reactance_inductor_f32`, `reactance_inductor_i64`, `reactance_inductor_ratio`, `resistor_best_pair_f32`, `resistor_best_pair_i64`, `resistor_best_pair_ratio`, `resistor_color_code_f32`, `resistor_color_code_i64`, `resistor_color_code_ratio`, `resistor_from_mark_f32`, `rl_cutoff_hz_f32`, `rl_cutoff_hz_i64`, `rl_cutoff_hz_ratio`, `rl_time_constant_f32`, `rl_time_constant_i64`, `rl_time_constant_ratio`, `series_f32`, `series_i64`, `series_ratio`, `series_tolerance_percent_f32`, `timer_555_astable_f32`, `timer_555_astable_i64`, `timer_555_astable_ratio`, `timer_555_monostable_f32`, `timer_555_monostable_i64`, `timer_555_monostable_ratio`, `timer_555_parts_f32`, `timer_555_parts_i64`, `timer_555_parts_ratio`, `tolerance_f32`, `tolerance_i64`, `tolerance_ratio`, `voltage_divider_f32`, `voltage_divider_i64`, `voltage_divider_loaded_f32`, `voltage_divider_loaded_i64`, `voltage_divider_loaded_ratio`, `voltage_divider_ratio`, `watt_from_dbm_f32`, `watt_from_dbm_i64`, `watt_from_dbm_ratio`, `wheatstone_unknown_f32`, `wheatstone_unknown_i64`, `wheatstone_unknown_ratio`, `wheatstone_voltage_f32`, `wheatstone_voltage_i64`, `wheatstone_voltage_ratio`, `wire_resistance_f32`, `wire_resistance_i64`, `wire_resistance_ratio`, `wye_to_delta_f32`, `wye_to_delta_i64`, `wye_to_delta_ratio`
- takes a group of values with standard deviations and a correlation: `adc_voltage_propagate`, `amplitude_ratio_from_db_propagate`, `awg_from_diameter_mm_propagate`, `bandwidth_hz_propagate`, `battery_life_h_propagate`, `capacitor_energy_j_propagate`, `current_divider_propagate`, `db_from_amplitude_ratio_propagate`, `db_from_power_ratio_propagate`, `dbm_from_watt_propagate`, `delta_to_wye_propagate`, `e_series_above_propagate`, `e_series_below_propagate`, `impedance_rlc_parallel_propagate`, `impedance_rlc_series_propagate`, `inductor_energy_j_propagate`, `lc_resonance_hz_propagate`, `led_resistor_power_w_propagate`, `led_resistor_propagate`, `nearest_e_series_propagate`, `ohms_law_current_propagate`, `ohms_law_resistance_propagate`, `ohms_law_voltage_propagate`, `opamp_bandwidth_hz_propagate`, `opamp_gain_inverting_propagate`, `opamp_gain_noninverting_propagate`, `opamp_output_difference_propagate`, `power_from_current_propagate`, `power_from_voltage_propagate`, `power_ratio_from_db_propagate`, `quality_factor_parallel_propagate`, `quality_factor_series_propagate`, `rc_charge_voltage_propagate`, `rc_cutoff_hz_propagate`, `rc_discharge_voltage_propagate`, `rc_highpass_gain_propagate`, `rc_highpass_phase_rad_propagate`, `rc_lowpass_gain_propagate`, `rc_lowpass_phase_rad_propagate`, `rc_time_constant_propagate`, `rc_time_to_voltage_propagate`, `reactance_capacitor_propagate`, `reactance_inductor_propagate`, `resistor_color_code_propagate`, `rl_cutoff_hz_propagate`, `rl_time_constant_propagate`, `timer_555_astable_propagate`, `timer_555_monostable_propagate`, `voltage_divider_loaded_propagate`, `voltage_divider_propagate`, `watt_from_dbm_propagate`, `wheatstone_unknown_propagate`, `wheatstone_voltage_propagate`, `wire_resistance_propagate`, `wye_to_delta_propagate`
- takes a number with a standard deviation: `adc_voltage_u`, `amplitude_ratio_from_db_u`, `awg_from_diameter_mm_u`, `bandwidth_hz_u`, `battery_life_h_u`, `capacitor_energy_j_u`, `current_divider_u`, `db_from_amplitude_ratio_u`, `db_from_power_ratio_u`, `dbm_from_watt_u`, `delta_to_wye_u`, `e_series_above_u`, `e_series_below_u`, `impedance_rlc_parallel_u`, `impedance_rlc_series_u`, `inductor_energy_j_u`, `lc_resonance_hz_u`, `led_resistor_power_w_u`, `led_resistor_u`, `nearest_e_series_u`, `ohms_law_current_u`, `ohms_law_resistance_u`, `ohms_law_voltage_u`, `opamp_bandwidth_hz_u`, `opamp_gain_inverting_u`, `opamp_gain_noninverting_u`, `opamp_output_difference_u`, `power_from_current_u`, `power_from_voltage_u`, `power_ratio_from_db_u`, `quality_factor_parallel_u`, `quality_factor_series_u`, `rc_charge_voltage_u`, `rc_cutoff_hz_u`, `rc_discharge_voltage_u`, `rc_highpass_gain_u`, `rc_highpass_phase_rad_u`, `rc_lowpass_gain_u`, `rc_lowpass_phase_rad_u`, `rc_time_constant_u`, `rc_time_to_voltage_u`, `reactance_capacitor_u`, `reactance_inductor_u`, `resistor_color_code_u`, `rl_cutoff_hz_u`, `rl_time_constant_u`, `timer_555_astable_u`, `timer_555_monostable_u`, `voltage_divider_loaded_u`, `voltage_divider_u`, `watt_from_dbm_u`, `wheatstone_unknown_u`, `wheatstone_voltage_u`, `wire_resistance_u`, `wire_voltage_drop_u`, `wye_to_delta_u`
- takes numbers with standard deviations: `capacitors_parallel_u`, `capacitors_series_u`, `parallel_u`, `series_u`
- requires a caller-owned double output buffer and a first-error row index: `db_from_power_ratio_batch`, `lc_resonance_hz_batch`, `led_resistor_batch`, `ohms_law_voltage_batch`, `rc_cutoff_hz_batch`, `voltage_divider_batch`
- takes whole numbers beyond 2^53: `parallel_exact`
<!-- functions:end -->

Names of the input and result in the table follow `docs/pages/functions.md`. Functions with the forms `_u` and
`_propagate` take a number with a standard deviation. Excel cannot pass such a pair in one cell, so these
functions are not in the add-in; the plain form of each is.

## Release notes

- 0.1.0: first version. Plain forms of the library functions as Excel custom functions, with `#VALUE!` and `#NUM!`
  errors that name the input.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
