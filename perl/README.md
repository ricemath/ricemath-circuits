# Math::RiceMath::Circuits for Perl

This package gives Perl the functions of the `ricemath-circuits` library: parts of electronic circuits,
such as resistors, dividers, filters, timers and converters. Each result is the same number that the Rust
library gives.

## Install

You need Perl 5.20 or newer, the module `FFI::Platypus` and the shared library of the C interface.
Build the shared library once, then install the module:

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
cd perl
cpanm --installdeps .
perl Makefile.PL && make && make test
```

The module looks for the library in the folder `target/release` of the repository. To use another place, set the
variable `RICEMATH_CIRCUITS_LIB` to the full name of the shared library.

## Example

```perl
use strict;
use warnings;
use Math::RiceMath::Circuits qw(led_resistor timer_555_astable);

# A 5 V supply, a LED of 2 V and 20 mA need a resistor of:
print led_resistor(5.0, 2.0, 0.02), " ohm\n";

# A 555 timer with 1 kOhm, 10 kOhm and 1 uF:
my $t = timer_555_astable(1000, 10000, 1e-6);
printf "%.3f Hz, duty %.4f\n", $t->{frequency_hz}, $t->{duty};
```

Output:

```text
150 ohm
68.700 Hz, duty 0.5238
```

## How to read an error

A function that refuses its input dies with an error object. The object has three parts:

- `kind`: one of `invalid`, `length`, `overflow`, `null` or `internal`.
- `name`: the name of the argument that the library refused.
- `reason`: a short text.

```perl
use Scalar::Util qw(blessed);
my $ok = eval { led_resistor(2.0, 5.0, 0.02); 1 };
if (!$ok && blessed($@)) {
    print $@->kind, " ", $@->name, ": ", $@->reason, "\n";
}
```

Output:

```text
invalid v_supply: must be above v_forward
```

An argument that is not a number is an error of kind `invalid` too.

## What each form takes

- The plain form takes numbers and gives a number. A function with several results gives a hash reference
  (`impedance_rlc_series`, `timer_555_astable`, `resistor_best_pair`, `resistor_from_colors`), an array
  reference (`delta_to_wye`, `wye_to_delta`, `e_series_values`) or a list (`divider_best_pair`,
  `rc_pair_for_cutoff`, `timer_555_parts`, `parallel_exact`).
- The `_u` form takes each measured number as `[value, std_dev]` and gives a hash reference with `value`,
  `std_dev` and `warning` (0 none, 1 near limit, 2 outside calibration).
- The `_propagate` form takes `\@values`, `\@std_devs` and a correlation matrix (a flat array reference of
  rows, or `undef`). It gives the hash of the `_u` form with `gradient` added. A function with several results
  gives `results` and `jacobian` (one row for each result).
- A list of numbers is an array reference. A series is a number: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192.
  A colour is a number: 0 black, 1 brown, 2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white,
  10 gold, 11 silver, 12 none.

## Functions

Units: ohm, farad, henry, hertz, volt, ampere, second, watt, unless a line says otherwise.
Each line gives the plain call. The forms `_u` and `_propagate` have the same name with that ending.

- `adc_code`: `adc_code(v_in, v_ref, bits)`: floor(v_in / v_ref 2^bits), at most 2^bits - 1; `bits` 1 to 24; `v_in` from 0 to `v_ref`; no `_u` form (a step function). `adc_voltage(code, v_ref, bits)`: code / 2^bits v_ref, the lower edge of the code; `adc_voltage_u(code, v_ref, bits)` takes a `Measured` `v_ref`; `adc_voltage_propagate(code, bits, values, std_devs, correlation)` takes one value.
- `adc_voltage`: `adc_code(v_in, v_ref, bits)`: floor(v_in / v_ref 2^bits), at most 2^bits - 1; `bits` 1 to 24; `v_in` from 0 to `v_ref`; no `_u` form (a step function). `adc_voltage(code, v_ref, bits)`: code / 2^bits v_ref, the lower edge of the code; `adc_voltage_u(code, v_ref, bits)` takes a `Measured` `v_ref`; `adc_voltage_propagate(code, bits, values, std_devs, correlation)` takes one value.
- `amplitude_ratio_from_db`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `awg_area_mm2`: `awg_diameter_mm(gauge)`, `awg_area_mm2(gauge)`: gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`.
- `awg_diameter_mm`: `awg_diameter_mm(gauge)`, `awg_area_mm2(gauge)`: gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`.
- `awg_from_diameter_mm`: `awg_from_diameter_mm(diameter_mm)`: the fractional gauge. Forms: `_u`, `_propagate` (derivative -39 / (ln 92 * d)). Errors: `diameter_mm`.
- `bandwidth_hz`: `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.
- `battery_life_h`: `battery_life_h(capacity_ah, current_a)`: capacity_ah / current_a in hour, an ideal value.
- `capacitor_energy_j`: `capacitor_energy_j(capacitance_f, voltage)`: C V^2 / 2. `inductor_energy_j(inductance_h, current)`: L I^2 / 2.
- `capacitor_from_mark`: `capacitor_from_mark(text)`: picofarad from `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`.
- `capacitors_parallel`: `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.
- `capacitors_series`: `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.
- `current_divider`: `current_divider(i_in, r_branch, r_other)`: the current in `r_branch`: i_in r_other / (r_branch + r_other).
- `db_from_amplitude_ratio`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `db_from_power_ratio`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `dbm_from_watt`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `delta_to_wye`: `delta_to_wye(r_ab, r_bc, r_ca)` and `wye_to_delta(r_a, r_b, r_c)`: three results. The `_u` forms give three `Uncertain` numbers; the `_propagate` forms give a `PropagatedSet` with the Jacobian (the results are correlated).
- `divider_best_pair`: `divider_best_pair(ratio, series, total_min, total_max)`: `(r_top, r_bottom)` of the series with the smallest relative error of `r_bottom / (r_top + r_bottom)` and a total in range; an equal error takes the smaller total. No `_u` or `_propagate` form (a step function; see `docs/expansion/networks.md`).
- `e_series_above`: `e_series_above(value, series)`: the smallest series value at least `value`. Forms: `e_series_above_u`, `e_series_above_propagate`.
- `e_series_below`: `e_series_below(value, series)`: the largest series value at most `value`. Forms: `e_series_below_u`, `e_series_below_propagate`.
- `e_series_values`: `e_series_values(series)`: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.
- `identity`: `identity(value)`: gives the number back. It tests the call path.
- `impedance_rlc_parallel`: `impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)` and `impedance_rlc_parallel(...)`: an `Impedance` with `real`, `imag`, `magnitude` (ohm) and `phase_rad`. At resonance the series impedance is `r`. The `_u` forms give four `Uncertain` numbers (real, imag, magnitude, phase); the `_propagate` forms give a `PropagatedSet` with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.
- `impedance_rlc_series`: `impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)` and `impedance_rlc_parallel(...)`: an `Impedance` with `real`, `imag`, `magnitude` (ohm) and `phase_rad`. At resonance the series impedance is `r`. The `_u` forms give four `Uncertain` numbers (real, imag, magnitude, phase); the `_propagate` forms give a `PropagatedSet` with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.
- `inductor_energy_j`: `capacitor_energy_j(capacitance_f, voltage)`: C V^2 / 2. `inductor_energy_j(inductance_h, current)`: L I^2 / 2.
- `is_e_series`: `is_e_series(value, series)`: true when `value` is a series value in some decade.
- `lc_resonance_hz`: `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.
- `led_resistor`: `led_resistor(v_supply, v_forward, current_a)`: (v_supply - v_forward) / current_a, in ohm. Example: `led_resistor(5.0, 2.0, 0.02)` is 150. `led_resistor_power_w(...)`: the heat in the resistor, in watt. Errors: `v_supply` not above `v_forward`, `current_a` not above 0.
- `led_resistor_power_w`: `led_resistor(v_supply, v_forward, current_a)`: (v_supply - v_forward) / current_a, in ohm. Example: `led_resistor(5.0, 2.0, 0.02)` is 150. `led_resistor_power_w(...)`: the heat in the resistor, in watt. Errors: `v_supply` not above `v_forward`, `current_a` not above 0.
- `nearest_e_series`: `nearest_e_series(value, series)`: the series value nearest by ratio. Forms: `nearest_e_series_u`, `nearest_e_series_propagate`. Errors: `value` out of range.
- `ohms_law_current`: `ohms_law_current(voltage, resistance)`: V / R (A). Errors: `resistance` above 0.
- `ohms_law_resistance`: `ohms_law_resistance(voltage, current)`: V / I (ohm). Errors: `current` above 0.
- `ohms_law_voltage`: `ohms_law_voltage(current, resistance)`: I R (V). Errors: `current`, `resistance` (not negative).
- `opamp_bandwidth_hz`: `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.
- `opamp_gain_inverting`: `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.
- `opamp_gain_noninverting`: `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.
- `opamp_output_difference`: `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.
- `parallel`: `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.
- `parallel_exact`: `parallel_exact(values)`: integers in, the exact parallel value as `(numerator, denominator)` in lowest terms; an error on 0, an empty slice or an overflow of `u64`. Example: `[2, 3]` gives `(6, 5)`.
- `power_from_current`: `power_from_voltage(voltage, resistance)`: V^2 / R (W). `power_from_current(current, resistance)`: I^2 R (W).
- `power_from_voltage`: `power_from_voltage(voltage, resistance)`: V^2 / R (W). `power_from_current(current, resistance)`: I^2 R (W).
- `power_ratio_from_db`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `quality_factor_parallel`: `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.
- `quality_factor_series`: `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.
- `rc_charge_voltage`: `rc_charge_voltage(v_in, r, c, time_s)`: v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude.
- `rc_cutoff_hz`: `rc_cutoff_hz(r, c)`: 1 / (2 pi R C). `rl_cutoff_hz(r, inductance_h)`: R / (2 pi L).
- `rc_discharge_voltage`: `rc_charge_voltage(v_in, r, c, time_s)`: v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude.
- `rc_highpass_gain`: `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).
- `rc_highpass_phase_rad`: `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).
- `rc_lowpass_gain`: `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).
- `rc_lowpass_phase_rad`: `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).
- `rc_pair_for_cutoff`: `rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f)`: `(r, c)` of the series with the smallest relative error of the cutoff and `c` in range; an equal error takes the smaller `c`, then the smaller `r`. No `_u` or `_propagate` form (a step function; see `docs/expansion/reactance.md`).
- `rc_time_constant`: `rc_time_constant(r, c)`: R C in second. `rl_time_constant(inductance_h, r)`: L / R.
- `rc_time_to_voltage`: `rc_charge_voltage(v_in, r, c, time_s)`: v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude.
- `reactance_capacitor`: `reactance_capacitor(frequency_hz, capacitance_f)`: 1 / (2 pi f C) in ohm. `reactance_inductor(frequency_hz, inductance_h)`: 2 pi f L in ohm.
- `reactance_inductor`: `reactance_capacitor(frequency_hz, capacitance_f)`: 1 / (2 pi f C) in ohm. `reactance_inductor(frequency_hz, inductance_h)`: 2 pi f L in ohm.
- `resistor_best_pair`: `resistor_best_pair(value, series)`: one part, two in series or two in parallel; the result is a `ResistorPair` (`kind`, `first`, `second`, `value`). An equal error takes fewer parts. No `_u` or `_propagate` form.
- `resistor_color_code`: `resistor_color_code(value, tolerance_percent, bands, out)`: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: `_u`, `_propagate` (a step function: derivative 0, `Unavailable` when the colours change within 2 standard deviations). Errors: `value`, `tolerance_percent`, `bands`, `out`. Not given: 6 bands (no temperature argument).
- `resistor_from_colors`: `resistor_from_colors(bands)`: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in `spec/color_codes.tsv`. Errors: `bands`.
- `resistor_from_mark`: `resistor_from_mark(text)`: ohm from `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`.
- `rl_cutoff_hz`: `rc_cutoff_hz(r, c)`: 1 / (2 pi R C). `rl_cutoff_hz(r, inductance_h)`: R / (2 pi L).
- `rl_time_constant`: `rc_time_constant(r, c)`: R C in second. `rl_time_constant(inductance_h, r)`: L / R.
- `series`: `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.
- `series_tolerance_percent`: `series_tolerance_percent(series)`: usual tolerance in percent (E3 40, E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; data in `spec/e_series.tsv`).
- `timer_555_astable`: `timer_555_astable(ra, rb, c)`: `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function).
- `timer_555_monostable`: `timer_555_astable(ra, rb, c)`: `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function).
- `timer_555_parts`: `timer_555_astable(ra, rb, c)`: `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function).
- `tolerance`: `tolerance(value, percent)`: a part with a tolerance as a `Measured` number. Rule: uniform distribution, standard deviation `percent / 100 * |value| / sqrt(3)`. Errors: `value` or `percent` not finite, `percent` negative.
- `voltage_divider`: `voltage_divider(v_in, r_top, r_bottom)`: v_in r_bottom / (r_top + r_bottom).
- `voltage_divider_loaded`: `voltage_divider_loaded(v_in, r_top, r_bottom, r_load)`: the divider with a load across `r_bottom`.
- `watt_from_dbm`: `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.
- `wheatstone_unknown`: `wheatstone_voltage(v_in, r1, r2, r3, r4)`: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. `wheatstone_unknown(r1, r2, r3)`: r2 r3 / r1.
- `wheatstone_voltage`: `wheatstone_voltage(v_in, r1, r2, r3, r4)`: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. `wheatstone_unknown(r1, r2, r3)`: r2 r3 / r1.
- `wire_resistance`: `wire_resistance(length_m, area_m2, resistivity_ohm_m)`: rho L / A, the resistivity is an argument. Forms: `_u`, `_propagate` (gradient R/L, -R/A, R/rho). Errors: each argument.
- `wye_to_delta`: `delta_to_wye(r_ab, r_bc, r_ca)` and `wye_to_delta(r_a, r_b, r_c)`: three results. The `_u` forms give three `Uncertain` numbers; the `_propagate` forms give a `PropagatedSet` with the Jacobian (the results are correlated).

## Release notes

- 0.001: first release. Each function of the C interface has a Perl function, for the plain form, the `_u` form
  and the `_propagate` form.
