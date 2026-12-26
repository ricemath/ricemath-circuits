# ricemath-circuits for Go

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

The Go package `circuits` gives everyday circuit formulas: Ohm's law, series and parallel
networks, dividers, reactance, filters and resonance. It uses the standard library only.
Each function returns a value and an error. An error names the argument and the rule.

## Install

```
go get github.com/ricemath/ricemath-circuits/go
```

The module needs Go 1.24 or later. It has no other dependency.

## Example

```go
package main

import (
	"errors"
	"fmt"

	circuits "github.com/ricemath/ricemath-circuits/go"
)

func main() {
	v, err := circuits.VoltageDivider(5, 10000, 10000)
	fmt.Println(v, err)

	_, err = circuits.OhmsLawCurrent(5, 0)
	var ce *circuits.Error
	if errors.As(err, &ce) {
		fmt.Println(ce.Kind, ce.Arg)
	}
	fmt.Println(errors.Is(err, circuits.ErrNotPositive))
}
```

Output:

```
2.5 <nil>
not positive resistance
true
```

## Errors

A function that refuses an input returns `*circuits.Error`. It has three fields: `Kind`,
`Arg` (the name of the argument) and `Rule`. The text of the error is the argument name
and the rule.

Use `errors.Is(err, circuits.ErrNotPositive)` to test the kind. Use `errors.As` to get
the `*circuits.Error` and read `Arg`. The kinds are `ErrNotFinite`, `ErrNotPositive`,
`ErrNegative`, `ErrEmpty`, `ErrResult` and `ErrZeroSum`.

## Functions

Each function returns a `float64` and an error. A value is in the unit of the part:
ohm, farad, henry, volt, ampere, watt, hertz, second or joule. A valid value is finite.

### Ohm's law and power

- `OhmsLawVoltage(current, resistance)`: I R in volt. Current in ampere, resistance in ohm, not negative.
- `OhmsLawCurrent(voltage, resistance)`: V / R in ampere. Resistance above 0.
- `OhmsLawResistance(voltage, current)`: V / I in ohm. Current above 0.
- `PowerFromVoltage(voltage, resistance)`: V^2 / R in watt. Resistance above 0.
- `PowerFromCurrent(current, resistance)`: I^2 R in watt. Resistance not negative.

### Networks and dividers

- `Series(values)`: the sum of resistances in ohm. At least one value, none negative.
- `Parallel(values)`: one over the sum of the reciprocals, in ohm. At least one value, none negative.
- `CapacitorsSeries(values)`: the capacitance in farad of capacitors in series.
- `CapacitorsParallel(values)`: the capacitance in farad of capacitors in parallel, the sum.
- `VoltageDivider(vIn, rTop, rBottom)`: v_in r_bottom / (r_top + r_bottom) in volt.
- `CurrentDivider(iIn, rBranch, rOther)`: the current in `rBranch` in ampere, i_in r_other / (r_branch + r_other).

### Reactance, filters and resonance

- `ReactanceCapacitor(frequencyHz, capacitanceF)`: 1 / (2 pi f C) in ohm.
- `ReactanceInductor(frequencyHz, inductanceH)`: 2 pi f L in ohm.
- `RcTimeConstant(r, c)`: R C in second.
- `RlTimeConstant(inductanceH, r)`: L / R in second.
- `RcChargeVoltage(vIn, r, c, timeS)`: v_in (1 - exp(-t / (R C))) in volt.
- `RcDischargeVoltage(vStart, r, c, timeS)`: v_start exp(-t / (R C)) in volt.
- `RcCutoffHz(r, c)`: 1 / (2 pi R C) in hertz.
- `RlCutoffHz(r, inductanceH)`: R / (2 pi L) in hertz.
- `RcLowpassGain(frequencyHz, r, c)` and `RcHighpassGain(frequencyHz, r, c)`: the gain, 1 / sqrt(2) at the cutoff.
- `RcLowpassPhaseRad(frequencyHz, r, c)` (0 to -pi/2) and `RcHighpassPhaseRad(frequencyHz, r, c)` (pi/2 to 0): the phase in radian.
- `LcResonanceHz(inductanceH, capacitanceF)`: 1 / (2 pi sqrt(L C)) in hertz.
- `QualityFactorSeries(r, inductanceH, capacitanceF)`: sqrt(L / C) / R.
- `BandwidthHz(centerHz, q)`: center_hz / q in hertz.
- `CapacitorEnergyJ(capacitanceF, voltage)`: C V^2 / 2 in joule.
- `InductorEnergyJ(inductanceH, current)`: L I^2 / 2 in joule.

