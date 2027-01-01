# RiceMath Circuits for Excel

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

This add-in puts the everyday formulas of electronics into Excel worksheet functions: Ohm's law, dividers, filters,
resonance, timers, LED resistors, standard resistor values, colour and number marks, wire gauges and decibels.
Each function name starts with `RM.CIRCUITS.`

## Install

1. Get the file `ricemath_circuits_xll.dll` (Windows, 64-bit Excel). Give it the new name `ricemath_circuits.xll`.
2. In Excel choose File, Options, Add-ins. At the bottom choose Manage: Excel Add-ins, then Go, then Browse.
3. Pick `ricemath_circuits.xll` and press OK. If Excel asks, allow the add-in to run.

The functions are now in the category "RiceMath Circuits" of the function list. Type `=RM.CIRCUITS.` in a cell to see them.

## Example

An LED needs 20 mA and drops 2 V. The supply is 5 V. Which resistor is needed?

```text
=RM.CIRCUITS.LED_RESISTOR(5, 2, 0.02)
```

The cell shows `150`. This is 150 ohm. The heat in that resistor is
`=RM.CIRCUITS.LED_RESISTOR_POWER_W(5, 2, 0.02)`, which shows `0.06` (watt).

## How to read an error

- `#NUM!` means that the library refused the numbers. For example, the supply is not above the LED voltage:
  `=RM.CIRCUITS.LED_RESISTOR(1, 2, 0.02)` shows `#NUM!`.
- `#VALUE!` means that an input is empty, is text where a number is needed, or is not a whole number where a whole number
  is needed.
- `=RM.CIRCUITS.LAST_ERROR()` shows the reason of the last error: the kind, the name of the input and the rule. After the
  error above it shows `invalid: v_supply: must be above v_forward`. After a good call it shows nothing.

Units: an input with no unit in its name is in SI units (volt, ampere, ohm, farad, henry, second, hertz) or has no unit.
A name that ends in `_mm`, `_hz`, `_h`, `_ah` or similar tells the unit.

## Functions

Series code (the input `series`): 0 is E3, 1 is E6, 2 is E12, 3 is E24, 4 is E48, 5 is E96, 6 is E192.

