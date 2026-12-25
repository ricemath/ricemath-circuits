# Math::RiceMath::Circuits

Everyday electronics formulas for Perl. The library has standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result. The code is the Rust library `ricemath-circuits`, called through its C interface with `FFI::Platypus`.

## Install

You need Perl 5.14 or newer, the modules `FFI::Platypus` (2.00 or newer) and `FFI::CheckLib`, and the C library `libricemath_circuits_capi`.

```sh
cpanm --installdeps .
perl Makefile.PL
make
make test
make install
```

Put the C library next to `lib/Math/RiceMath/Circuits/Core.pm`, or in a folder of your system library path. To use another build of the library, set the environment variable `RICEMATH_CIRCUITS_LIB` to its path.

## Example

```perl
use strict;
use warnings;
use Math::RiceMath::Circuits qw(rc_cutoff_hz resistor_color_code bandwidth_hz_u);

printf "%.10g\n", rc_cutoff_hz( 10000.0, 1e-8 );
print join( q{ }, @{ resistor_color_code( 4700.0, 5.0, 4 ) } ), "\n";
my $bandwidth = bandwidth_hz_u( [ 1000.0, 10.0 ], [ 5.0, 0.1 ] );
printf "%.6g %.6g %s\n", $bandwidth->{value}, $bandwidth->{std_dev}, $bandwidth->{warning};
eval { rc_cutoff_hz( -1.0, 1e-8 ); 1 } or do {
    my $error = $@;
    print join( q{ }, $error->kind, $error->name, $error->reason ), "\n";
};
```

Output:

```text
1591.549431
yellow violet red gold
200 4.47214 none
invalid r must be above 0
```

## Values

- Give the arguments in the order of the table below. A number is a Perl number. A list is an array reference. A series is `"E3"`, `"E6"`, `"E12"`, `"E24"`, `"E48"`, `"E96"` or `"E192"`. A colour is a name such as `"red"`, or `"none"`. Text (`resistor_from_mark`) is a string.
- Units: an argument with no unit in its name is SI (ohm, volt, ampere, farad, henry, hertz, second, watt) or has no unit. An argument with a unit in its name (`frequency_hz`, `length_m`, `diameter_mm`, `current_a`) has that unit.
- A value with a tolerance is a pair `[value, std_dev]`. A function that ends in `_u` takes such pairs and gives a hash `{value, std_dev, warning}`. The warning is `none`, `near_limit` or `outside_calibration`.
- A function that ends in `_propagate` takes the other arguments, then `$values`, `$std_devs` and `$correlation`. The first two are array references. The last is `undef` (the inputs are independent) or n by n numbers (a flat list or a list of rows). It gives the result and the gradient.
- A function with one result returns it. A function with several results returns a list in the order of the table. A result with fields is a hash reference.
- `parallel_exact` takes whole numbers and gives the exact result as a numerator and a denominator.
- The functions keep no global state.

## Errors

A rejected input makes the function die with an object of the class `Math::RiceMath::Circuits::Error`. Catch it with `eval`. The object has three fields. It turns into text (`kind: name: reason`) when you print it.

- `kind`: `invalid` (a value outside its range, or a name that is not known), `length` (a list of the wrong size), `overflow` (a number that does not fit), `null` or `internal` (a fault of the library).
- `name`: the name of the argument.
- `reason`: the rule, in plain words.

## Functions

Every function of the C interface is here, with its `_u` and `_propagate` forms. The units and valid ranges of each function are in its POD (`perldoc Math::RiceMath::Circuits`). The words of the formulas are on the page of the functions of the library: `docs/pages/functions.md`.

