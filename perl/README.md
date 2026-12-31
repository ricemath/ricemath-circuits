# Math::RiceMath::Circuits

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Perl: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance and tells you how far a real circuit can be from the calculated one.

## Install

You need Perl 5.20 or newer and the C library `ricemath_circuits_capi`.
Install the Perl package from CPAN:

```sh
cpanm Math::RiceMath::Circuits
```

Get the C library from the [C releases](https://github.com/ricemath/ricemath-circuits/releases),
or build it from a source checkout with Rust and Cargo:

```sh
cargo build --locked --release -p ricemath-circuits-capi
export RICEMATH_CIRCUITS_LIB=/path/to/libricemath_circuits_capi.so
```

Use `libricemath_circuits_capi.dylib` on macOS or `ricemath_circuits_capi.dll` on Windows.
The loader checks `RICEMATH_CIRCUITS_LIB` first, then an installed `Alien::RiceMath`,
then the system library folders through `FFI::CheckLib`, then `target/release` and
`target/debug` of a source checkout. `Alien::RiceMath` is optional.

## Example

```perl
use strict;
use warnings;
use Math::RiceMath::Circuits qw(rc_cutoff_hz resistor_color_code bandwidth_hz_u);

print rc_cutoff_hz( 10000, 1e-8 ), "\n";
print join( q{ }, @{ resistor_color_code( 4700, 5, 4 ) } ), "\n";
my $band = bandwidth_hz_u( [ 1000, 10 ], [ 5, 0.1 ] );
print join( q{ }, @{$band} ), "\n";
eval { rc_cutoff_hz( -1, 1e-8 ); 1 } or print $@->kind, q{ }, $@->name, q{ }, $@->reason, "\n";
```

Output:

```text
1591.54943091895
yellow violet red gold
200 4.47213595499958 none
invalid r must be above 0
```

## Values

- Each function has the name of the Rust function. The arguments are in the order of the table below.
- A number is a Perl number. A list is an array reference, for example `[ 100, 220 ]`.
- A series is the text `E3`, `E6`, `E12`, `E24`, `E48`, `E96` or `E192`. A colour is a name such as `red`, or `none`. A text (`resistor_from_mark`) is a string.
- A value with a tolerance is a pair `[ value, std_dev ]`. A function that ends in `_u` takes such pairs and gives `[ value, std_dev, warning ]`. The warning is `none`, `near_limit` or `outside_calibration`.
- A function that ends in `_propagate` takes a list of values, a list of standard deviations and an optional correlation (a list of rows, or `undef`). It gives `[ result, gradient ]`.
- A function with one result returns it. A function with several results returns an array reference in the order of the table. An impedance is `[ real, imag, magnitude, phase_rad ]`.
- `parallel_exact` gives a `Math::BigRat`, the exact value.
- Each function is in the module `Math::RiceMath::Circuits`. Import the ones you use, or all with `:all`. Read the manual of each function with `perldoc Math::RiceMath::Circuits::Functions`.

## Errors

A function that rejects its input dies with an object of the class `Math::RiceMath::Circuits::Error`. Print it to see `kind: name: reason`. It has three methods:

- `kind`: `invalid` (a value outside its range, or a name that is not known), `length` (a list of the wrong size), `overflow` (a number does not fit), `null` or `internal` (a fault of the library).
- `name`: the name of the argument that was rejected.
- `reason`: the rule, in plain words.

```perl
my $ok = eval { parallel( [] ); 1 };
print "$@\n" if !$ok;    # invalid: values: must not be empty
```

## Functions

Every function of the library is listed, with its `_u` and `_propagate` forms. A unit is in the name of an argument (`frequency_hz`, `length_m`); an argument without a unit in its name is in SI units or has no dimension.

<!-- functions:begin (written by tools/gen_perl.py) -->
| Function | Inputs | Units | Result |
| --- | --- | --- | --- |
| `adc_code` | `v_in`, `v_ref`, `bits` | V, V, none -> code | an integer |
| `adc_voltage` | `code`, `v_ref`, `bits` | code, V, none -> V | a number |
| `adc_voltage_propagate` | `code`, `bits`, `values`, `std_devs`, `correlation` | code, V, none -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `adc_voltage_u` | `code`, `v_ref`, `bits` | code, V, none -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `amplitude_ratio_from_db` | `db` | dB -> none | a number |
| `amplitude_ratio_from_db_propagate` | `values`, `std_devs`, `correlation` | dB -> none | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `amplitude_ratio_from_db_u` | `db` | dB -> none | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `awg_area_mm2` | `gauge` | mm^2 | a number |
| `awg_diameter_mm` | `gauge` | mm | a number |
| `awg_from_diameter_mm` | `diameter_mm` | mm in, gauge number out | a number |
| `awg_from_diameter_mm_propagate` | `values`, `std_devs`, `correlation` | mm in, gauge number out | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `awg_from_diameter_mm_u` | `diameter_mm` | mm in, gauge number out | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `bandwidth_hz` | `center_hz`, `q` | Hz, number -> Hz | a number |
| `bandwidth_hz_propagate` | `values`, `std_devs`, `correlation` | Hz, number -> Hz | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `bandwidth_hz_u` | `center_hz`, `q` | Hz, number -> Hz | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `battery_life_h` | `capacity_ah`, `current_a` | Ah, A -> h | a number |
| `battery_life_h_propagate` | `values`, `std_devs`, `correlation` | Ah, A -> h | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `battery_life_h_u` | `capacity_ah`, `current_a` | Ah, A -> h | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `capacitor_energy_j` | `capacitance_f`, `voltage` | F, V -> J | a number |
| `capacitor_energy_j_propagate` | `values`, `std_devs`, `correlation` | F, V -> J | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `capacitor_energy_j_u` | `capacitance_f`, `voltage` | F, V -> J | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `capacitor_from_mark` | `text` | picofarad | a number |
| `capacitors_parallel` | `values` | farad | a number |
| `capacitors_parallel_u` | `values` | farad | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `capacitors_series` | `values` | farad | a number |
| `capacitors_series_u` | `values` | farad | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `current_divider` | `i_in`, `r_branch`, `r_other` | A, ohm, ohm -> A | a number |
| `current_divider_propagate` | `values`, `std_devs`, `correlation` | A, ohm, ohm -> A | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `current_divider_u` | `i_in`, `r_branch`, `r_other` | A, ohm, ohm -> A | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `db_from_amplitude_ratio` | `ratio` | none -> dB | a number |
| `db_from_amplitude_ratio_propagate` | `values`, `std_devs`, `correlation` | none -> dB | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `db_from_amplitude_ratio_u` | `ratio` | none -> dB | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `db_from_power_ratio` | `ratio` | none -> dB | a number |
| `db_from_power_ratio_propagate` | `values`, `std_devs`, `correlation` | none -> dB | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `db_from_power_ratio_u` | `ratio` | none -> dB | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `dbm_from_watt` | `watt` | W -> dBm | a number |
| `dbm_from_watt_propagate` | `values`, `std_devs`, `correlation` | W -> dBm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `dbm_from_watt_u` | `watt` | W -> dBm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `delta_to_wye` | `r_ab`, `r_bc`, `r_ca` | ohm x3 -> ohm x3 | a list of numbers |
| `delta_to_wye_propagate` | `values`, `std_devs`, `correlation` | ohm x3 -> ohm x3 | an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers |
| `delta_to_wye_u` | `r_ab`, `r_bc`, `r_ca` | ohm x3 -> ohm x3 | a list of [value, std_dev, warning] |
| `divider_best_pair` | `ratio`, `series`, `total_min`, `total_max` | ohm | an array reference of: top: a number; bottom: a number |
| `divider_from_e_series` | `v_in`, `v_out`, `series`, `total_min`, `total_max` | V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source) | [r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm] |
| `e_series_above` | `value`, `series` | any unit of the part (ohm, farad, ...) | a number |
| `e_series_above_propagate` | `series`, `values`, `std_devs`, `correlation` | any unit of the part (ohm, farad, ...) | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `e_series_above_u` | `value`, `series` | any unit of the part (ohm, farad, ...) | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `e_series_below` | `value`, `series` | any unit of the part (ohm, farad, ...) | a number |
| `e_series_below_propagate` | `series`, `values`, `std_devs`, `correlation` | any unit of the part (ohm, farad, ...) | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `e_series_below_u` | `value`, `series` | any unit of the part (ohm, farad, ...) | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `e_series_values` | `series` | mantissa times 100 (no unit) | a list of integers |
| `identity` | `value` | SI units or none | a number |
| `impedance_rlc_parallel` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | [real, imag, magnitude, phase_rad] |
| `impedance_rlc_parallel_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers |
| `impedance_rlc_parallel_u` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | a list of [value, std_dev, warning] |
| `impedance_rlc_series` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | [real, imag, magnitude, phase_rad] |
| `impedance_rlc_series_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers |
| `impedance_rlc_series_u` | `frequency_hz`, `r`, `inductance_h`, `capacitance_f` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | a list of [value, std_dev, warning] |
| `inductor_energy_j` | `inductance_h`, `current` | H, A -> J | a number |
| `inductor_energy_j_propagate` | `values`, `std_devs`, `correlation` | H, A -> J | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `inductor_energy_j_u` | `inductance_h`, `current` | H, A -> J | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `is_e_series` | `value`, `series` | any unit | 1 or 0 |
| `lc_resonance_hz` | `inductance_h`, `capacitance_f` | H, F -> Hz | a number |
| `lc_resonance_hz_propagate` | `values`, `std_devs`, `correlation` | H, F -> Hz | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `lc_resonance_hz_u` | `inductance_h`, `capacitance_f` | H, F -> Hz | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `led_resistor` | `v_supply`, `v_forward`, `current_a` | V, V, A -> ohm | a number |
| `led_resistor_from_e_series` | `v_supply`, `v_forward`, `current_a`, `leds_in_series`, `series` | V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio | [exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency] |
| `led_resistor_power_w` | `v_supply`, `v_forward`, `current_a` | V, V, A -> W | a number |
| `led_resistor_power_w_propagate` | `values`, `std_devs`, `correlation` | V, V, A -> W | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `led_resistor_power_w_u` | `v_supply`, `v_forward`, `current_a` | V, V, A -> W | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `led_resistor_propagate` | `values`, `std_devs`, `correlation` | V, V, A -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `led_resistor_u` | `v_supply`, `v_forward`, `current_a` | V, V, A -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `nearest_e_series` | `value`, `series` | any unit of the part (ohm, farad, ...) | a number |
| `nearest_e_series_propagate` | `series`, `values`, `std_devs`, `correlation` | any unit of the part (ohm, farad, ...) | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `nearest_e_series_u` | `value`, `series` | any unit of the part (ohm, farad, ...) | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `ohms_law_current` | `voltage`, `resistance` | V, ohm -> A | a number |
| `ohms_law_current_propagate` | `values`, `std_devs`, `correlation` | V, ohm -> A | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `ohms_law_current_u` | `voltage`, `resistance` | V, ohm -> A | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `ohms_law_resistance` | `voltage`, `current` | V, A -> ohm | a number |
| `ohms_law_resistance_propagate` | `values`, `std_devs`, `correlation` | V, A -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `ohms_law_resistance_u` | `voltage`, `current` | V, A -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `ohms_law_voltage` | `current`, `resistance` | A, ohm -> V | a number |
| `ohms_law_voltage_propagate` | `values`, `std_devs`, `correlation` | A, ohm -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `ohms_law_voltage_u` | `current`, `resistance` | A, ohm -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `opamp_bandwidth_hz` | `gain_bandwidth_hz`, `noise_gain` | Hz, none -> Hz | a number |
| `opamp_bandwidth_hz_propagate` | `values`, `std_devs`, `correlation` | Hz, none -> Hz | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `opamp_bandwidth_hz_u` | `gain_bandwidth_hz`, `noise_gain` | Hz, none -> Hz | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `opamp_gain_inverting` | `r_f`, `r_in` | ohm, ohm -> none | a number |
| `opamp_gain_inverting_propagate` | `values`, `std_devs`, `correlation` | ohm, ohm -> none | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `opamp_gain_inverting_u` | `r_f`, `r_in` | ohm, ohm -> none | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `opamp_gain_noninverting` | `r_f`, `r_g` | ohm, ohm -> none | a number |
| `opamp_gain_noninverting_propagate` | `values`, `std_devs`, `correlation` | ohm, ohm -> none | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `opamp_gain_noninverting_u` | `r_f`, `r_g` | ohm, ohm -> none | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `opamp_output_difference` | `gain`, `v_plus`, `v_minus` | none, V, V -> V | a number |
| `opamp_output_difference_propagate` | `values`, `std_devs`, `correlation` | none, V, V -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `opamp_output_difference_u` | `gain`, `v_plus`, `v_minus` | none, V, V -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `parallel` | `values` | ohm | a number |
| `parallel_exact` | `values` | any unit of the integers -> (numerator, denominator) | a Math::BigRat (the exact value) |
| `parallel_u` | `values` | ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `power_from_current` | `current`, `resistance` | A, ohm -> W | a number |
| `power_from_current_propagate` | `values`, `std_devs`, `correlation` | A, ohm -> W | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `power_from_current_u` | `current`, `resistance` | A, ohm -> W | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `power_from_voltage` | `voltage`, `resistance` | V, ohm -> W | a number |
| `power_from_voltage_propagate` | `values`, `std_devs`, `correlation` | V, ohm -> W | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `power_from_voltage_u` | `voltage`, `resistance` | V, ohm -> W | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `power_ratio_from_db` | `db` | dB -> none | a number |
| `power_ratio_from_db_propagate` | `values`, `std_devs`, `correlation` | dB -> none | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `power_ratio_from_db_u` | `db` | dB -> none | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `quality_factor_parallel` | `r`, `inductance_h`, `capacitance_f` | ohm, H, F -> number | a number |
| `quality_factor_parallel_propagate` | `values`, `std_devs`, `correlation` | ohm, H, F -> number | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `quality_factor_parallel_u` | `r`, `inductance_h`, `capacitance_f` | ohm, H, F -> number | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `quality_factor_series` | `r`, `inductance_h`, `capacitance_f` | ohm, H, F -> number | a number |
| `quality_factor_series_propagate` | `values`, `std_devs`, `correlation` | ohm, H, F -> number | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `quality_factor_series_u` | `r`, `inductance_h`, `capacitance_f` | ohm, H, F -> number | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_charge_voltage` | `v_in`, `r`, `c`, `time_s` | V, ohm, F, s -> V | a number |
| `rc_charge_voltage_propagate` | `values`, `std_devs`, `correlation` | V, ohm, F, s -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_charge_voltage_u` | `v_in`, `r`, `c`, `time_s` | V, ohm, F, s -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_cutoff_hz` | `r`, `c` | ohm, F -> Hz | a number |
| `rc_cutoff_hz_propagate` | `values`, `std_devs`, `correlation` | ohm, F -> Hz | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_cutoff_hz_u` | `r`, `c` | ohm, F -> Hz | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_discharge_voltage` | `v_start`, `r`, `c`, `time_s` | V, ohm, F, s -> V | a number |
| `rc_discharge_voltage_propagate` | `values`, `std_devs`, `correlation` | V, ohm, F, s -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_discharge_voltage_u` | `v_start`, `r`, `c`, `time_s` | V, ohm, F, s -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_highpass_gain` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> number | a number |
| `rc_highpass_gain_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, F -> number | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_highpass_gain_u` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> number | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_highpass_phase_rad` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> rad | a number |
| `rc_highpass_phase_rad_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, F -> rad | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_highpass_phase_rad_u` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> rad | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_lowpass_gain` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> number | a number |
| `rc_lowpass_gain_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, F -> number | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_lowpass_gain_u` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> number | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_lowpass_phase_rad` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> rad | a number |
| `rc_lowpass_phase_rad_propagate` | `values`, `std_devs`, `correlation` | Hz, ohm, F -> rad | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_lowpass_phase_rad_u` | `frequency_hz`, `r`, `c` | Hz, ohm, F -> rad | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_pair_for_cutoff` | `frequency_hz`, `series`, `c_min_f`, `c_max_f` | Hz, series, F, F -> (ohm, F) | an array reference of: r: a number; c: a number |
| `rc_time_constant` | `r`, `c` | ohm, F -> s | a number |
| `rc_time_constant_propagate` | `values`, `std_devs`, `correlation` | ohm, F -> s | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_time_constant_u` | `r`, `c` | ohm, F -> s | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rc_time_to_voltage` | `v_in`, `r`, `c`, `v_target` | V, ohm, F, V -> s | a number |
| `rc_time_to_voltage_propagate` | `values`, `std_devs`, `correlation` | V, ohm, F, V -> s | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rc_time_to_voltage_u` | `v_in`, `r`, `c`, `v_target` | V, ohm, F, V -> s | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `reactance_capacitor` | `frequency_hz`, `capacitance_f` | Hz, F -> ohm | a number |
| `reactance_capacitor_propagate` | `values`, `std_devs`, `correlation` | Hz, F -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `reactance_capacitor_u` | `frequency_hz`, `capacitance_f` | Hz, F -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `reactance_inductor` | `frequency_hz`, `inductance_h` | Hz, H -> ohm | a number |
| `reactance_inductor_propagate` | `values`, `std_devs`, `correlation` | Hz, H -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `reactance_inductor_u` | `frequency_hz`, `inductance_h` | Hz, H -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `resistor_best_pair` | `value`, `series` | ohm | [kind (single, series or parallel), first, second, value] |
| `resistor_color_code` | `value`, `tolerance_percent`, `bands` | ohm, percent | a list of colour names |
| `resistor_color_code_propagate` | `tolerance_percent`, `bands`, `values`, `std_devs`, `correlation` | ohm, percent | an array reference of: colors: a list of colour names; result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `resistor_color_code_u` | `value`, `tolerance_percent`, `bands` | ohm, percent | an array reference of: colors: a list of colour names; result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `resistor_from_colors` | `bands` | ohm, percent, ppm per kelvin | [value, tolerance_percent, temp_coeff_ppm or undef] |
| `resistor_from_mark` | `text` | ohm | a number |
| `rl_cutoff_hz` | `r`, `inductance_h` | ohm, H -> Hz | a number |
| `rl_cutoff_hz_propagate` | `values`, `std_devs`, `correlation` | ohm, H -> Hz | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rl_cutoff_hz_u` | `r`, `inductance_h` | ohm, H -> Hz | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `rl_time_constant` | `inductance_h`, `r` | H, ohm -> s | a number |
| `rl_time_constant_propagate` | `values`, `std_devs`, `correlation` | H, ohm -> s | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `rl_time_constant_u` | `inductance_h`, `r` | H, ohm -> s | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `series` | `values` | ohm | a number |
| `series_tolerance_percent` | `series` | percent | a number |
| `series_u` | `values` | ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `timer_555_astable` | `ra`, `rb`, `c` | ohm, ohm, F -> s (high, low, period), Hz, duty | [time_high_s, time_low_s, period_s, frequency_hz, duty] |
| `timer_555_astable_propagate` | `values`, `std_devs`, `correlation` | ohm, ohm, F -> s (high, low, period), Hz, duty | an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers |
| `timer_555_astable_u` | `ra`, `rb`, `c` | ohm, ohm, F -> s (high, low, period), Hz, duty | a list of [value, std_dev, warning] |
| `timer_555_monostable` | `r`, `c` | ohm, F -> s | a number |
| `timer_555_monostable_propagate` | `values`, `std_devs`, `correlation` | ohm, F -> s | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `timer_555_monostable_u` | `r`, `c` | ohm, F -> s | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `timer_555_parts` | `frequency_hz`, `duty`, `series`, `c` | Hz, none, series, F -> ohm, ohm | an array reference of: ra: a number; rb: a number |
| `tolerance` | `value`, `percent` | value in any unit; percent in percent | [value, std_dev] |
| `voltage_divider` | `v_in`, `r_top`, `r_bottom` | V, ohm, ohm -> V | a number |
| `voltage_divider_loaded` | `v_in`, `r_top`, `r_bottom`, `r_load` | V, ohm, ohm, ohm -> V | a number |
| `voltage_divider_loaded_propagate` | `values`, `std_devs`, `correlation` | V, ohm, ohm, ohm -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `voltage_divider_loaded_u` | `v_in`, `r_top`, `r_bottom`, `r_load` | V, ohm, ohm, ohm -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `voltage_divider_propagate` | `values`, `std_devs`, `correlation` | V, ohm, ohm -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `voltage_divider_u` | `v_in`, `r_top`, `r_bottom` | V, ohm, ohm -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `watt_from_dbm` | `dbm` | dBm -> W | a number |
| `watt_from_dbm_propagate` | `values`, `std_devs`, `correlation` | dBm -> W | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `watt_from_dbm_u` | `dbm` | dBm -> W | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `wheatstone_unknown` | `r1`, `r2`, `r3` | ohm x3 -> ohm | a number |
| `wheatstone_unknown_propagate` | `values`, `std_devs`, `correlation` | ohm x3 -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `wheatstone_unknown_u` | `r1`, `r2`, `r3` | ohm x3 -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `wheatstone_voltage` | `v_in`, `r1`, `r2`, `r3`, `r4` | V, ohm x4 -> V | a number |
| `wheatstone_voltage_propagate` | `values`, `std_devs`, `correlation` | V, ohm x4 -> V | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `wheatstone_voltage_u` | `v_in`, `r1`, `r2`, `r3`, `r4` | V, ohm x4 -> V | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `wire_resistance` | `length_m`, `area_m2`, `resistivity_ohm_m` | m, m^2, ohm m -> ohm | a number |
| `wire_resistance_propagate` | `values`, `std_devs`, `correlation` | m, m^2, ohm m -> ohm | an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers |
| `wire_resistance_u` | `length_m`, `area_m2`, `resistivity_ohm_m` | m, m^2, ohm m -> ohm | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `wire_voltage_drop` | `current_a`, `length_m`, `area_mm2`, `resistivity_ohm_m`, `v_supply`, `circuit` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W | [resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w] |
| `wire_voltage_drop_u` | `current_a`, `length_m`, `area_mm2`, `resistivity_ohm_m`, `v_supply`, `circuit` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W | [value, std_dev, warning] (warning: none, near_limit or outside_calibration) |
| `wye_to_delta` | `r_a`, `r_b`, `r_c` | ohm x3 -> ohm x3 | a list of numbers |
| `wye_to_delta_propagate` | `values`, `std_devs`, `correlation` | ohm x3 -> ohm x3 | an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers |
| `wye_to_delta_u` | `r_a`, `r_b`, `r_c` | ohm x3 -> ohm x3 | a list of [value, std_dev, warning] |
<!-- functions:end -->

## Release notes

- 0.1.0: first version. One Perl function for each function of the C library, an error object with kind, name and reason, and the manual of each function in POD.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
