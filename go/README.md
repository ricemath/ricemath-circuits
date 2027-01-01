# ricemath-circuits for Go

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

The Go package `circuits` gives everyday circuit formulas: Ohm's law, series and parallel
networks, dividers, reactance, filters and resonance. It uses the standard library only.
Each function returns a value and an error. An error names the argument and the rule.

## Install

After the first release, get the module with:

```
go get ricemath.com/circuits
```

The module needs Go 1.24 or later. It has no other dependency.

## Example

```go
package main

import (
	"errors"
	"fmt"

	circuits "ricemath.com/circuits"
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

### Uncertain numbers, more networks and more reactance

A `Measured` is a value with a standard deviation (`NewMeasured`, `Exact`, `Tolerance`). A function
with the ending `U` takes one `Measured` for each input and returns an `Uncertain` (value, standard
deviation and an optional warning `near_limit`). A function with the ending `Propagate` takes the
values, the standard deviations and an optional correlation matrix (`nil` for none) and also returns
the exact gradient (or the Jacobian, one row for each output). The standard deviation of a result is
sqrt(sum g_i g_j u_i u_j r_ij). Units are as the plain function. A function with several outputs gives
`[3]float64` (`DeltaToWye`, `WyeToDelta`, in ohm) or an `Impedance` (real, imaginary and magnitude in ohm, phase in radian).

- `ParallelExact(values)`: returns the exact parallel value 1 / sum(1 / x) of integer resistances as a fraction in lowest terms (numerator, denominator). Values above 0, at least one; the fraction must fit in uint64.
- `VoltageDividerLoaded(vIn, rTop, rBottom, rLoad)`: returns the output volt of a divider with a load resistance in parallel with r_bottom: v_in (r_bottom || r_load) / (r_top + r_bottom || r_load).
- `VoltageDividerLoadedU(vIn, rTop, rBottom, rLoad)`: is VoltageDividerLoaded for measured inputs.
- `VoltageDividerLoadedPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `WheatstoneVoltage(vIn, r1, r2, r3, r4)`: returns the bridge output v_in (r3 / (r1 + r3) - r4 / (r2 + r4)) in volt.
- `WheatstoneVoltageU(vIn, r1, r2, r3, r4)`: is WheatstoneVoltage for measured inputs.
- `WheatstoneVoltagePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `WheatstoneUnknown(r1, r2, r3)`: returns r2 r3 / r1 in ohm, the unknown resistance of a balanced bridge.
- `WheatstoneUnknownU(r1, r2, r3)`: is WheatstoneUnknown for measured inputs.
- `WheatstoneUnknownPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `RcTimeToVoltage(vIn, r, c, vTarget)`: returns the time in second that an RC circuit needs to reach v_target from 0 with the source v_in: -R C ln(1 - v_target / v_in).
- `RcTimeToVoltageU(vIn, r, c, vTarget)`: is RcTimeToVoltage for measured inputs.
- `RcTimeToVoltagePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `QualityFactorParallel(r, inductanceH, capacitanceF)`: returns R sqrt(C / L), the quality factor of a parallel RLC circuit.
- `QualityFactorParallelU(r, inductanceH, capacitanceF)`: is QualityFactorParallel for measured inputs.
- `QualityFactorParallelPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `DeltaToWye(rAB, rBC, rCA)`: returns the wye resistances [r_a, r_b, r_c] in ohm of a delta r_ab, r_bc, r_ca.
- `DeltaToWyeU(rAB, rBC, rCA)`: is DeltaToWye for measured inputs.
- `DeltaToWyePropagate(values, stdDevs, correlation)`: gives the outputs, the exact Jacobian and correlated inputs.
- `WyeToDelta(rA, rB, rC)`: returns the delta resistances [r_ab, r_bc, r_ca] in ohm of a wye r_a, r_b, r_c.
- `WyeToDeltaU(rA, rB, rC)`: is WyeToDelta for measured inputs.
- `WyeToDeltaPropagate(values, stdDevs, correlation)`: gives the outputs, the exact Jacobian and correlated inputs.
- `ImpedanceRlcSeries(frequencyHz, r, inductanceH, capacitanceF)`: returns the impedance of R, L and C in series at a frequency in hertz.
- `ImpedanceRlcSeriesU(f, r, l, c)`: is ImpedanceRlcSeries for measured inputs; the outputs are real, imag, magnitude, phase.
- `ImpedanceRlcSeriesPropagate(values, stdDevs, correlation)`: gives the outputs, the exact Jacobian and correlated inputs.
- `ImpedanceRlcParallel(frequencyHz, r, inductanceH, capacitanceF)`: returns the impedance of R, L and C in parallel at a frequency in hertz.
- `ImpedanceRlcParallelU(f, r, l, c)`: is ImpedanceRlcParallel for measured inputs; the outputs are real, imag, magnitude, phase.
- `ImpedanceRlcParallelPropagate(values, stdDevs, correlation)`: gives the outputs, the exact Jacobian and correlated inputs.
- `OhmsLawVoltageU(current, resistance)`: is OhmsLawVoltage for measured inputs.
- `OhmsLawVoltagePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OhmsLawCurrentU(voltage, resistance)`: is OhmsLawCurrent for measured inputs.
- `OhmsLawCurrentPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OhmsLawResistanceU(voltage, current)`: is OhmsLawResistance for measured inputs.
- `OhmsLawResistancePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `PowerFromVoltageU(voltage, resistance)`: is PowerFromVoltage for measured inputs.
- `PowerFromVoltagePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `PowerFromCurrentU(current, resistance)`: is PowerFromCurrent for measured inputs.
- `PowerFromCurrentPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `ReactanceCapacitorU(frequencyHz, capacitanceF)`: is ReactanceCapacitor for measured inputs.
- `ReactanceCapacitorPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `ReactanceInductorU(frequencyHz, inductanceH)`: is ReactanceInductor for measured inputs.
- `ReactanceInductorPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `RcTimeConstantU(r, c)`: is RcTimeConstant for measured inputs.
- `RcTimeConstantPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `RlTimeConstantU(inductanceH, r)`: is RlTimeConstant for measured inputs.
- `RlTimeConstantPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `QualityFactorSeriesU(r, inductanceH, capacitanceF)`: is QualityFactorSeries for measured inputs.
- `QualityFactorSeriesPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `NewMeasured(value, stdDev)`: makes a Measured; the standard deviation must be finite and not negative.
- `Exact(value)`: makes a Measured with standard deviation 0.
- `RcPairForCutoff(frequencyHz, series, cMinF, cMaxF)`: gives an `RcPair{R, C}` in ohm and farad: the resistor and the capacitor of the E series (a name from "E3" to "E192") with the smallest relative error of the cutoff 1 / (2 pi R C) and C from cMinF to cMaxF; an equal error takes the smaller C, then the smaller R. Errors: `frequency_hz` or `c_min_f` not above 0, `c_max_f` below `c_min_f` or above 1e15, an unknown `series`, and `c_min_f` (kind empty) when no series value is in range. No `U` or `Propagate` form (a step function).
- `Tolerance(value, percent)`: gives a part with a tolerance as a Measured: std_dev = percent / 100 |value| / sqrt(3) (uniform distribution, JCGM 100:2008 clause 4.3.7).

