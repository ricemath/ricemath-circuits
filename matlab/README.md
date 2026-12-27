# ricemath-circuits for MATLAB and Octave

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

Everyday electronics formulas with tolerances: standard resistor values, colour codes, dividers, filters
and timers. Every function is in the package `ricemath.circuits`.

## Install

1. Build the library of the C interface: `cargo build --release -p ricemath-circuits-capi`.
2. In Octave, build the gateway: `mkoctfile --mex -Icapi/include -o matlab/ricemath_circuits_mex.mex matlab/src/ricemath_circuits_mex.c target/release/libricemath_circuits_capi.a -lm -lpthread -ldl`.
3. Add the folder `matlab` to the path: `addpath('matlab')`.

## Example

```matlab
r = ricemath.circuits.led_resistor(5, 2, 0.02)
```

Output:

```text
r = 150
```

Arrays work element by element. `ricemath.circuits.led_resistor([5 12], 2, 0.02)` gives `150 500`.

## Errors

A call that the library refuses stops with an error. Its identifier is `ricemath:circuits:<kind>`.
The kinds are `invalid` (a value is out of range), `length` (a list has a wrong size), `overflow`
(a result is too large), `null` and `internal`. A call with the wrong number of inputs has the kind
`arguments`. The message starts with the name of the argument.

```matlab
try
    ricemath.circuits.led_resistor(2, 5, 0.02)
catch err
    disp(err.identifier)
    disp(err.message)
end
```

Output:

```text
ricemath:circuits:invalid
ricemath_circuits_mex: v_supply: must be above v_forward
```

## What the package has not

The forms with uncertainty (`_u` and `_propagate`) of the C interface are not in this package:
the reason is that a plain call has one result and these forms have a set of results with a correlation
matrix. Use the plain function. All other functions of the library are here.

## Functions

Units: any unit of the part for a resistance, capacitance or inductance (ohm, farad, henry). Valid values
are 1e-12 to 1e15. A series is 3, 6, 12, 24, 48, 96 or 192 (E3 to E192). Colour codes: 0 black, 1 brown,
2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white, 10 gold, 11 silver, 12 none.

### adc_code

Converts a voltage to the code of an ideal converter.

- `v_in`: volt
- `v_ref`: volt
- `bits`: bits (1 to 24)
- result: code (a whole number)

### adc_voltage

Converts a converter code to the voltage at the lower edge of the code.

- `code`: converter code (whole number)
- `v_ref`: volt
- `bits`: bits (1 to 24)
- result: array of the size of the inputs

### amplitude_ratio_from_db

Converts decibel to an amplitude ratio.

- `db`: decibel
- result: array of the size of the inputs

### awg_area_mm2

Gives the area of a wire of an AWG gauge.

- `gauge`: AWG gauge (-3 is 4/0)
- result: array of the size of the inputs

### awg_diameter_mm

Gives the diameter of a wire of an AWG gauge.

- `gauge`: AWG gauge (-3 is 4/0)
- result: array of the size of the inputs

### awg_from_diameter_mm

Gives the (fractional) AWG gauge of a wire diameter.

- `diameter_mm`: millimetre
- result: array of the size of the inputs

### bandwidth_hz

Gives the bandwidth of a resonance from its centre frequency and quality factor.

- `center_hz`: hertz
- `q`: none (quality factor)
- result: array of the size of the inputs

### battery_life_h

Gives the ideal run time of a battery.

- `capacity_ah`: ampere hour
- `current_a`: ampere
- result: array of the size of the inputs

### capacitor_energy_j

Gives the energy stored in a capacitor.

- `capacitance_f`: farad
- `voltage`: volt
- result: array of the size of the inputs

### capacitor_from_mark

Reads the value of a capacitor from its mark (47, 104, 4n7, 4p7, 4u7).

- `text`: text
- result: capacitance in picofarad

### capacitors_parallel

Gives the capacitance of capacitors in parallel.

- `values`: list of numbers
- result: array of the size of the inputs

### capacitors_series

Gives the capacitance of capacitors in series.

- `values`: list of numbers
- result: array of the size of the inputs