<!-- functions:begin (written by tools/gen_perl.py) -->
| Function | Arguments | Result |
| --- | --- | --- |
| `adc_code` | `v_in, v_ref, bits` | an integer |
| `adc_voltage` | `code, v_ref, bits` | a number |
| `adc_voltage_propagate` | `code, bits, values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `adc_voltage_u` | `code, v_ref, bits` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `amplitude_ratio_from_db` | `db` | a number |
| `amplitude_ratio_from_db_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `amplitude_ratio_from_db_u` | `db` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `awg_area_mm2` | `gauge` | a number |
| `awg_diameter_mm` | `gauge` | a number |
| `awg_from_diameter_mm` | `diameter_mm` | a number |
| `awg_from_diameter_mm_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `awg_from_diameter_mm_u` | `diameter_mm` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `bandwidth_hz` | `center_hz, q` | a number |
| `bandwidth_hz_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `bandwidth_hz_u` | `center_hz, q` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `battery_life_h` | `capacity_ah, current_a` | a number |
| `battery_life_h_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `battery_life_h_u` | `capacity_ah, current_a` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `capacitor_energy_j` | `capacitance_f, voltage` | a number |
| `capacitor_energy_j_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `capacitor_energy_j_u` | `capacitance_f, voltage` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `capacitor_from_mark` | `text` | a number |
| `capacitors_parallel` | `values` | a number |
| `capacitors_parallel_u` | `values` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `capacitors_series` | `values` | a number |
| `capacitors_series_u` | `values` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `current_divider` | `i_in, r_branch, r_other` | a number |
| `current_divider_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `current_divider_u` | `i_in, r_branch, r_other` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `db_from_amplitude_ratio` | `ratio` | a number |
| `db_from_amplitude_ratio_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `db_from_amplitude_ratio_u` | `ratio` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `db_from_power_ratio` | `ratio` | a number |
| `db_from_power_ratio_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `db_from_power_ratio_u` | `ratio` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `dbm_from_watt` | `watt` | a number |
| `dbm_from_watt_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `dbm_from_watt_u` | `watt` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `delta_to_wye` | `r_ab, r_bc, r_ca` | an array of numbers |
| `delta_to_wye_propagate` | `values, std_devs, correlation` | a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers |
| `delta_to_wye_u` | `r_ab, r_bc, r_ca` | an array of hashes with value, std_dev and warning |
| `divider_best_pair` | `ratio, series, total_min, total_max` | a list: top: a number; bottom: a number |
| `e_series_above` | `value, series` | a number |
| `e_series_above_propagate` | `series, values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `e_series_above_u` | `value, series` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `e_series_below` | `value, series` | a number |
| `e_series_below_propagate` | `series, values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `e_series_below_u` | `value, series` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `e_series_values` | `series` | an array of integers |
| `identity` | `value` | a number |
| `impedance_rlc_parallel` | `frequency_hz, r, inductance_h, capacitance_f` | a hash with real, imag, magnitude and phase_rad |
| `impedance_rlc_parallel_propagate` | `values, std_devs, correlation` | a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers |
| `impedance_rlc_parallel_u` | `frequency_hz, r, inductance_h, capacitance_f` | an array of hashes with value, std_dev and warning |
| `impedance_rlc_series` | `frequency_hz, r, inductance_h, capacitance_f` | a hash with real, imag, magnitude and phase_rad |
| `impedance_rlc_series_propagate` | `values, std_devs, correlation` | a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers |
| `impedance_rlc_series_u` | `frequency_hz, r, inductance_h, capacitance_f` | an array of hashes with value, std_dev and warning |
| `inductor_energy_j` | `inductance_h, current` | a number |
| `inductor_energy_j_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `inductor_energy_j_u` | `inductance_h, current` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `is_e_series` | `value, series` | 1 or 0 |
| `lc_resonance_hz` | `inductance_h, capacitance_f` | a number |
| `lc_resonance_hz_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `lc_resonance_hz_u` | `inductance_h, capacitance_f` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `led_resistor` | `v_supply, v_forward, current_a` | a number |
| `led_resistor_power_w` | `v_supply, v_forward, current_a` | a number |
| `led_resistor_power_w_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `led_resistor_power_w_u` | `v_supply, v_forward, current_a` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `led_resistor_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `led_resistor_u` | `v_supply, v_forward, current_a` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `nearest_e_series` | `value, series` | a number |
| `nearest_e_series_propagate` | `series, values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `nearest_e_series_u` | `value, series` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `ohms_law_current` | `voltage, resistance` | a number |
| `ohms_law_current_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `ohms_law_current_u` | `voltage, resistance` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `ohms_law_resistance` | `voltage, current` | a number |
| `ohms_law_resistance_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `ohms_law_resistance_u` | `voltage, current` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `ohms_law_voltage` | `current, resistance` | a number |
| `ohms_law_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `ohms_law_voltage_u` | `current, resistance` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `opamp_bandwidth_hz` | `gain_bandwidth_hz, noise_gain` | a number |
| `opamp_bandwidth_hz_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `opamp_bandwidth_hz_u` | `gain_bandwidth_hz, noise_gain` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `opamp_gain_inverting` | `r_f, r_in` | a number |
| `opamp_gain_inverting_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `opamp_gain_inverting_u` | `r_f, r_in` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `opamp_gain_noninverting` | `r_f, r_g` | a number |
| `opamp_gain_noninverting_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `opamp_gain_noninverting_u` | `r_f, r_g` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `opamp_output_difference` | `gain, v_plus, v_minus` | a number |
| `opamp_output_difference_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `opamp_output_difference_u` | `gain, v_plus, v_minus` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `parallel` | `values` | a number |
| `parallel_exact` | `values` | a list: numerator: an integer; denominator: an integer |
| `parallel_u` | `values` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `power_from_current` | `current, resistance` | a number |
| `power_from_current_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `power_from_current_u` | `current, resistance` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `power_from_voltage` | `voltage, resistance` | a number |
| `power_from_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `power_from_voltage_u` | `voltage, resistance` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `power_ratio_from_db` | `db` | a number |
| `power_ratio_from_db_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `power_ratio_from_db_u` | `db` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `quality_factor_parallel` | `r, inductance_h, capacitance_f` | a number |
| `quality_factor_parallel_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `quality_factor_parallel_u` | `r, inductance_h, capacitance_f` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `quality_factor_series` | `r, inductance_h, capacitance_f` | a number |
| `quality_factor_series_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `quality_factor_series_u` | `r, inductance_h, capacitance_f` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_charge_voltage` | `v_in, r, c, time_s` | a number |
| `rc_charge_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_charge_voltage_u` | `v_in, r, c, time_s` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_cutoff_hz` | `r, c` | a number |
| `rc_cutoff_hz_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_cutoff_hz_u` | `r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_discharge_voltage` | `v_start, r, c, time_s` | a number |
| `rc_discharge_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_discharge_voltage_u` | `v_start, r, c, time_s` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_highpass_gain` | `frequency_hz, r, c` | a number |
| `rc_highpass_gain_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_highpass_gain_u` | `frequency_hz, r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_highpass_phase_rad` | `frequency_hz, r, c` | a number |
| `rc_highpass_phase_rad_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_highpass_phase_rad_u` | `frequency_hz, r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_lowpass_gain` | `frequency_hz, r, c` | a number |
| `rc_lowpass_gain_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_lowpass_gain_u` | `frequency_hz, r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_lowpass_phase_rad` | `frequency_hz, r, c` | a number |
| `rc_lowpass_phase_rad_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_lowpass_phase_rad_u` | `frequency_hz, r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_pair_for_cutoff` | `frequency_hz, series, c_min_f, c_max_f` | a list: r: a number; c: a number |
| `rc_time_constant` | `r, c` | a number |
| `rc_time_constant_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_time_constant_u` | `r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rc_time_to_voltage` | `v_in, r, c, v_target` | a number |
| `rc_time_to_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rc_time_to_voltage_u` | `v_in, r, c, v_target` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `reactance_capacitor` | `frequency_hz, capacitance_f` | a number |
| `reactance_capacitor_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `reactance_capacitor_u` | `frequency_hz, capacitance_f` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `reactance_inductor` | `frequency_hz, inductance_h` | a number |
| `reactance_inductor_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `reactance_inductor_u` | `frequency_hz, inductance_h` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `resistor_best_pair` | `value, series` | a hash with kind (single, series or parallel), first, second and value |
| `resistor_color_code` | `value, tolerance_percent, bands` | an array of colour names |
| `resistor_color_code_propagate` | `tolerance_percent, bands, values, std_devs, correlation` | a list: colors: an array of colour names; result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `resistor_color_code_u` | `value, tolerance_percent, bands` | a list: colors: an array of colour names; result: a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `resistor_from_colors` | `bands` | a hash with value, tolerance_percent and temp_coeff_ppm (undef when the code has no such band) |
| `resistor_from_mark` | `text` | a number |
| `rl_cutoff_hz` | `r, inductance_h` | a number |
| `rl_cutoff_hz_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rl_cutoff_hz_u` | `r, inductance_h` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `rl_time_constant` | `inductance_h, r` | a number |
| `rl_time_constant_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `rl_time_constant_u` | `inductance_h, r` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `series` | `values` | a number |
| `series_tolerance_percent` | `series` | a number |
| `series_u` | `values` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `timer_555_astable` | `ra, rb, c` | a hash with time_high_s, time_low_s, period_s, frequency_hz and duty |
| `timer_555_astable_propagate` | `values, std_devs, correlation` | a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers |
| `timer_555_astable_u` | `ra, rb, c` | an array of hashes with value, std_dev and warning |
| `timer_555_monostable` | `r, c` | a number |
| `timer_555_monostable_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `timer_555_monostable_u` | `r, c` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `timer_555_parts` | `frequency_hz, duty, series, c` | a list: ra: a number; rb: a number |
| `tolerance` | `value, percent` | a hash with value and std_dev |
| `voltage_divider` | `v_in, r_top, r_bottom` | a number |
| `voltage_divider_loaded` | `v_in, r_top, r_bottom, r_load` | a number |
| `voltage_divider_loaded_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `voltage_divider_loaded_u` | `v_in, r_top, r_bottom, r_load` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `voltage_divider_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `voltage_divider_u` | `v_in, r_top, r_bottom` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `watt_from_dbm` | `dbm` | a number |
| `watt_from_dbm_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `watt_from_dbm_u` | `dbm` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `wheatstone_unknown` | `r1, r2, r3` | a number |
| `wheatstone_unknown_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `wheatstone_unknown_u` | `r1, r2, r3` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `wheatstone_voltage` | `v_in, r1, r2, r3, r4` | a number |
| `wheatstone_voltage_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `wheatstone_voltage_u` | `v_in, r1, r2, r3, r4` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `wire_resistance` | `length_m, area_m2, resistivity_ohm_m` | a number |
| `wire_resistance_propagate` | `values, std_devs, correlation` | a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers |
| `wire_resistance_u` | `length_m, area_m2, resistivity_ohm_m` | a hash with value, std_dev and warning (none, near_limit or outside_calibration) |
| `wye_to_delta` | `r_a, r_b, r_c` | an array of numbers |
| `wye_to_delta_propagate` | `values, std_devs, correlation` | a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers |
| `wye_to_delta_u` | `r_a, r_b, r_c` | an array of hashes with value, std_dev and warning |
<!-- functions:end -->

## Release notes

- 0.1.0: the first release. One Perl function for each function of the C interface, errors as objects with kind, name and reason, POD for each function.