### E series, best pairs, colour codes and marks

A series name is "E3", "E6", "E12", "E24", "E48", "E96" or "E192". The error of a bad name has kind empty and `series` as the argument. The tables come from spec/e_series.tsv and spec/color_codes.tsv. A `U` or `Propagate` form of a step function gives the standard deviation 0 and the gradient 0; it fails with kind `ErrUnavailable` when the value is within 2 standard deviations of a step.

- `ESeriesValues(series)`: gives the digits of the series, from 100 up (the mantissa times 100; 470 is 4.7).
- `ESeriesBelow(value, series)`: gives the largest series value at most `value` (any unit, from 1e-12 to 1e15). Errors: `value` (kind `ErrNotFinite` or `ErrOutOfRange`). Forms: `ESeriesBelowU(value Measured, series)`, `ESeriesBelowPropagate(values, stdDevs, correlation, series)`.
- `ESeriesAbove(value, series)`: gives the smallest series value at least `value`. Same range and errors. Forms: `ESeriesAboveU(value Measured, series)`, `ESeriesAbovePropagate(values, stdDevs, correlation, series)`.
- `NearestESeries(value, series)`: gives the series value nearest to `value` by ratio; a tie gives the lower value. Same range and errors. Forms: `NearestESeriesU(value Measured, series)`, `NearestESeriesPropagate(values, stdDevs, correlation, series)`.
- `IsESeries(value, series)`: gives true when `value` is a series value in some decade from 1e-12 to 1e15; false for any other input, with no error.
- `SeriesTolerancePercent(series)`: gives the usual tolerance in percent (E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5). Errors: `series`; E3 has kind `ErrNoValue`, because no free source gives its tolerance.
- `DividerBestPair(ratio, series, totalMin, totalMax)`: gives `top` and `bottom` in ohm: the pair of series values with bottom / (top + bottom) nearest to `ratio` (above 0, below 1) and the total from `totalMin` to `totalMax`. An equal error takes the smaller total, then the smaller top. Errors: `ratio`, `total_min`, `total_max`, `series`, and `total_min` (kind empty) when no pair has a total in range.
- `ResistorBestPair(value, series)`: gives a `ResistorPair{Kind, First, Second, Value}` in ohm: one part (`PairSingle`), two in series or two in parallel with the value nearest to `value` (from 1e-12 to 1e15) by ratio. An equal error takes the kind in that order, then the smaller parts. Errors: `value`, `series`.
- `ResistorFromColors(bands)`: gives a `ResistorColors{Value, TolerancePercent, HasTempCoeff, TempCoeffPpm}` for 3, 4, 5 or 6 `Color` bands: value in ohm, tolerance in percent (20 when there is no tolerance band) and the temperature coefficient in ppm per kelvin (6 bands). Errors: `bands`; kind `ErrNoValue` for a temperature colour with no value in the table.
- `ResistorColorCode(value, tolerancePercent, bands)`: gives the `[]Color` of 3, 4 or 5 bands of a resistor of exactly `value` ohm (from 0.1 to 1e12) with a tolerance of 0.1, 0.25, 0.5, 1, 2, 5, 10 or 20 percent (20 for 3 bands). Errors: `bands`, `value`, `tolerance_percent`. Forms: `ResistorColorCodeU(value Measured, tolerancePercent, bands)` and `ResistorColorCodePropagate(values, stdDevs, correlation, tolerancePercent, bands)`; each gives the colours as a last result.
- `ResistorFromMark(text)`: gives ohm from a mark of 3 or 4 characters: `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`.
- `CapacitorFromMark(text)`: gives picofarad from a mark of 1 to 4 characters: `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`.