### current_divider

Gives the current in one branch of a current divider.

- `i_in`: ampere
- `r_branch`: ohm
- `r_other`: ohm
- result: array of the size of the inputs

### db_from_amplitude_ratio

Converts an amplitude ratio to decibel (20 log10).

- `ratio`: ratio (above 0; for divider_best_pair, the output over the input, 0 to 1)
- result: array of the size of the inputs

### db_from_power_ratio

Converts a power ratio to decibel (10 log10).

- `ratio`: ratio (above 0; for divider_best_pair, the output over the input, 0 to 1)
- result: array of the size of the inputs

### dbm_from_watt

Converts watt to dBm (0 dBm is 1 mW).

- `watt`: watt
- result: array of the size of the inputs

### delta_to_wye

Converts a delta network to the equivalent wye network.

- `r_ab`: ohm
- `r_bc`: ohm
- `r_ca`: ohm
- result: struct with `r_a`, `r_b` and `r_c` (ohm)

### divider_best_pair

Finds the pair of standard values that gives a voltage divider ratio.

- `ratio`: ratio (above 0; for divider_best_pair, the output over the input, 0 to 1)
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- `total_min`: ohm
- `total_max`: ohm
- result: struct with `top` and `bottom` (ohm)

### divider_from_e_series

Gives the two resistors of a voltage divider from an E series with the real output, the current and the powers.

- `v_in`: volt
- `v_out`: volt
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- `total_min`: ohm
- `total_max`: ohm
- result: struct with `r_top`, `r_bottom`, `real_v_out`, `error_percent`, `current_a`, `power_top_w`, `power_bottom_w` and `source_resistance_ohm`

### e_series_above

Gives the smallest standard value at least the given value.

- `value`: unit of the part
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: array of the size of the inputs

### e_series_below

Gives the largest standard value at most the given value.

- `value`: unit of the part
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: array of the size of the inputs

### e_series_values

Lists the digits of one decade of an E series (mantissa times 100).

- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: row vector of the digits

### identity

Returns its input. Use it to test the installation.

- `value`: unit of the part
- result: array of the size of the inputs

### impedance_rlc_parallel

Gives the impedance of a resistor, inductor and capacitor in parallel.

- `frequency_hz`: hertz
- `r`: ohm
- `inductance_h`: henry
- `capacitance_f`: farad
- result: struct with `real`, `imag`, `magnitude` (ohm) and `phase_rad`

### impedance_rlc_series

Gives the impedance of a resistor, inductor and capacitor in series.

- `frequency_hz`: hertz
- `r`: ohm
- `inductance_h`: henry
- `capacitance_f`: farad
- result: struct with `real`, `imag`, `magnitude` (ohm) and `phase_rad`

### inductor_energy_j

Gives the energy stored in an inductor.

- `inductance_h`: henry
- `current`: ampere
- result: array of the size of the inputs

### is_e_series

Tells if a value is a standard value of the series (1 yes, 0 no).

- `value`: unit of the part
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: 1 or 0

### lc_resonance_hz

Gives the resonance frequency of an inductor and a capacitor.

- `inductance_h`: henry
- `capacitance_f`: farad
- result: array of the size of the inputs

### led_resistor

Gives the series resistor of an LED.

- `v_supply`: volt
- `v_forward`: volt
- `current_a`: ampere
- result: array of the size of the inputs

### led_resistor_from_e_series

Gives the LED resistor from an E series with the real current and the powers.

- `v_supply`: volt
- `v_forward`: volt
- `current_a`: ampere
- `leds_in_series`: none
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: struct with `exact_ohm`, `resistor_ohm`, `real_current_a`, `resistor_power_w`, `led_power_w`, `supply_power_w` and `efficiency`

### led_resistor_power_w

Gives the heat in the series resistor of an LED.

- `v_supply`: volt
- `v_forward`: volt
- `current_a`: ampere
- result: array of the size of the inputs

### nearest_e_series

Gives the standard value nearest to a value (by ratio).

- `value`: unit of the part
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: array of the size of the inputs

### ohms_law_current

Gives the current: voltage over resistance.

