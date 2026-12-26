# ricemath-circuits for COBOL

Everyday electronics formulas for COBOL: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result. The code is the Rust library `ricemath-circuits`, called through its C interface with `CALL`. You need GnuCOBOL 3 or later (`cobc`).

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

## Install

Build the C library once, then link it to your program. The folder `cobol/copy/` has two copybooks: `RMSTATUS.cpy` (the status codes) and `RMSTRUCT.cpy` (the records). The C header is `capi/include/ricemath_circuits.h`.

```sh
cargo build --release -p ricemath-circuits-capi
cobc -x -free -fstatic-call -I cobol/copy -o myprogram myprogram.cob \
    target/release/libricemath_circuits_capi.a -lm -lpthread -ldl
```

## Example

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVIDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY RMSTATUS.
       01  NO-DETAIL   USAGE POINTER VALUE NULL.
       01  RC          PIC S9(9) COMP-5.
       01  V-IN        USAGE COMP-2.
       01  R-TOP       USAGE COMP-2.
       01  R-BOTTOM    USAGE COMP-2.
       01  V-OUT       USAGE COMP-2.
       01  SHOWN       PIC -9(4).9(4).
       PROCEDURE DIVISION.
           COMPUTE V-IN = 10
           COMPUTE R-TOP = 1000
           COMPUTE R-BOTTOM = 1000
           CALL "rm_circuits_voltage_divider" USING
               BY VALUE V-IN BY VALUE R-TOP BY VALUE R-BOTTOM
               BY REFERENCE V-OUT BY VALUE NO-DETAIL
               RETURNING RC
           IF RC = RM-CIRCUITS-OK
               MOVE V-OUT TO SHOWN
               DISPLAY "output volts: " SHOWN
           END-IF
           STOP RUN.