### LED, timer, amplifier, decibel, converter, battery and wire

Each function below has a `U` form (measured inputs) and a `Propagate` form (values, standard deviations,
an optional correlation matrix and the exact gradient), except `Timer555Parts`, `AdcCode`, `AwgDiameterMm`
and `AwgAreaMm2`, which are step or table functions. `AdcVoltageU` and `AdcVoltagePropagate` also take the
integer `code` and `bits`. Units are volt, ampere, ohm, farad, second, hertz, watt and hour.

- `LedResistor(vSupply, vForward, currentA)`: returns (v_supply - v_forward) / current_a in ohm. `v_forward` not negative, `current_a` above 0, `v_supply` above `v_forward`.
- `LedResistorPowerW(vSupply, vForward, currentA)`: returns (v_supply - v_forward) current_a in watt, the heat in the resistor. Same limits.
- `Timer555Astable(ra, rb, c)`: returns an `Astable555` with `TimeHighS` ln 2 (ra + rb) c, `TimeLowS` ln 2 rb c (second), `PeriodS`, `FrequencyHz` and `Duty`. `ra`, `rb` in ohm and `c` in farad, all above 0. `Timer555AstableU` returns five `Uncertain` values in that order; `Timer555AstablePropagate` gives the outputs and the Jacobian.
- `Timer555Monostable(r, c)`: returns the pulse time ln 3 R C in second. Both above 0.
- `Timer555Parts(frequencyHz, duty, series, c)`: returns the resistors `ra` and `rb` in ohm, taken from the E series `series` ("E3" to "E192"), that give the frequency in hertz and the duty (above 1/2 and below 1) with the capacitor `c` in farad.
- `OpampGainInverting(rF, rIn)`: returns the gain -r_f / r_in. `r_f` not negative, `r_in` above 0, in ohm.
- `OpampGainNoninverting(rF, rG)`: returns the gain 1 + r_f / r_g. `r_f` not negative, `r_g` above 0, in ohm.
- `OpampOutputDifference(gain, vPlus, vMinus)`: returns gain (v_plus - v_minus) in volt. All inputs finite.
- `OpampBandwidthHz(gainBandwidthHz, noiseGain)`: returns gain_bandwidth_hz / noise_gain in hertz. Both above 0.
- `DbFromPowerRatio(ratio)`: returns 10 log10(ratio) in decibel. `ratio` above 0.
- `DbFromAmplitudeRatio(ratio)`: returns 20 log10(ratio) in decibel. `ratio` above 0.
- `PowerRatioFromDb(db)`: returns 10^(db / 10), the power ratio of a level in decibel.
- `AmplitudeRatioFromDb(db)`: returns 10^(db / 20), the amplitude ratio of a level in decibel.
- `DbmFromWatt(watt)`: returns 10 log10(watt / 1 mW) in dBm. `watt` above 0.
- `WattFromDbm(dbm)`: returns 10^(dbm / 10) / 1000 in watt.
- `AdcCode(vIn, vRef, bits)`: returns the code floor(v_in / v_ref 2^bits) of an ideal converter, at most 2^bits - 1, as `uint32`. `v_in` from 0 to `v_ref` volt, `v_ref` above 0, `bits` from 1 to 24.
- `AdcVoltage(code, vRef, bits)`: returns code / 2^bits v_ref in volt. `code` below 2^bits.
- `AdcVoltageU(code, vRef, bits)`: is AdcVoltage for a measured `vRef`.
- `AdcVoltagePropagate(code, bits, values, stdDevs, correlation)`: gives the result and the gradient for `v_ref`.
- `BatteryLifeH(capacityAh, currentA)`: returns capacity_ah / current_a in hour. Both above 0.
- `AwgDiameterMm(gauge)`: returns the diameter in millimetre of an AWG gauge from -3 (4/0) to 60.
- `AwgAreaMm2(gauge)`: returns the area pi / 4 d^2 in square millimetre of an AWG gauge from -3 to 60.
- `AwgFromDiameterMm(diameterMm)`: returns the fractional AWG gauge of a diameter in millimetre, from that of gauge 60 to that of gauge -3.
- `WireResistance(lengthM, areaM2, resistivityOhmM)`: returns rho L / A in ohm. `length_m` and `resistivity_ohm_m` not negative, `area_m2` above 0.