- `RM.CIRCUITS.ADC_CODE(v_in, v_ref, bits)`: whole number converter code, with `bits` from 1 to 24, positive `v_ref` and `v_in` from 0 to `v_ref`.
- `RM.CIRCUITS.ADC_VOLTAGE(code, v_ref, bits)`: voltage at the lower edge of a converter code, with whole number `code` from 0 to 2^bits - 1, positive `v_ref` and `bits` from 1 to 24.
- `RM.CIRCUITS.IS_E_SERIES(value, series)`: 1 when the value belongs to the series, otherwise 0.
- `RM.CIRCUITS.IDENTITY(value)`: returns a finite number unchanged, including signed zero. Non-finite results give `#NUM!`.
- `RM.CIRCUITS.REACTANCE_CAPACITOR(frequency_hz, capacitance_f)`: reactance of a capacitor, in ohm.
- `RM.CIRCUITS.REACTANCE_INDUCTOR(frequency_hz, inductance_h)`: reactance of an inductor, in ohm.
- `RM.CIRCUITS.RC_TIME_CONSTANT(r, c)`: R times C, in second.
- `RM.CIRCUITS.RL_TIME_CONSTANT(inductance_h, r)`: L divided by R, in second.
- `RM.CIRCUITS.RC_CHARGE_VOLTAGE(v_in, r, c, time_s)`: voltage of a charging capacitor that starts at 0 V, in volt.
- `RM.CIRCUITS.RC_DISCHARGE_VOLTAGE(v_start, r, c, time_s)`: voltage of a discharging capacitor, in volt.
- `RM.CIRCUITS.RC_TIME_TO_VOLTAGE(v_in, r, c, v_target)`: time to charge from 0 V to `v_target` (below `v_in`), in second.
- `RM.CIRCUITS.RC_CUTOFF_HZ(r, c)`: cutoff frequency of an RC filter, in hertz.
- `RM.CIRCUITS.RL_CUTOFF_HZ(r, inductance_h)`: cutoff frequency of an RL filter, in hertz.
- `RM.CIRCUITS.RC_LOWPASS_GAIN(frequency_hz, r, c)`: gain of a low-pass filter, a ratio (0.707 at the cutoff).
- `RM.CIRCUITS.RC_HIGHPASS_GAIN(frequency_hz, r, c)`: gain of a high-pass filter, a ratio.
- `RM.CIRCUITS.RC_LOWPASS_PHASE_RAD(frequency_hz, r, c)`: phase of a low-pass filter, in radian (0 to -pi/2).
- `RM.CIRCUITS.RC_HIGHPASS_PHASE_RAD(frequency_hz, r, c)`: phase of a high-pass filter, in radian (pi/2 to 0).
- `RM.CIRCUITS.LC_RESONANCE_HZ(inductance_h, capacitance_f)`: resonance frequency, in hertz.
- `RM.CIRCUITS.QUALITY_FACTOR_SERIES(r, inductance_h, capacitance_f)`: Q of a series circuit, no unit.
- `RM.CIRCUITS.QUALITY_FACTOR_PARALLEL(r, inductance_h, capacitance_f)`: Q of a parallel circuit, no unit.
- `RM.CIRCUITS.BANDWIDTH_HZ(center_hz, q)`: bandwidth, in hertz.
- `RM.CIRCUITS.CAPACITOR_ENERGY_J(capacitance_f, voltage)`: stored energy, in joule.
- `RM.CIRCUITS.INDUCTOR_ENERGY_J(inductance_h, current)`: stored energy, in joule.
- `RM.CIRCUITS.OHMS_LAW_VOLTAGE(current, resistance)`: voltage, in volt.
- `RM.CIRCUITS.OHMS_LAW_CURRENT(voltage, resistance)`: current, in ampere (resistance above 0).
- `RM.CIRCUITS.OHMS_LAW_RESISTANCE(voltage, current)`: resistance, in ohm (current above 0).
- `RM.CIRCUITS.POWER_FROM_VOLTAGE(voltage, resistance)`: power, in watt.
- `RM.CIRCUITS.POWER_FROM_CURRENT(current, resistance)`: power, in watt.
- `RM.CIRCUITS.VOLTAGE_DIVIDER(v_in, r_top, r_bottom)`: output voltage, in volt.
- `RM.CIRCUITS.VOLTAGE_DIVIDER_LOADED(v_in, r_top, r_bottom, r_load)`: output voltage with a load across `r_bottom`, in volt.
- `RM.CIRCUITS.CURRENT_DIVIDER(i_in, r_branch, r_other)`: current in `r_branch`, in ampere.
- `RM.CIRCUITS.WHEATSTONE_VOLTAGE(v_in, r1, r2, r3, r4)`: output voltage of the bridge, in volt.
- `RM.CIRCUITS.WHEATSTONE_UNKNOWN(r1, r2, r3)`: the unknown resistance of a balanced bridge, in ohm.
- `RM.CIRCUITS.WIRE_RESISTANCE(length_m, area_m2, resistivity_ohm_m)`: resistance of a wire, in ohm.
- `RM.CIRCUITS.AWG_DIAMETER_MM(gauge)`: wire diameter, in millimetre (gauge -3 to 60, whole number).
- `RM.CIRCUITS.AWG_AREA_MM2(gauge)`: wire cross-section, in square millimetre (gauge -3 to 60, whole number).
- `RM.CIRCUITS.AWG_FROM_DIAMETER_MM(diameter_mm)`: gauge of a diameter, with a fraction.
- `RM.CIRCUITS.NEAREST_E_SERIES(value, series)`: the standard value nearest by ratio.
- `RM.CIRCUITS.E_SERIES_BELOW(value, series)`: the largest standard value at most `value`.
- `RM.CIRCUITS.E_SERIES_ABOVE(value, series)`: the smallest standard value at least `value`.
- `RM.CIRCUITS.SERIES_TOLERANCE_PERCENT(series)`: the usual tolerance of the series, in percent.
- `RM.CIRCUITS.LED_RESISTOR(v_supply, v_forward, current_a)`: series resistor of an LED, in ohm.
- `RM.CIRCUITS.LED_RESISTOR_POWER_W(v_supply, v_forward, current_a)`: heat in that resistor, in watt.
- `RM.CIRCUITS.TIMER_555_MONOSTABLE(r, c)`: pulse length of a 555 timer, in second.
- `RM.CIRCUITS.OPAMP_GAIN_INVERTING(r_f, r_in)`: gain of an inverting amplifier, negative, no unit.
- `RM.CIRCUITS.OPAMP_GAIN_NONINVERTING(r_f, r_g)`: gain of a non-inverting amplifier, no unit.
- `RM.CIRCUITS.OPAMP_OUTPUT_DIFFERENCE(gain, v_plus, v_minus)`: output in volt, not limited by the supply.
- `RM.CIRCUITS.OPAMP_BANDWIDTH_HZ(gain_bandwidth_hz, noise_gain)`: bandwidth, in hertz.
- `RM.CIRCUITS.DB_FROM_POWER_RATIO(ratio)`: decibel of a power ratio (ratio above 0).
- `RM.CIRCUITS.DB_FROM_AMPLITUDE_RATIO(ratio)`: decibel of an amplitude ratio (ratio above 0).
- `RM.CIRCUITS.POWER_RATIO_FROM_DB(db)`: power ratio of a decibel value.
- `RM.CIRCUITS.AMPLITUDE_RATIO_FROM_DB(db)`: amplitude ratio of a decibel value.
- `RM.CIRCUITS.DBM_FROM_WATT(watt)`: dBm of a power in watt (0 dBm is 1 mW).
- `RM.CIRCUITS.WATT_FROM_DBM(dbm)`: watt of a power in dBm.
- `RM.CIRCUITS.BATTERY_LIFE_H(capacity_ah, current_a)`: ideal battery life, in hour.
- `RM.CIRCUITS.RESISTOR_FROM_MARK(text)`: ohm of a mark such as `472`, `4702`, `4R7`, `4K7` or `4M7`.
- `RM.CIRCUITS.CAPACITOR_FROM_MARK(text)`: picofarad of a mark such as `47`, `104`, `4n7`, `4p7` or `4u7`.
- `RM.CIRCUITS.LAST_ERROR()`: the reason of the last error, or empty text.