- `voltage`: volt
- `resistance`: ohm
- result: array of the size of the inputs

### ohms_law_resistance

Gives the resistance: voltage over current.

- `voltage`: volt
- `current`: ampere
- result: array of the size of the inputs

### ohms_law_voltage

Gives the voltage: current times resistance.

- `current`: ampere
- `resistance`: ohm
- result: array of the size of the inputs

### opamp_bandwidth_hz

Gives the bandwidth of an amplifier stage.

- `gain_bandwidth_hz`: hertz
- `noise_gain`: none
- result: array of the size of the inputs

### opamp_gain_inverting

Gives the gain of an inverting amplifier.

- `r_f`: ohm
- `r_in`: ohm
- result: array of the size of the inputs

### opamp_gain_noninverting

Gives the gain of a non-inverting amplifier.

- `r_f`: ohm
- `r_g`: ohm
- result: array of the size of the inputs

### opamp_output_difference

Gives the ideal output of a difference input (not clipped to the supply).

- `gain`: none
- `v_plus`: volt
- `v_minus`: volt
- result: array of the size of the inputs

### parallel

Gives the resistance of resistors in parallel.

- `values`: list of numbers
- result: array of the size of the inputs

### parallel_exact

Gives the exact parallel value of whole numbers as numerator and denominator.

- `values`: list of numbers
- result: struct with `numerator` and `denominator`

### power_from_current

Gives the power in a resistor from its current.

- `current`: ampere
- `resistance`: ohm
- result: array of the size of the inputs

### power_from_voltage

Gives the power in a resistor from its voltage.

- `voltage`: volt
- `resistance`: ohm
- result: array of the size of the inputs

### power_ratio_from_db

Converts decibel to a power ratio.

- `db`: decibel
- result: array of the size of the inputs

### quality_factor_parallel

Gives the quality factor of a parallel resonance.

- `r`: ohm
- `inductance_h`: henry
- `capacitance_f`: farad
- result: array of the size of the inputs

### quality_factor_series

Gives the quality factor of a series resonance.

- `r`: ohm
- `inductance_h`: henry
- `capacitance_f`: farad
- result: array of the size of the inputs

### rc_charge_voltage

Gives the capacitor voltage while it charges through a resistor.

- `v_in`: volt
- `r`: ohm
- `c`: farad
- `time_s`: second
- result: array of the size of the inputs

### rc_cutoff_hz

Gives the cutoff frequency of an RC filter.

- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_discharge_voltage

Gives the capacitor voltage while it discharges through a resistor.

- `v_start`: volt
- `r`: ohm
- `c`: farad
- `time_s`: second
- result: array of the size of the inputs

### rc_highpass_gain

Gives the gain of an RC high-pass filter.

- `frequency_hz`: hertz
- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_highpass_phase_rad

Gives the phase of an RC high-pass filter.

- `frequency_hz`: hertz
- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_lowpass_gain

Gives the gain of an RC low-pass filter.

- `frequency_hz`: hertz
- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_lowpass_phase_rad

Gives the phase of an RC low-pass filter.

- `frequency_hz`: hertz
- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_pair_for_cutoff

Finds the standard resistor and a capacitor in range for a cutoff frequency.

- `frequency_hz`: hertz
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- `c_min_f`: farad
- `c_max_f`: farad
- result: struct with `r` (ohm) and `c` (farad)

### rc_time_constant

Gives the time constant of a resistor and a capacitor.

- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### rc_time_to_voltage

Gives the time to charge a capacitor from 0 V to a target voltage.

- `v_in`: volt
- `r`: ohm
- `c`: farad
- `v_target`: volt
- result: array of the size of the inputs

### reactance_capacitor

Gives the reactance of a capacitor.

- `frequency_hz`: hertz
- `capacitance_f`: farad
- result: array of the size of the inputs

### reactance_inductor

Gives the reactance of an inductor.

- `frequency_hz`: hertz
- `inductance_h`: henry
- result: array of the size of the inputs

### resistor_best_pair

Finds one part, or two in series or in parallel, nearest to a value.