```

Output:

```text
output volts: 0005.0000
```

## Values

- A C `double` is `USAGE COMP-2`. A C `float` is `COMP-1`.
- A C integer has the width of the C type: `int32_t` is `PIC S9(9) COMP-5`, `uint32_t` is `PIC 9(9) COMP-5`, `size_t` is `PIC 9(18) COMP-5`.
- A number that the C function takes by value goes `BY VALUE`. An output, a list or a text goes `BY REFERENCE`.
- A list is a table of `COMP-2` items followed by its length. A text is an alphanumeric item followed by its length.
- No detail record wanted: pass a `POINTER` that holds `NULL`, `BY VALUE`.
- `RMSTRUCT.cpy` has one record for each C struct: `RM-DETAIL`, `RM-MEASURED`, `RM-UNCERTAIN`, `RM-ASTABLE555`, `RM-IMPEDANCE`, `RM-PAIR` and `RM-RESISTOR-COLORS`.

## Errors

Each function returns a status in `RETURNING`: `RM-CIRCUITS-OK` (0), `RM-CIRCUITS-INVALID` (1, a value outside its range), `RM-CIRCUITS-LENGTH` (2, a list of the wrong size), `RM-CIRCUITS-OVERFLOW` (3), `RM-CIRCUITS-NULL` (4, a missing pointer) and `RM-CIRCUITS-INTERNAL` (5, a fault of the library). The program does not stop. When you pass the `RM-DETAIL` record as the last argument, it holds the kind, the name of the argument (`RM-DETAIL-ARGUMENT`) and the rule in plain words (`RM-DETAIL-REASON`). On an error the outputs do not change.

## Functions that COBOL cannot call

- The C interface has no callback, so no function needs a `PROCEDURE-POINTER`.
- GnuCOBOL cannot pass a C struct by value. These functions take a `rm_circuits_measured_t` by value, so a COBOL program cannot call them. Use the plain form or the `_propagate` form of the same function instead:

  - `rm_circuits_adc_voltage_u`
  - `rm_circuits_amplitude_ratio_from_db_u`
  - `rm_circuits_awg_from_diameter_mm_u`
  - `rm_circuits_bandwidth_hz_u`
  - `rm_circuits_battery_life_h_u`
  - `rm_circuits_capacitor_energy_j_u`
  - `rm_circuits_current_divider_u`
  - `rm_circuits_db_from_amplitude_ratio_u`
  - `rm_circuits_db_from_power_ratio_u`
  - `rm_circuits_dbm_from_watt_u`
  - `rm_circuits_delta_to_wye_u`
  - `rm_circuits_e_series_above_u`
  - `rm_circuits_e_series_below_u`
  - `rm_circuits_impedance_rlc_parallel_u`
  - `rm_circuits_impedance_rlc_series_u`
  - `rm_circuits_inductor_energy_j_u`
  - `rm_circuits_lc_resonance_hz_u`
  - `rm_circuits_led_resistor_power_w_u`
  - `rm_circuits_led_resistor_u`
  - `rm_circuits_nearest_e_series_u`
  - `rm_circuits_ohms_law_current_u`
  - `rm_circuits_ohms_law_resistance_u`
  - `rm_circuits_ohms_law_voltage_u`
  - `rm_circuits_opamp_bandwidth_hz_u`
  - `rm_circuits_opamp_gain_inverting_u`
  - `rm_circuits_opamp_gain_noninverting_u`
  - `rm_circuits_opamp_output_difference_u`
  - `rm_circuits_power_from_current_u`
  - `rm_circuits_power_from_voltage_u`
  - `rm_circuits_power_ratio_from_db_u`
  - `rm_circuits_quality_factor_parallel_u`
  - `rm_circuits_quality_factor_series_u`
  - `rm_circuits_rc_charge_voltage_u`
  - `rm_circuits_rc_cutoff_hz_u`
  - `rm_circuits_rc_discharge_voltage_u`
  - `rm_circuits_rc_highpass_gain_u`
  - `rm_circuits_rc_highpass_phase_rad_u`
  - `rm_circuits_rc_lowpass_gain_u`
  - `rm_circuits_rc_lowpass_phase_rad_u`
  - `rm_circuits_rc_time_constant_u`
  - `rm_circuits_rc_time_to_voltage_u`
  - `rm_circuits_reactance_capacitor_u`
  - `rm_circuits_reactance_inductor_u`
  - `rm_circuits_resistor_color_code_u`
  - `rm_circuits_rl_cutoff_hz_u`
  - `rm_circuits_rl_time_constant_u`
  - `rm_circuits_timer_555_astable_u`
  - `rm_circuits_timer_555_monostable_u`
  - `rm_circuits_tolerance`
  - `rm_circuits_voltage_divider_loaded_u`
  - `rm_circuits_voltage_divider_u`
  - `rm_circuits_watt_from_dbm_u`
  - `rm_circuits_wheatstone_unknown_u`
  - `rm_circuits_wheatstone_voltage_u`
  - `rm_circuits_wire_resistance_u`
  - `rm_circuits_wire_voltage_drop_u`
  - `rm_circuits_wye_to_delta_u`

All other functions can be called with `CALL`.

## Functions

Units of a value: any unit of the part (ohm, farad, henry); valid values are 1e-12 to 1e15. Plain words for each function (the COBOL name is `rm_circuits_` followed by the name):

Each line: the plain call first, then the forms with uncertainty (`_u`, `_propagate`). Units of a value: any unit of the
part (ohm, farad, henry); valid values are 1e-12 to 1e15. This library has no settings record, so there is no `_with` form.
See [numbers with an uncertainty](../docs/guide/numbers-with-an-uncertainty.md) for the meaning of these forms.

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

The `_u` and `_propagate` forms of the three step functions have a derivative of 0. Within two standard deviations of a
step the result is `Unavailable`. Each function has a tested example in its doc comment (`cargo test --doc`).

## Networks, dividers and the best pair

Units: ohm, volt, ampere, watt, farad. Each function with a real input has `name`, `name_u` and `name_propagate`,
except where a line says otherwise. All forms refuse a value that is not finite and name the argument; each doc
comment has a tested example.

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

<!-- sources:start -->
## Sources

- `Color::digit` (definition): no work; [method](../methods/color.md#colordigit).
- `Color::from_digit` (definition): no work; [method](../methods/color.md#colorfrom_digit).
- `adc_code` (definition): no work; [method](../methods/led_timer.md#adc_code).
- `adc_voltage` (definition): no work; [method](../methods/led_timer.md#adc_voltage).
- `adc_voltage_propagate`: same as `adc_voltage`.
- `adc_voltage_u`: same as `adc_voltage`.
- `amplitude_ratio_from_db` (published): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#amplitude_ratio_from_db).
- `awg_area_mm2` (derived): National Bureau of Standards 1966, section 2.2; [method](../methods/wire.md#awg_area_mm2).
- `awg_diameter_mm` (published): National Bureau of Standards 1966, section 2.2; [method](../methods/wire.md#awg_diameter_mm).
- `awg_from_diameter_mm` (derived): National Bureau of Standards 1966, section 2.2; [method](../methods/wire.md#awg_from_diameter_mm).
- `awg_from_diameter_mm_propagate`: same as `awg_from_diameter_mm`.
- `awg_from_diameter_mm_u`: same as `awg_from_diameter_mm`.
- `bandwidth_hz` (textbook): Ling et al. 2016, eq. (15.18), section 15.5; [method](../methods/reactance.md#bandwidth_hz).
- `bandwidth_hz_propagate`: same as `bandwidth_hz`.
- `bandwidth_hz_u`: same as `bandwidth_hz`.
- `battery_life_h` (definition): no work; [method](../methods/led_timer.md#battery_life_h).
- `capacitor_energy_j` (textbook): Ling et al. 2016, eq. (8.10), section 8.3; [method](../methods/reactance.md#capacitor_energy_j).
- `capacitor_energy_j_propagate`: same as `capacitor_energy_j`.
- `capacitor_energy_j_u`: same as `capacitor_energy_j`.
- `capacitor_from_mark` (published): US Department of Defense unknown, missing; IIT Kharagpur Virtual Labs unknown, missing; NIST unknown, missing; [method](../methods/marks.md#capacitor_from_mark); not complete.
- `capacitors_parallel` (textbook): Ling et al. 2016, eq. (8.8), section 8.2; [method](../methods/network.md#capacitors_parallel).
- `capacitors_parallel_u`: same as `capacitors_parallel`.
- `capacitors_series` (textbook): Ling et al. 2016, eq. (8.7), section 8.2; [method](../methods/network.md#capacitors_series).
- `capacitors_series_u`: same as `capacitors_series`.
- `current_divider` (derived): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#current_divider).
- `current_divider_propagate`: same as `current_divider`.
- `current_divider_u`: same as `current_divider`.
- `db_from_amplitude_ratio` (published): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#db_from_amplitude_ratio).
- `db_from_power_ratio` (published): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#db_from_power_ratio).
- `dbm_from_watt` (derived): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#dbm_from_watt).
- `delta_to_wye` (derived): Ling et al. 2016, eqs. (10.2), (10.3), section 10.2; [method](../methods/network.md#delta_to_wye).
- `delta_to_wye_propagate`: same as `delta_to_wye`.
- `delta_to_wye_u`: same as `delta_to_wye`.
- `divider_best_pair` (definition): no work; [method](../methods/pairs.md#divider_best_pair).
- `divider_from_e_series` (derived): no work; [method](../methods/whole_task.md#divider_from_e_series).
- `e_series_above` (algorithm): US Department of Defense 2007, missing; US Department of Defense unknown, missing; [method](../methods/series.md#e_series_above); not complete.
- `e_series_above_propagate`: same as `e_series_above`.
- `e_series_above_u`: same as `e_series_above`.
- `e_series_below` (algorithm): US Department of Defense 2007, missing; US Department of Defense unknown, missing; [method](../methods/series.md#e_series_below); not complete.
- `e_series_below_propagate`: same as `e_series_below`.
- `e_series_below_u`: same as `e_series_below`.
- `e_series_values` (constants): US Department of Defense 2007, missing; US Department of Defense unknown, missing; [method](../methods/series.md#e_series_values); not complete.
- `identity` (definition): no work; [method](../methods/lib.md#identity).
- `impedance_rlc_parallel` (derived): Ling et al. 2016, eq. (15.11), section 15.3; [method](../methods/reactance.md#impedance_rlc_parallel).
- `impedance_rlc_parallel_propagate`: same as `impedance_rlc_parallel`.
- `impedance_rlc_parallel_u`: same as `impedance_rlc_parallel`.
- `impedance_rlc_series` (textbook): Ling et al. 2016, eq. (15.11), section 15.3; [method](../methods/reactance.md#impedance_rlc_series).
- `impedance_rlc_series_propagate`: same as `impedance_rlc_series`.
- `impedance_rlc_series_u`: same as `impedance_rlc_series`.
- `inductor_energy_j` (textbook): Ling et al. 2016, eq. (14.20), section 14.3; [method](../methods/reactance.md#inductor_energy_j).
- `inductor_energy_j_propagate`: same as `inductor_energy_j`.
- `inductor_energy_j_u`: same as `inductor_energy_j`.
- `is_e_series` (algorithm): US Department of Defense 2007, missing; US Department of Defense unknown, missing; [method](../methods/series.md#is_e_series); not complete.
- `lc_resonance_hz` (textbook): Ling et al. 2016, eq. (15.17), section 15.5; [method](../methods/reactance.md#lc_resonance_hz).
- `lc_resonance_hz_propagate`: same as `lc_resonance_hz`.
- `lc_resonance_hz_u`: same as `lc_resonance_hz`.
- `led_resistor` (derived): no work; [method](../methods/led_timer.md#led_resistor).
- `led_resistor_from_e_series` (derived): no work; [method](../methods/whole_task.md#led_resistor_from_e_series).
- `led_resistor_power_w` (derived): no work; [method](../methods/led_timer.md#led_resistor_power_w).
- `nearest_e_series` (algorithm): US Department of Defense 2007, missing; US Department of Defense unknown, missing; [method](../methods/series.md#nearest_e_series); not complete.
- `nearest_e_series_propagate`: same as `nearest_e_series`.
- `nearest_e_series_u`: same as `nearest_e_series`.
- `ohms_law_current` (textbook): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#ohms_law_current).
- `ohms_law_current_propagate`: same as `ohms_law_current`.
- `ohms_law_current_u`: same as `ohms_law_current`.
- `ohms_law_resistance` (textbook): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#ohms_law_resistance).
- `ohms_law_resistance_propagate`: same as `ohms_law_resistance`.
- `ohms_law_resistance_u`: same as `ohms_law_resistance`.
- `ohms_law_voltage` (textbook): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#ohms_law_voltage).
- `ohms_law_voltage_propagate`: same as `ohms_law_voltage`.
- `ohms_law_voltage_u`: same as `ohms_law_voltage`.
- `opamp_bandwidth_hz` (definition): no work; [method](../methods/led_timer.md#opamp_bandwidth_hz).
- `opamp_gain_inverting` (derived): no work; [method](../methods/led_timer.md#opamp_gain_inverting).
- `opamp_gain_noninverting` (derived): no work; [method](../methods/led_timer.md#opamp_gain_noninverting).
- `opamp_output_difference` (definition): no work; [method](../methods/led_timer.md#opamp_output_difference).
- `parallel` (textbook): Ling et al. 2016, eq. (10.3), section 10.2; [method](../methods/network.md#parallel).
- `parallel_exact` (derived): Ling et al. 2016, eq. (10.3), section 10.2; [method](../methods/network.md#parallel_exact).
- `parallel_u`: same as `parallel`.
- `power_from_current` (textbook): Ling et al. 2016, eq. (9.13), section 9.5; [method](../methods/network.md#power_from_current).
- `power_from_current_propagate`: same as `power_from_current`.
- `power_from_current_u`: same as `power_from_current`.
- `power_from_voltage` (textbook): Ling et al. 2016, eq. (9.13), section 9.5; [method](../methods/network.md#power_from_voltage).
- `power_from_voltage_propagate`: same as `power_from_voltage`.
- `power_from_voltage_u`: same as `power_from_voltage`.
- `power_ratio_from_db` (published): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#power_ratio_from_db).
- `quality_factor_parallel` (derived): Ling et al. 2016, eq. (15.19), section 15.5; [method](../methods/reactance.md#quality_factor_parallel).
- `quality_factor_parallel_propagate`: same as `quality_factor_parallel`.
- `quality_factor_parallel_u`: same as `quality_factor_parallel`.
- `quality_factor_series` (textbook): Ling et al. 2016, eq. (15.19), section 15.5; [method](../methods/reactance.md#quality_factor_series).
- `quality_factor_series_propagate`: same as `quality_factor_series`.
- `quality_factor_series_u`: same as `quality_factor_series`.
- `rc_charge_voltage` (textbook): Ling et al. 2016, eq. (10.8), section 10.5; [method](../methods/reactance.md#rc_charge_voltage).
- `rc_charge_voltage_propagate`: same as `rc_charge_voltage`.
- `rc_charge_voltage_u`: same as `rc_charge_voltage`.
- `rc_cutoff_hz` (derived): Ling et al. 2016, eq. (10.9), section 10.5; [method](../methods/reactance.md#rc_cutoff_hz).
- `rc_cutoff_hz_propagate`: same as `rc_cutoff_hz`.
- `rc_cutoff_hz_u`: same as `rc_cutoff_hz`.
- `rc_discharge_voltage` (textbook): Ling et al. 2016, eq. (10.11), section 10.5; [method](../methods/reactance.md#rc_discharge_voltage).
- `rc_discharge_voltage_propagate`: same as `rc_discharge_voltage`.
- `rc_discharge_voltage_u`: same as `rc_discharge_voltage`.
- `rc_highpass_gain` (derived): Ling et al. 2016, eq. (15.3), section 15.2; [method](../methods/reactance.md#rc_highpass_gain).
- `rc_highpass_gain_propagate`: same as `rc_highpass_gain`.
- `rc_highpass_gain_u`: same as `rc_highpass_gain`.
- `rc_highpass_phase_rad` (derived): Ling et al. 2016, eq. (15.3), section 15.2; [method](../methods/reactance.md#rc_highpass_phase_rad).
- `rc_highpass_phase_rad_propagate`: same as `rc_highpass_phase_rad`.
- `rc_highpass_phase_rad_u`: same as `rc_highpass_phase_rad`.
- `rc_lowpass_gain` (derived): Ling et al. 2016, eq. (15.3), section 15.2; [method](../methods/reactance.md#rc_lowpass_gain).
- `rc_lowpass_gain_propagate`: same as `rc_lowpass_gain`.
- `rc_lowpass_gain_u`: same as `rc_lowpass_gain`.
- `rc_lowpass_phase_rad` (derived): Ling et al. 2016, eq. (15.3), section 15.2; [method](../methods/reactance.md#rc_lowpass_phase_rad).
- `rc_lowpass_phase_rad_propagate`: same as `rc_lowpass_phase_rad`.
- `rc_lowpass_phase_rad_u`: same as `rc_lowpass_phase_rad`.
- `rc_pair_for_cutoff` (algorithm): no work; [method](../methods/reactance.md#rc_pair_for_cutoff); not complete.
- `rc_time_constant` (textbook): Ling et al. 2016, eq. (10.9), section 10.5; [method](../methods/reactance.md#rc_time_constant).
- `rc_time_constant_propagate`: same as `rc_time_constant`.
- `rc_time_constant_u`: same as `rc_time_constant`.
- `rc_time_to_voltage` (derived): Ling et al. 2016, eq. (10.8), section 10.5; [method](../methods/reactance.md#rc_time_to_voltage).
- `rc_time_to_voltage_propagate`: same as `rc_time_to_voltage`.
- `rc_time_to_voltage_u`: same as `rc_time_to_voltage`.
- `reactance_capacitor` (textbook): Ling et al. 2016, eq. (15.3), section 15.2; [method](../methods/reactance.md#reactance_capacitor).
- `reactance_capacitor_propagate`: same as `reactance_capacitor`.
- `reactance_capacitor_u`: same as `reactance_capacitor`.
- `reactance_inductor` (textbook): Ling et al. 2016, eq. (15.8), section 15.2; [method](../methods/reactance.md#reactance_inductor).
- `reactance_inductor_propagate`: same as `reactance_inductor`.
- `reactance_inductor_u`: same as `reactance_inductor`.
- `resistor_best_pair` (definition): Ling et al. 2016, eq. (10.2), section 10.2; Ling et al. 2016, eq. (10.3), section 10.2; [method](../methods/pairs.md#resistor_best_pair).
- `resistor_color_code` (published): US Department of Defense 2019, missing; Colorado State University unknown, missing; Ohio State University unknown, missing; [method](../methods/color.md#resistor_color_code); not complete.
- `resistor_color_code_propagate`: same as `resistor_color_code`.
- `resistor_color_code_u`: same as `resistor_color_code`.
- `resistor_from_colors` (published): US Department of Defense 2019, missing; Colorado State University unknown, missing; Ohio State University unknown, missing; [method](../methods/color.md#resistor_from_colors); not complete.
- `resistor_from_mark` (published): US Department of Defense unknown, missing; US Department of Defense unknown, missing; US Department of Defense unknown, missing; [method](../methods/marks.md#resistor_from_mark); not complete.
- `rl_cutoff_hz` (derived): Ling et al. 2016, eq. (14.25), section 14.4; [method](../methods/reactance.md#rl_cutoff_hz).
- `rl_cutoff_hz_propagate`: same as `rl_cutoff_hz`.
- `rl_cutoff_hz_u`: same as `rl_cutoff_hz`.
- `rl_time_constant` (textbook): Ling et al. 2016, eq. (14.25), section 14.4; [method](../methods/reactance.md#rl_time_constant).
- `rl_time_constant_propagate`: same as `rl_time_constant`.
- `rl_time_constant_u`: same as `rl_time_constant`.
- `series` (textbook): Ling et al. 2016, eq. (10.2), section 10.2; [method](../methods/network.md#series).
- `series_tolerance_percent` (constants): University of Notre Dame unknown, missing; US Department of Defense 2007, missing; [method](../methods/series.md#series_tolerance_percent); not complete.
- `series_u`: same as `series`.
- `timer_555_astable` (published): Texas Instruments 2026, section 6.3.2; [method](../methods/led_timer.md#timer_555_astable).
- `timer_555_astable_propagate`: same as `timer_555_astable`.
- `timer_555_astable_u`: same as `timer_555_astable`.
- `timer_555_monostable` (published): Texas Instruments 2026, section 6.3.1; [method](../methods/led_timer.md#timer_555_monostable).
- `timer_555_parts` (derived): Texas Instruments 2026, section 6.3.2; [method](../methods/led_timer.md#timer_555_parts).
- `tolerance` (published): JCGM 2008, clause 4.3.7, eq. (7); [method](../methods/uncertain.md#tolerance).
- `voltage_divider` (derived): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#voltage_divider).
- `voltage_divider_loaded` (derived): Ling et al. 2016, eq. (10.3), section 10.2; [method](../methods/network.md#voltage_divider_loaded).
- `voltage_divider_loaded_propagate`: same as `voltage_divider_loaded`.
- `voltage_divider_loaded_u`: same as `voltage_divider_loaded`.
- `voltage_divider_propagate`: same as `voltage_divider`.
- `voltage_divider_u`: same as `voltage_divider`.
- `watt_from_dbm` (derived): ITU-R 2015, section 1.2; [method](../methods/led_timer.md#watt_from_dbm).
- `wheatstone_unknown` (derived): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#wheatstone_unknown).
- `wheatstone_unknown_propagate`: same as `wheatstone_unknown`.
- `wheatstone_unknown_u`: same as `wheatstone_unknown`.
- `wheatstone_voltage` (derived): Ling et al. 2016, eq. (9.11), section 9.4; [method](../methods/network.md#wheatstone_voltage).
- `wheatstone_voltage_propagate`: same as `wheatstone_voltage`.
- `wheatstone_voltage_u`: same as `wheatstone_voltage`.
- `wire_resistance` (textbook): Ling et al. 2016, eq. (9.9), section 9.3; [method](../methods/wire.md#wire_resistance).
- `wire_resistance_propagate`: same as `wire_resistance`.
- `wire_resistance_u`: same as `wire_resistance`.
- `wire_voltage_drop` (derived): no work; [method](../methods/whole_task.md#wire_voltage_drop).
- `wire_voltage_drop_u`: same as `wire_voltage_drop`.
- `wye_to_delta` (derived): Ling et al. 2016, eqs. (10.2), (10.3), section 10.2; [method](../methods/network.md#wye_to_delta).
- `wye_to_delta_propagate`: same as `wye_to_delta`.
- `wye_to_delta_u`: same as `wye_to_delta`.
<!-- sources:end -->

## Shared measured-value types

`Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable` and `Field` are the types of the shared number crate (`ricemath_core::measured`), the same in every ricemath library. `Fraction` is exported, so `Measured::from_fraction` gives an exact input. `Measured::new` gives the shared error; `UncertainError` of this library has `From` for it.

All calls with their COBOL argument kinds (generated from the C header):

| Function | Arguments |
| --- | --- |
| `rm_circuits_adc_code` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE 9(9) COMP-5, BY REFERENCE 9(9) COMP-5, BY REFERENCE record RM-DETAIL |
| `rm_circuits_adc_voltage` | BY VALUE 9(9) COMP-5, BY VALUE COMP-2, BY VALUE 9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_adc_voltage_propagate` | BY VALUE 9(9) COMP-5, BY VALUE 9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_amplitude_ratio_from_db` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_amplitude_ratio_from_db_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_awg_area_mm2` | BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_awg_diameter_mm` | BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_awg_from_diameter_mm` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_awg_from_diameter_mm_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_bandwidth_hz` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_bandwidth_hz_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_battery_life_h` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_battery_life_h_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitor_energy_j` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitor_energy_j_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitor_from_mark` | BY REFERENCE X, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitors_parallel` | BY REFERENCE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitors_parallel_u` | BY REFERENCE record RM-MEASURED, BY VALUE 9(18) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitors_series` | BY REFERENCE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_capacitors_series_u` | BY REFERENCE record RM-MEASURED, BY VALUE 9(18) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE record RM-DETAIL |
| `rm_circuits_current_divider` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_current_divider_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_db_from_amplitude_ratio` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_db_from_amplitude_ratio_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_db_from_power_ratio` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_db_from_power_ratio_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_dbm_from_watt` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_dbm_from_watt_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_delta_to_wye` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_delta_to_wye_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_divider_best_pair` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_divider_from_e_series` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE record RM-DIVIDER_CHOICE, BY REFERENCE record RM-DETAIL |
| `rm_circuits_e_series_above` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_e_series_above_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_e_series_below` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_e_series_below_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_e_series_values` | BY VALUE S9(9) COMP-5, BY REFERENCE record UINT16, BY VALUE 9(18) COMP-5, BY REFERENCE 9(18) COMP-5, BY REFERENCE record RM-DETAIL |
| `rm_circuits_identity` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_impedance_rlc_parallel` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE record RM-IMPEDANCE, BY REFERENCE record RM-DETAIL |
| `rm_circuits_impedance_rlc_parallel_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_impedance_rlc_series` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE record RM-IMPEDANCE, BY REFERENCE record RM-DETAIL |
| `rm_circuits_impedance_rlc_series_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_inductor_energy_j` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_inductor_energy_j_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_is_e_series` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE S9(9) COMP-5, BY REFERENCE record RM-DETAIL |
| `rm_circuits_lc_resonance_hz` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_lc_resonance_hz_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_led_resistor` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_led_resistor_from_e_series` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE 9(9) COMP-5, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-LED_RESISTOR_CHOICE, BY REFERENCE record RM-DETAIL |
| `rm_circuits_led_resistor_power_w` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_led_resistor_power_w_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_led_resistor_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_nearest_e_series` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_nearest_e_series_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_current` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_current_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_resistance` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_resistance_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_ohms_law_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_bandwidth_hz` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_bandwidth_hz_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_gain_inverting` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_gain_inverting_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_gain_noninverting` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_gain_noninverting_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_output_difference` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_opamp_output_difference_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_parallel` | BY REFERENCE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_parallel_exact` | BY REFERENCE record UINT64, BY VALUE 9(18) COMP-5, BY REFERENCE record UINT64, BY REFERENCE record UINT64, BY REFERENCE record RM-DETAIL |
| `rm_circuits_parallel_u` | BY REFERENCE record RM-MEASURED, BY VALUE 9(18) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_from_current` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_from_current_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_from_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_from_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_ratio_from_db` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_power_ratio_from_db_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_quality_factor_parallel` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_quality_factor_parallel_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_quality_factor_series` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_quality_factor_series_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_charge_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_charge_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_cutoff_hz` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_cutoff_hz_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_discharge_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_discharge_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_highpass_gain` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_highpass_gain_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_highpass_phase_rad` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_highpass_phase_rad_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_lowpass_gain` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_lowpass_gain_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_lowpass_phase_rad` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_lowpass_phase_rad_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_pair_for_cutoff` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_time_constant` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_time_constant_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_time_to_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rc_time_to_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_reactance_capacitor` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_reactance_capacitor_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_reactance_inductor` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_reactance_inductor_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_resistor_best_pair` | BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-PAIR, BY REFERENCE record RM-DETAIL |
| `rm_circuits_resistor_color_code` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE S9(9) COMP-5, BY REFERENCE record RM-DETAIL |
| `rm_circuits_resistor_color_code_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY VALUE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE S9(9) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_resistor_from_colors` | BY REFERENCE S9(9) COMP-5, BY VALUE 9(18) COMP-5, BY REFERENCE record RM-RESISTOR_COLORS, BY REFERENCE record RM-DETAIL |
| `rm_circuits_resistor_from_mark` | BY REFERENCE X, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rl_cutoff_hz` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rl_cutoff_hz_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rl_time_constant` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_rl_time_constant_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_series` | BY REFERENCE COMP-2, BY VALUE 9(18) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_series_tolerance_percent` | BY VALUE S9(9) COMP-5, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_series_u` | BY REFERENCE record RM-MEASURED, BY VALUE 9(18) COMP-5, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE record RM-DETAIL |
| `rm_circuits_timer_555_astable` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE record RM-ASTABLE555, BY REFERENCE record RM-DETAIL |
| `rm_circuits_timer_555_astable_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_timer_555_monostable` | BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_timer_555_monostable_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_timer_555_parts` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_voltage_divider` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_voltage_divider_loaded` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_voltage_divider_loaded_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_voltage_divider_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_watt_from_dbm` | BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_watt_from_dbm_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wheatstone_unknown` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wheatstone_unknown_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wheatstone_voltage` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wheatstone_voltage_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wire_resistance` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wire_resistance_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wire_voltage_drop` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE S9(9) COMP-5, BY REFERENCE record RM-WIRE_VOLTAGE_DROP, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wye_to_delta` | BY VALUE COMP-2, BY VALUE COMP-2, BY VALUE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |
| `rm_circuits_wye_to_delta_propagate` | BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE COMP-2, BY REFERENCE record RM-UNCERTAIN, BY REFERENCE COMP-2, BY REFERENCE record RM-DETAIL |

## Release notes

- First version: copybooks, fixture replay tests and this page.

Source: https://github.com/ricemath/ricemath-circuits/tree/main/cobol

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