### Functions that are not in Excel

This add-in accepts scalar numbers or text and returns one number or text value. It has no range input or array
result handling. The functions below require lists, pairs or records. Use the library from another language for them.
Excel itself supports ranges and array results; this restriction belongs to this add-in.

- `adc_voltage_propagate`: not in Excel, requires correlation arrays and returns uncertainty and gradient outputs; this scalar XLL has no array or record handling.
- `adc_voltage_u`: not in Excel, returns a value, standard deviation and warning record; this scalar XLL has no record result handling.
- `capacitors_parallel_u`: not in Excel, takes a list of measured capacitances and returns uncertainty fields; this scalar XLL has no range or record handling.
- `capacitors_parallel`: not in Excel, takes a list of capacitances; this scalar XLL has no range input handling.
- `capacitors_series_u`: not in Excel, takes a list of measured capacitances and returns uncertainty fields; this scalar XLL has no range or record handling.
- `capacitors_series`: not in Excel, takes a list of capacitances; this scalar XLL has no range input handling.
- `delta_to_wye_propagate`: not in Excel, requires correlation arrays and returns uncertainty records and a Jacobian for three resistances; this scalar XLL has no array or record handling.
- `delta_to_wye_u`: not in Excel, returns uncertainty records for three resistances; this scalar XLL has no array or record result handling.
- `delta_to_wye`: not in Excel, returns three resistances; this scalar XLL has no array result handling.
- `divider_best_pair`: not in Excel, returns two resistor values; this scalar XLL has no pair result handling.
- `divider_from_e_series`: not in Excel, returns a divider choice record with resistor, voltage, current and power fields; this scalar XLL has no record result handling.
- `e_series_values`: not in Excel, returns a list of standard values; this scalar XLL has no array result handling.
- `impedance_rlc_parallel_propagate`: not in Excel, requires correlation arrays and returns uncertainty records and a Jacobian for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record handling.
- `impedance_rlc_parallel_u`: not in Excel, returns uncertainty records for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record result handling.
- `impedance_rlc_parallel`: not in Excel, returns real, imaginary, magnitude and phase fields; this scalar XLL has no record result handling.
- `impedance_rlc_series_propagate`: not in Excel, requires correlation arrays and returns uncertainty records and a Jacobian for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record handling.
- `impedance_rlc_series_u`: not in Excel, returns uncertainty records for real, imaginary, magnitude and phase fields; this scalar XLL has no array or record result handling.
- `impedance_rlc_series`: not in Excel, returns real, imaginary, magnitude and phase fields; this scalar XLL has no record result handling.
- `led_resistor_from_e_series`: not in Excel, returns an LED resistor choice record with resistor, current, power and efficiency fields; this scalar XLL has no record result handling.
- `parallel_exact`: not in Excel, takes a list of uint64 resistances and returns a numerator and denominator; this scalar XLL has no range or fraction result handling, and Excel numbers cannot preserve all uint64 integers.
- `parallel`: not in Excel, it takes a list of values.
- `rc_pair_for_cutoff`: not in Excel, returns a resistor and capacitor pair; this scalar XLL has no pair result handling.
- `resistor_best_pair`: not in Excel, returns a record with the pair kind and three values; this scalar XLL has no record result handling.
- `resistor_color_code_propagate`: not in Excel, requires correlation arrays and returns colour bands, uncertainty and gradient outputs; this scalar XLL has no array or record handling.
- `resistor_color_code_u`: not in Excel, returns a list of colour bands and an uncertainty record; this scalar XLL has no array or record result handling.
- `resistor_color_code`: not in Excel, returns a list of colour bands; this scalar XLL has no array result handling.
- `resistor_from_colors`: not in Excel, takes a list of colour bands and returns resistance, tolerance and temperature coefficient fields; this scalar XLL has no range or record handling.
- `series`: not in Excel, it takes a list of values.
- `timer_555_astable_propagate`: not in Excel, requires correlation arrays and returns uncertainty records and a Jacobian for five timing values; this scalar XLL has no array or record handling.
- `timer_555_astable_u`: not in Excel, returns uncertainty records for five timing values; this scalar XLL has no array or record result handling.
- `timer_555_astable`: not in Excel, returns five timing values; this scalar XLL has no record result handling.
- `timer_555_parts`: not in Excel, returns two resistor values; this scalar XLL has no pair result handling.
- `tolerance`: not in Excel, it gives a value with a standard deviation.
- `wire_voltage_drop_u`: not in Excel, returns five uncertainty records; this scalar XLL has no array or record result handling.
- `wire_voltage_drop`: not in Excel, returns resistance, voltage drop, drop percent, load voltage and power loss fields; this scalar XLL has no record result handling.
- `wye_to_delta_propagate`: not in Excel, requires correlation arrays and returns uncertainty records and a Jacobian for three resistances; this scalar XLL has no array or record handling.
- `wye_to_delta_u`: not in Excel, returns uncertainty records for three resistances; this scalar XLL has no array or record result handling.
- `wye_to_delta`: not in Excel, returns three resistances; this scalar XLL has no array result handling.

## Release notes

Version 0.1.0 (not released): the first version, with 58 worksheet functions (one of them is `RM.CIRCUITS.LAST_ERROR`)
and help text for each input.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

## Number types

The C names ending in `_f32`, `_ratio` and `_i64` have no wrapper here: the forms of this language come with its own task.