- `value`: unit of the part
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: struct with `kind` (0 single, 1 series, 2 parallel), `first`, `second` and `value` (ohm)

### resistor_color_code

Gives the colour bands of an exact resistor value.

- `value`: unit of the part
- `tolerance_percent`: percent
- `bands`: number of bands
- result: row vector of the colour codes of the bands

### resistor_from_colors

Reads the value, tolerance and temperature coefficient from colour bands.

- `bands`: number of bands
- result: struct with `value` (ohm), `tolerance_percent`, `has_temp_coeff` and `temp_coeff_ppm`

### resistor_from_mark

Reads the value of a resistor from its mark (472, 4702, 4R7, 4K7, 4M7).

- `text`: text
- result: resistance in ohm

### rl_cutoff_hz

Gives the cutoff frequency of an RL filter.

- `r`: ohm
- `inductance_h`: henry
- result: array of the size of the inputs

### rl_time_constant

Gives the time constant of an inductor and a resistor.

- `inductance_h`: henry
- `r`: ohm
- result: array of the size of the inputs

### series

Gives the resistance of resistors in series.

- `values`: list of numbers
- result: array of the size of the inputs

### series_tolerance_percent

Gives the usual tolerance of an E series.

- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- result: array of the size of the inputs

### timer_555_astable

Gives the timing of a 555 timer that runs free.

- `ra`: ohm
- `rb`: ohm
- `c`: farad
- result: struct with `time_high_s`, `time_low_s`, `period_s`, `frequency_hz` and `duty`

### timer_555_monostable

Gives the pulse length of a 555 timer in one-shot mode.

- `r`: ohm
- `c`: farad
- result: array of the size of the inputs

### timer_555_parts

Finds standard resistors for a 555 frequency and duty with a given capacitor.

- `frequency_hz`: hertz
- `duty`: none (0.5 to 1)
- `series`: E series: 3, 6, 12, 24, 48, 96 or 192
- `c`: farad
- result: struct with `ra` and `rb` (ohm)

### tolerance

Makes a part value with a tolerance: the value and its standard deviation.

- `value`: unit of the part
- `percent`: percent
- result: struct with `value` (ohm or the unit of the part) and `std_dev`

### voltage_divider

Gives the output voltage of a divider.

- `v_in`: volt
- `r_top`: ohm
- `r_bottom`: ohm
- result: array of the size of the inputs

### voltage_divider_loaded

Gives the output voltage of a divider with a load on the lower resistor.

- `v_in`: volt
- `r_top`: ohm
- `r_bottom`: ohm
- `r_load`: ohm
- result: array of the size of the inputs

### watt_from_dbm

Converts dBm to watt.

- `dbm`: dBm
- result: array of the size of the inputs

### wheatstone_unknown

Gives the unknown resistor of a balanced bridge.

- `r1`: ohm
- `r2`: ohm
- `r3`: ohm
- result: array of the size of the inputs

### wheatstone_voltage

Gives the output voltage of a Wheatstone bridge.

- `v_in`: volt
- `r1`: ohm
- `r2`: ohm
- `r3`: ohm
- `r4`: ohm
- result: array of the size of the inputs

### wire_resistance

Gives the resistance of a wire.

- `length_m`: metre
- `area_m2`: square metre
- `resistivity_ohm_m`: ohm metre
- result: array of the size of the inputs

### wire_voltage_drop

Gives the voltage drop, the load voltage and the loss of a wire.

- `current_a`: ampere
- `length_m`: metre
- `area_mm2`: none
- `resistivity_ohm_m`: ohm metre
- `v_supply`: volt
- `circuit`: none
- result: struct with `resistance_ohm`, `drop_v`, `drop_percent`, `load_voltage_v` and `loss_w`

### wye_to_delta

Converts a wye network to the equivalent delta network.

- `r_a`: ohm
- `r_b`: ohm
- `r_c`: ohm
- result: struct with `r_ab`, `r_bc` and `r_ca` (ohm)

## Release notes

- 0.1.0: first release. One function for each plain function of the C interface.

## Technical notes

Run `tools/gate.sh` to build and test everything.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