- `LedResistorU(m1, m2, m3)`: is LedResistor for measured inputs (`Measured`).
- `LedResistorPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `LedResistorPowerWU(m1, m2, m3)`: is LedResistorPowerW for measured inputs (`Measured`).
- `LedResistorPowerWPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `Timer555AstableU(m1, m2, m3)`: is Timer555Astable for measured inputs (`Measured`).
- `Timer555AstablePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `Timer555MonostableU(m1, m2)`: is Timer555Monostable for measured inputs (`Measured`).
- `Timer555MonostablePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OpampGainInvertingU(m1, m2)`: is OpampGainInverting for measured inputs (`Measured`).
- `OpampGainInvertingPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OpampGainNoninvertingU(m1, m2)`: is OpampGainNoninverting for measured inputs (`Measured`).
- `OpampGainNoninvertingPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OpampOutputDifferenceU(m1, m2, m3)`: is OpampOutputDifference for measured inputs (`Measured`).
- `OpampOutputDifferencePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `OpampBandwidthHzU(m1, m2)`: is OpampBandwidthHz for measured inputs (`Measured`).
- `OpampBandwidthHzPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `DbFromPowerRatioU(m1)`: is DbFromPowerRatio for measured inputs (`Measured`).
- `DbFromPowerRatioPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `DbFromAmplitudeRatioU(m1)`: is DbFromAmplitudeRatio for measured inputs (`Measured`).
- `DbFromAmplitudeRatioPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `PowerRatioFromDbU(m1)`: is PowerRatioFromDb for measured inputs (`Measured`).
- `PowerRatioFromDbPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `AmplitudeRatioFromDbU(m1)`: is AmplitudeRatioFromDb for measured inputs (`Measured`).
- `AmplitudeRatioFromDbPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `DbmFromWattU(m1)`: is DbmFromWatt for measured inputs (`Measured`).
- `DbmFromWattPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `WattFromDbmU(m1)`: is WattFromDbm for measured inputs (`Measured`).
- `WattFromDbmPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `BatteryLifeHU(m1, m2)`: is BatteryLifeH for measured inputs (`Measured`).
- `BatteryLifeHPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `AwgFromDiameterMmU(m1)`: is AwgFromDiameterMm for measured inputs (`Measured`).
- `AwgFromDiameterMmPropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.
- `WireResistanceU(m1, m2, m3)`: is WireResistance for measured inputs (`Measured`).
- `WireResistancePropagate(values, stdDevs, correlation)`: gives the result, the exact gradient and correlated inputs.

### More forms with uncertainty

- `BandwidthHzU(centerHz, q)`: is BandwidthHz for measured inputs.
- `BandwidthHzPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `CapacitorEnergyJU(capacitanceF, voltage)`: is CapacitorEnergyJ for measured inputs.
- `CapacitorEnergyJPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `CurrentDividerU(iIn, rBranch, rOther)`: is CurrentDivider for measured inputs.
- `CurrentDividerPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `InductorEnergyJU(inductanceH, current)`: is InductorEnergyJ for measured inputs.
- `InductorEnergyJPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `LcResonanceHzU(inductanceH, capacitanceF)`: is LcResonanceHz for measured inputs.
- `LcResonanceHzPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcChargeVoltageU(vIn, r, c, timeS)`: is RcChargeVoltage for measured inputs.
- `RcChargeVoltagePropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcCutoffHzU(r, c)`: is RcCutoffHz for measured inputs.
- `RcCutoffHzPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcDischargeVoltageU(vStart, r, c, timeS)`: is RcDischargeVoltage for measured inputs.
- `RcDischargeVoltagePropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcHighpassGainU(frequencyHz, r, c)`: is RcHighpassGain for measured inputs.
- `RcHighpassGainPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcHighpassPhaseRadU(frequencyHz, r, c)`: is RcHighpassPhaseRad for measured inputs.
- `RcHighpassPhaseRadPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcLowpassGainU(frequencyHz, r, c)`: is RcLowpassGain for measured inputs.
- `RcLowpassGainPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RcLowpassPhaseRadU(frequencyHz, r, c)`: is RcLowpassPhaseRad for measured inputs.
- `RcLowpassPhaseRadPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `RlCutoffHzU(r, inductanceH)`: is RlCutoffHz for measured inputs.
- `RlCutoffHzPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `VoltageDividerU(vIn, rTop, rBottom)`: is VoltageDivider for measured inputs.
- `VoltageDividerPropagate(values, stdDevs, correlation)`: gives the result, exact gradient and correlated inputs.
- `SeriesU(values)`: gives the series resistance in ohm of independent measured parts.
- `ParallelU(values)`: gives the parallel resistance in ohm of independent measured parts.
- `CapacitorsSeriesU(values)`: gives the series capacitance in farad of independent measured parts.
- `CapacitorsParallelU(values)`: gives the parallel capacitance in farad of independent measured parts.
- `WireVoltageDropU(currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit)`: gives five uncertain outputs: resistance in ohm, drop in volt, drop in percent, load voltage in volt and conductor loss in watt. Length is one way in metre; area is square millimetre; resistivity is ohm metre. Choose `TwoWire` for go and return conductors or `ThreePhase` for a balanced resistive load with a line-to-line supply. The nominal drop must be below the supply voltage.

## Release notes

- Added: all network, filter, resonance, energy and wire-drop forms with uncertainty.

- First release: the functions above, the error type and its kinds.
- Added: network, reactance and uncertain-number functions with their `U` and `Propagate` forms.
- Added: E series, best pairs, colour codes and marks.
- Added: LED, 555 timer, amplifier, decibel, converter, battery and wire functions with their `U` and `Propagate` forms.

## Record results

Whole circuit results:

- `DividerFromESeries(vIn, vOut, series, totalMin, totalMax)` returns `DividerChoice`: top and bottom ohm, real output volt, error percent, current ampere, top and bottom watt and source ohm.
- `LedResistorFromESeries(vSupply, vForward, currentA, ledsInSeries, series)` returns `LedResistorChoice`: ideal and selected ohm, real current ampere, resistor, LED and supply watt and efficiency ratio.
- `WireVoltageDrop(currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit)` returns `WireDrop`: conductor ohm, drop volt, drop percent, load volt and loss watt. Length is one way; `circuit` is `TwoWire` or `ThreePhase`.


---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