## Release notes

- First release: the functions above, the error type and its kinds.

## Functions that this package does not have yet

Each function below is in the Rust crate. It has no Go version in this release. The reason
is the same for each: the Go package covers the network and reactance functions first, and the
other groups follow in later releases. The `_u` and `_propagate` forms of uncertainty are
also not in the package.

- `adc_code`: not ported yet; planned for a later release
- `adc_voltage`: not ported yet; planned for a later release
- `amplitude_ratio_from_db`: not ported yet; planned for a later release
- `awg_area_mm2`: not ported yet; planned for a later release
- `awg_diameter_mm`: not ported yet; planned for a later release
- `awg_from_diameter_mm`: not ported yet; planned for a later release
- `battery_life_h`: not ported yet; planned for a later release
- `capacitor_from_mark`: not ported yet; planned for a later release
- `db_from_amplitude_ratio`: not ported yet; planned for a later release
- `db_from_power_ratio`: not ported yet; planned for a later release
- `dbm_from_watt`: not ported yet; planned for a later release
- `delta_to_wye`: not ported yet; planned for a later release
- `divider_best_pair`: not ported yet; planned for a later release
- `e_series_above`: not ported yet; planned for a later release
- `e_series_below`: not ported yet; planned for a later release
- `e_series_values`: not ported yet; planned for a later release
- `impedance_rlc_parallel`: not ported yet; planned for a later release
- `impedance_rlc_series`: not ported yet; planned for a later release
- `is_e_series`: not ported yet; planned for a later release
- `divider_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `led_resistor_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `led_resistor`: not ported yet; planned for a later release
- `led_resistor_power_w`: not ported yet; planned for a later release
- `nearest_e_series`: not ported yet; planned for a later release
- `opamp_bandwidth_hz`: not ported yet; planned for a later release
- `opamp_gain_inverting`: not ported yet; planned for a later release
- `opamp_gain_noninverting`: not ported yet; planned for a later release
- `opamp_output_difference`: not ported yet; planned for a later release
- `parallel_exact`: not ported yet; planned for a later release
- `power_ratio_from_db`: not ported yet; planned for a later release
- `quality_factor_parallel`: not ported yet; planned for a later release
- `rc_pair_for_cutoff`: not ported yet; planned for a later release
- `rc_time_to_voltage`: not ported yet; planned for a later release
- `resistor_best_pair`: not ported yet; planned for a later release
- `resistor_color_code`: not ported yet; planned for a later release
- `resistor_from_colors`: not ported yet; planned for a later release
- `resistor_from_mark`: not ported yet; planned for a later release
- `series_tolerance_percent`: not ported yet; planned for a later release
- `timer_555_astable`: not ported yet; planned for a later release
- `timer_555_monostable`: not ported yet; planned for a later release
- `timer_555_parts`: not ported yet; planned for a later release
- `tolerance`: not ported yet; planned for a later release
- `voltage_divider_loaded`: not ported yet; planned for a later release
- `wire_voltage_drop`: It gives a record of several results; the single functions that it joins are in this language.
- `watt_from_dbm`: not ported yet; planned for a later release
- `wheatstone_unknown`: not ported yet; planned for a later release
- `wheatstone_voltage`: not ported yet; planned for a later release
- `wire_resistance`: not ported yet; planned for a later release
- `wye_to_delta`: not ported yet; planned for a later release

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
