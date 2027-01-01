# RiceMath.Circuits

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for C#, F# and Visual Basic: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a value with its standard deviation (`...U`) and a form that spreads the errors of many inputs (`...Propagate`).

The assembly calls the C library `ricemath_circuits_capi`. It has no other dependency.

## Install

```text
dotnet add package RiceMath.Circuits
```

The package targets `net10.0`, has no package dependency and holds the C library for each platform. The loader finds it with no setting. Platforms:

- Linux x64 (`linux-x64`) and Linux arm64 (`linux-arm64`)
- macOS x64 (`osx-x64`) and macOS arm64 (`osx-arm64`)
- Windows x64 (`win-x64`)

To use a library in another place, set the environment variable `RICEMATH_CIRCUITS_LIB` to its full path. When the library is not found, the error names the variable and the file name.

## Example

```csharp
using RiceMath.Circuits;

Console.WriteLine(Circuits.RcCutoffHz(10000.0, 1e-8));
Console.WriteLine(string.Join(", ", Circuits.ResistorColorCode(4700.0, 5.0, 4)));
Console.WriteLine(Circuits.BandwidthHzU(new Measured(1000.0, 10.0), new Measured(5.0, 0.1)));
Console.WriteLine(Circuits.NearestESeries(4800.0, ESeries.E12));
try
{
    Circuits.RcCutoffHz(-1.0, 1e-8);
}
catch (CircuitsException error)
{
    Console.WriteLine($"{error.Kind} {error.Argument} {error.Reason}");
}
```

Output:

```text
1591.5494309189535
Yellow, Violet, Red, Gold
Uncertain { Value = 200, StdDev = 4.47213595499958, Warning = None }
4700
Invalid r must be above 0
```

F# calls the same assembly:

```fsharp
open RiceMath.Circuits

printfn "%f" (Circuits.RcCutoffHz(10000.0, 1e-8))
```

Visual Basic too:

```vb
Imports RiceMath.Circuits

Module Program
    Sub Main()
        Console.WriteLine(Circuits.RcCutoffHz(10000.0, 0.00000001))
    End Sub
End Module
```

## Values

- A number is a `double`. Units are in the table below (volt, ohm, farad, henry, hertz, second, watt).
- A list is a `ReadOnlySpan<double>` (an array converts to it).
- An E series is `ESeries.E3` to `ESeries.E192`. A colour is a `ResistorColor`. Text (`ResistorFromMark`) is a `string`.
- A value with a tolerance is a `Measured(value, stdDev)`. A method that ends in `U` takes such values and gives an `Uncertain` with a `Warning` (`None`, `NearLimit` or `OutsideCalibration`).
- A method that ends in `Propagate` takes `values`, `stdDevs` and an optional `correlation` (n by n numbers, row by row). It gives the result and its gradient.
- A method with one result returns it. A method with several results returns a tuple with named items.
- The methods use no global state and can be called from several threads.
- No function takes a callback, so no function is left out: every function of the C library has a method.

## Errors

A rejected input throws a `CircuitsException`. It has:

- `Kind`: a `CircuitsErrorKind`: `Invalid` (a value outside its range, or a name that is not known), `Length` (a list of the wrong size), `Overflow`, `Null` or `Internal` (a fault of the library).
- `Argument`: the name of the argument.
- `Reason`: the rule, in plain words.

The program goes on after the exception. A status code of the C library never reaches your code as a number.

## Functions

Every function of the library is listed, with its `U` and `Propagate` forms.

<!-- functions:begin (written by tools/gen_csharp.py) -->
| Method | Inputs | Result | What it does |
| --- | --- | --- | --- |
| `AdcCode` | `double vIn, double vRef, uint bits` | `uint` | floor(v_in / v_ref 2^bits), at most 2^bits - 1; `bits` 1 to 24; `v_in` from 0 to `v_ref`; no `_u` form (a step function). `adc_voltage(code, v_ref, bits)`: code / 2^bits v_ref, the lower edge of the code; `adc_voltage_u(code, v_ref, bits)` takes a `Measured` `v_ref`; `adc_voltage_propagate(code, bits, values, std_devs, correlation)` takes one value. |
| `AdcVoltage` | `uint code, double vRef, uint bits` | `double` | Units: code, V, none -> V. |
| `AdcVoltagePropagate` | `uint code, uint bits, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `AdcVoltage` with uncertainty. |
| `AdcVoltageU` | `uint code, Measured vRef, uint bits` | `Uncertain` | Form of `AdcVoltage` with uncertainty. |
| `AmplitudeRatioFromDb` | `double db` | `double` | Units: dB -> none. |
| `AmplitudeRatioFromDbPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `AmplitudeRatioFromDb` with uncertainty. |
| `AmplitudeRatioFromDbU` | `Measured db` | `Uncertain` | Form of `AmplitudeRatioFromDb` with uncertainty. |
| `AwgAreaMm2` | `int gauge` | `double` | gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`. |
| `AwgDiameterMm` | `int gauge` | `double` | gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`. |
| `AwgFromDiameterMm` | `double diameterMm` | `double` | the fractional gauge. |
| `AwgFromDiameterMmPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `AwgFromDiameterMm` with uncertainty. |
| `AwgFromDiameterMmU` | `Measured diameterMm` | `Uncertain` | Form of `AwgFromDiameterMm` with uncertainty. |
| `BandwidthHz` | `double centerHz, double q` | `double` | Units: Hz, number -> Hz. |
| `BandwidthHzPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `BandwidthHz` with uncertainty. |
| `BandwidthHzU` | `Measured centerHz, Measured q` | `Uncertain` | Form of `BandwidthHz` with uncertainty. |
| `BatteryLifeH` | `double capacityAh, double currentA` | `double` | capacity_ah / current_a in hour, an ideal value. |
| `BatteryLifeHPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `BatteryLifeH` with uncertainty. |
| `BatteryLifeHU` | `Measured capacityAh, Measured currentA` | `Uncertain` | Form of `BatteryLifeH` with uncertainty. |
| `CapacitorEnergyJ` | `double capacitanceF, double voltage` | `double` | C V^2 / 2. `inductor_energy_j(inductance_h, current)`: L I^2 / 2. |
| `CapacitorEnergyJPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `CapacitorEnergyJ` with uncertainty. |
| `CapacitorEnergyJU` | `Measured capacitanceF, Measured voltage` | `Uncertain` | Form of `CapacitorEnergyJ` with uncertainty. |
| `CapacitorFromMark` | `string text` | `double` | picofarad from `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`. |
| `CapacitorsParallel` | `ReadOnlySpan<double> values` | `double` | sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`. |
| `CapacitorsParallelU` | `ReadOnlySpan<Measured> values` | `Uncertain` | Form of `CapacitorsParallel` with uncertainty. |
| `CapacitorsSeries` | `ReadOnlySpan<double> values` | `double` | sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`. |
| `CapacitorsSeriesU` | `ReadOnlySpan<Measured> values` | `Uncertain` | Form of `CapacitorsSeries` with uncertainty. |
| `CurrentDivider` | `double iIn, double rBranch, double rOther` | `double` | the current in `r_branch`: i_in r_other / (r_branch + r_other). |
| `CurrentDividerPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `CurrentDivider` with uncertainty. |
| `CurrentDividerU` | `Measured iIn, Measured rBranch, Measured rOther` | `Uncertain` | Form of `CurrentDivider` with uncertainty. |
| `DbFromAmplitudeRatio` | `double ratio` | `double` | Units: none -> dB. |
| `DbFromAmplitudeRatioPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `DbFromAmplitudeRatio` with uncertainty. |
| `DbFromAmplitudeRatioU` | `Measured ratio` | `Uncertain` | Form of `DbFromAmplitudeRatio` with uncertainty. |
| `DbFromPowerRatio` | `double ratio` | `double` | 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0. |
| `DbFromPowerRatioPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `DbFromPowerRatio` with uncertainty. |
| `DbFromPowerRatioU` | `Measured ratio` | `Uncertain` | Form of `DbFromPowerRatio` with uncertainty. |
| `DbmFromWatt` | `double watt` | `double` | Units: W -> dBm. |
| `DbmFromWattPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `DbmFromWatt` with uncertainty. |
| `DbmFromWattU` | `Measured watt` | `Uncertain` | Form of `DbmFromWatt` with uncertainty. |
| `DeltaToWye` | `double rAb, double rBc, double rCa` | `double[]` | Units: ohm x3 -> ohm x3. |
| `DeltaToWyePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain[] Result, double[] Jacobian)` | Form of `DeltaToWye` with uncertainty. |
| `DeltaToWyeU` | `Measured rAb, Measured rBc, Measured rCa` | `Uncertain[]` | Form of `DeltaToWye` with uncertainty. |
| `DividerBestPair` | `double ratio, ESeries series, double totalMin, double totalMax` | `(double Top, double Bottom)` | `(r_top, r_bottom)` of the series with the smallest relative error of `r_bottom / (r_top + r_bottom)` and a total in range; an equal error takes the smaller total. No `_u` or `_propagate` form (a step function; see `docs/expansion/networks.md`). |
| `DividerFromESeries` | `double vIn, double vOut, ESeries series, double totalMin, double totalMax` | `DividerChoice` | Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source). |
| `ESeriesAbove` | `double value, ESeries series` | `double` | the smallest series value at least `value`. |
| `ESeriesAbovePropagate` | `ESeries series, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `ESeriesAbove` with uncertainty. |
| `ESeriesAboveU` | `Measured value, ESeries series` | `Uncertain` | Form of `ESeriesAbove` with uncertainty. |
| `ESeriesBelow` | `double value, ESeries series` | `double` | the largest series value at most `value`. |
| `ESeriesBelowPropagate` | `ESeries series, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `ESeriesBelow` with uncertainty. |
| `ESeriesBelowU` | `Measured value, ESeries series` | `Uncertain` | Form of `ESeriesBelow` with uncertainty. |
| `ESeriesValues` | `ESeries series` | `ushort[]` | the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192. |
| `Identity` | `double value` | `double` | returns the input unchanged, including signed zero and non-finite values. `identity_u(value)` returns the measured input with the same standard deviation (derivative 1), with no warning or error. Its Rust documentation has a tested example. |
| `ImpedanceRlcParallel` | `double frequencyHz, double r, double inductanceH, double capacitanceF` | `Impedance` | Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). |
| `ImpedanceRlcParallelPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain[] Result, double[] Jacobian)` | Form of `ImpedanceRlcParallel` with uncertainty. |
| `ImpedanceRlcParallelU` | `Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF` | `Uncertain[]` | Form of `ImpedanceRlcParallel` with uncertainty. |
| `ImpedanceRlcSeries` | `double frequencyHz, double r, double inductanceH, double capacitanceF` | `Impedance` | Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). |
| `ImpedanceRlcSeriesPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain[] Result, double[] Jacobian)` | Form of `ImpedanceRlcSeries` with uncertainty. |
| `ImpedanceRlcSeriesU` | `Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF` | `Uncertain[]` | Form of `ImpedanceRlcSeries` with uncertainty. |
| `InductorEnergyJ` | `double inductanceH, double current` | `double` | Units: H, A -> J. |
| `InductorEnergyJPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `InductorEnergyJ` with uncertainty. |
| `InductorEnergyJU` | `Measured inductanceH, Measured current` | `Uncertain` | Form of `InductorEnergyJ` with uncertainty. |
| `IsESeries` | `double value, ESeries series` | `bool` | true when `value` is a series value in some decade. |
| `LcResonanceHz` | `double inductanceH, double capacitanceF` | `double` | 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q. |
| `LcResonanceHzPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `LcResonanceHz` with uncertainty. |
| `LcResonanceHzU` | `Measured inductanceH, Measured capacitanceF` | `Uncertain` | Form of `LcResonanceHz` with uncertainty. |
| `LedResistor` | `double vSupply, double vForward, double currentA` | `double` | (v_supply - v_forward) / current_a, in ohm. Example: `led_resistor(5.0, 2.0, 0.02)` is 150. `led_resistor_power_w(...)`: the heat in the resistor, in watt. Errors: `v_supply` not above `v_forward`, `current_a` not above 0. |
| `LedResistorFromESeries` | `double vSupply, double vForward, double currentA, uint ledsInSeries, ESeries series` | `LedResistorChoice` | Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio. |
| `LedResistorPowerW` | `double vSupply, double vForward, double currentA` | `double` | Units: V, V, A -> W. |
| `LedResistorPowerWPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `LedResistorPowerW` with uncertainty. |
| `LedResistorPowerWU` | `Measured vSupply, Measured vForward, Measured currentA` | `Uncertain` | Form of `LedResistorPowerW` with uncertainty. |
| `LedResistorPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `LedResistor` with uncertainty. |
| `LedResistorU` | `Measured vSupply, Measured vForward, Measured currentA` | `Uncertain` | Form of `LedResistor` with uncertainty. |
| `NearestESeries` | `double value, ESeries series` | `double` | the series value nearest by ratio. |
| `NearestESeriesPropagate` | `ESeries series, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `NearestESeries` with uncertainty. |
| `NearestESeriesU` | `Measured value, ESeries series` | `Uncertain` | Form of `NearestESeries` with uncertainty. |
| `OhmsLawCurrent` | `double voltage, double resistance` | `double` | V / R (A). Errors: `resistance` above 0. |
| `OhmsLawCurrentPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OhmsLawCurrent` with uncertainty. |
| `OhmsLawCurrentU` | `Measured voltage, Measured resistance` | `Uncertain` | Form of `OhmsLawCurrent` with uncertainty. |
| `OhmsLawResistance` | `double voltage, double current` | `double` | V / I (ohm). Errors: `current` above 0. |
| `OhmsLawResistancePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OhmsLawResistance` with uncertainty. |
| `OhmsLawResistanceU` | `Measured voltage, Measured current` | `Uncertain` | Form of `OhmsLawResistance` with uncertainty. |
| `OhmsLawVoltage` | `double current, double resistance` | `double` | I R (V). Errors: `current`, `resistance` (not negative). |
| `OhmsLawVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OhmsLawVoltage` with uncertainty. |
| `OhmsLawVoltageU` | `Measured current, Measured resistance` | `Uncertain` | Form of `OhmsLawVoltage` with uncertainty. |
| `OpampBandwidthHz` | `double gainBandwidthHz, double noiseGain` | `double` | Units: Hz, none -> Hz. |
| `OpampBandwidthHzPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OpampBandwidthHz` with uncertainty. |
| `OpampBandwidthHzU` | `Measured gainBandwidthHz, Measured noiseGain` | `Uncertain` | Form of `OpampBandwidthHz` with uncertainty. |
| `OpampGainInverting` | `double rF, double rIn` | `double` | -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain. |
| `OpampGainInvertingPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OpampGainInverting` with uncertainty. |
| `OpampGainInvertingU` | `Measured rF, Measured rIn` | `Uncertain` | Form of `OpampGainInverting` with uncertainty. |
| `OpampGainNoninverting` | `double rF, double rG` | `double` | Units: ohm, ohm -> none. |
| `OpampGainNoninvertingPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OpampGainNoninverting` with uncertainty. |
| `OpampGainNoninvertingU` | `Measured rF, Measured rG` | `Uncertain` | Form of `OpampGainNoninverting` with uncertainty. |
| `OpampOutputDifference` | `double gain, double vPlus, double vMinus` | `double` | Units: none, V, V -> V. |
| `OpampOutputDifferencePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `OpampOutputDifference` with uncertainty. |
| `OpampOutputDifferenceU` | `Measured gain, Measured vPlus, Measured vMinus` | `Uncertain` | Form of `OpampOutputDifference` with uncertainty. |
| `Parallel` | `ReadOnlySpan<double> values` | `double` | sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`. |
| `ParallelExact` | `ReadOnlySpan<ulong> values` | `(ulong Numerator, ulong Denominator)` | integers in, the exact parallel value as `(numerator, denominator)` in lowest terms; an error on 0, an empty slice or an overflow of `u64`. Example: `[2, 3]` gives `(6, 5)`. |
| `ParallelU` | `ReadOnlySpan<Measured> values` | `Uncertain` | Form of `Parallel` with uncertainty. |
| `PowerFromCurrent` | `double current, double resistance` | `double` | Units: A, ohm -> W. |
| `PowerFromCurrentPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `PowerFromCurrent` with uncertainty. |
| `PowerFromCurrentU` | `Measured current, Measured resistance` | `Uncertain` | Form of `PowerFromCurrent` with uncertainty. |
| `PowerFromVoltage` | `double voltage, double resistance` | `double` | V^2 / R (W). `power_from_current(current, resistance)`: I^2 R (W). |
| `PowerFromVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `PowerFromVoltage` with uncertainty. |
| `PowerFromVoltageU` | `Measured voltage, Measured resistance` | `Uncertain` | Form of `PowerFromVoltage` with uncertainty. |
| `PowerRatioFromDb` | `double db` | `double` | Units: dB -> none. |
| `PowerRatioFromDbPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `PowerRatioFromDb` with uncertainty. |
| `PowerRatioFromDbU` | `Measured db` | `Uncertain` | Form of `PowerRatioFromDb` with uncertainty. |
| `QualityFactorParallel` | `double r, double inductanceH, double capacitanceF` | `double` | Units: ohm, H, F -> number. |
| `QualityFactorParallelPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `QualityFactorParallel` with uncertainty. |
| `QualityFactorParallelU` | `Measured r, Measured inductanceH, Measured capacitanceF` | `Uncertain` | Form of `QualityFactorParallel` with uncertainty. |
| `QualityFactorSeries` | `double r, double inductanceH, double capacitanceF` | `double` | Units: ohm, H, F -> number. |
| `QualityFactorSeriesPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `QualityFactorSeries` with uncertainty. |
| `QualityFactorSeriesU` | `Measured r, Measured inductanceH, Measured capacitanceF` | `Uncertain` | Form of `QualityFactorSeries` with uncertainty. |
| `RcChargeVoltage` | `double vIn, double r, double c, double timeS` | `double` | v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude. |
| `RcChargeVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcChargeVoltage` with uncertainty. |
| `RcChargeVoltageU` | `Measured vIn, Measured r, Measured c, Measured timeS` | `Uncertain` | Form of `RcChargeVoltage` with uncertainty. |
| `RcCutoffHz` | `double r, double c` | `double` | 1 / (2 pi R C). `rl_cutoff_hz(r, inductance_h)`: R / (2 pi L). |
| `RcCutoffHzPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcCutoffHz` with uncertainty. |
| `RcCutoffHzU` | `Measured r, Measured c` | `Uncertain` | Form of `RcCutoffHz` with uncertainty. |
| `RcDischargeVoltage` | `double vStart, double r, double c, double timeS` | `double` | Units: V, ohm, F, s -> V. |
| `RcDischargeVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcDischargeVoltage` with uncertainty. |
| `RcDischargeVoltageU` | `Measured vStart, Measured r, Measured c, Measured timeS` | `Uncertain` | Form of `RcDischargeVoltage` with uncertainty. |
| `RcHighpassGain` | `double frequencyHz, double r, double c` | `double` | Units: Hz, ohm, F -> number. |
| `RcHighpassGainPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcHighpassGain` with uncertainty. |
| `RcHighpassGainU` | `Measured frequencyHz, Measured r, Measured c` | `Uncertain` | Form of `RcHighpassGain` with uncertainty. |
| `RcHighpassPhaseRad` | `double frequencyHz, double r, double c` | `double` | Units: Hz, ohm, F -> rad. |
| `RcHighpassPhaseRadPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcHighpassPhaseRad` with uncertainty. |
| `RcHighpassPhaseRadU` | `Measured frequencyHz, Measured r, Measured c` | `Uncertain` | Form of `RcHighpassPhaseRad` with uncertainty. |
| `RcLowpassGain` | `double frequencyHz, double r, double c` | `double` | Units: Hz, ohm, F -> number. |
| `RcLowpassGainPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcLowpassGain` with uncertainty. |
| `RcLowpassGainU` | `Measured frequencyHz, Measured r, Measured c` | `Uncertain` | Form of `RcLowpassGain` with uncertainty. |
| `RcLowpassPhaseRad` | `double frequencyHz, double r, double c` | `double` | Units: Hz, ohm, F -> rad. |
| `RcLowpassPhaseRadPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcLowpassPhaseRad` with uncertainty. |
| `RcLowpassPhaseRadU` | `Measured frequencyHz, Measured r, Measured c` | `Uncertain` | Form of `RcLowpassPhaseRad` with uncertainty. |
| `RcPairForCutoff` | `double frequencyHz, ESeries series, double cMinF, double cMaxF` | `(double R, double C)` | `(r, c)` of the series with the smallest relative error of the cutoff and `c` in range; an equal error takes the smaller `c`, then the smaller `r`. No `_u` or `_propagate` form (a step function; see `docs/expansion/reactance.md`). |
| `RcTimeConstant` | `double r, double c` | `double` | R C in second. `rl_time_constant(inductance_h, r)`: L / R. |
| `RcTimeConstantPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcTimeConstant` with uncertainty. |
| `RcTimeConstantU` | `Measured r, Measured c` | `Uncertain` | Form of `RcTimeConstant` with uncertainty. |
| `RcTimeToVoltage` | `double vIn, double r, double c, double vTarget` | `double` | Units: V, ohm, F, V -> s. |
| `RcTimeToVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RcTimeToVoltage` with uncertainty. |
| `RcTimeToVoltageU` | `Measured vIn, Measured r, Measured c, Measured vTarget` | `Uncertain` | Form of `RcTimeToVoltage` with uncertainty. |
| `ReactanceCapacitor` | `double frequencyHz, double capacitanceF` | `double` | 1 / (2 pi f C) in ohm. `reactance_inductor(frequency_hz, inductance_h)`: 2 pi f L in ohm. |
| `ReactanceCapacitorPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `ReactanceCapacitor` with uncertainty. |
| `ReactanceCapacitorU` | `Measured frequencyHz, Measured capacitanceF` | `Uncertain` | Form of `ReactanceCapacitor` with uncertainty. |
| `ReactanceInductor` | `double frequencyHz, double inductanceH` | `double` | Units: Hz, H -> ohm. |
| `ReactanceInductorPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `ReactanceInductor` with uncertainty. |
| `ReactanceInductorU` | `Measured frequencyHz, Measured inductanceH` | `Uncertain` | Form of `ReactanceInductor` with uncertainty. |
| `ResistorBestPair` | `double value, ESeries series` | `ResistorPair` | one part, two in series or two in parallel; the result is a `ResistorPair` (`kind`, `first`, `second`, `value`). An equal error takes fewer parts. No `_u` or `_propagate` form. |
| `ResistorColorCode` | `double value, double tolerancePercent, int bands` | `ResistorColor[]` | the bands (3, 4 or 5) of an exact value; reading them gives the value back. |
| `ResistorColorCodePropagate` | `double tolerancePercent, int bands, ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(ResistorColor[] Colors, Uncertain Result, double[] Gradient)` | Form of `ResistorColorCode` with uncertainty. |
| `ResistorColorCodeU` | `Measured value, double tolerancePercent, int bands` | `(ResistorColor[] Colors, Uncertain Result)` | Form of `ResistorColorCode` with uncertainty. |
| `ResistorFromColors` | `ReadOnlySpan<ResistorColor> bands` | `ResistorColors` | value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in `spec/color_codes.tsv`. The sixth band black, green, blue, violet or grey gives an error (no free source gives its value). Errors: `bands`. |
| `ResistorFromMark` | `string text` | `double` | ohm from `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`. |
| `RlCutoffHz` | `double r, double inductanceH` | `double` | Units: ohm, H -> Hz. |
| `RlCutoffHzPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RlCutoffHz` with uncertainty. |
| `RlCutoffHzU` | `Measured r, Measured inductanceH` | `Uncertain` | Form of `RlCutoffHz` with uncertainty. |
| `RlTimeConstant` | `double inductanceH, double r` | `double` | Units: H, ohm -> s. |
| `RlTimeConstantPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `RlTimeConstant` with uncertainty. |
| `RlTimeConstantU` | `Measured inductanceH, Measured r` | `Uncertain` | Form of `RlTimeConstant` with uncertainty. |
| `Series` | `ReadOnlySpan<double> values` | `double` | sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`. |
| `SeriesTolerancePercent` | `ESeries series` | `double` | usual tolerance in percent (E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; E3 gives an error because no free source gives its value; data in `spec/e_series.tsv`). |
| `SeriesU` | `ReadOnlySpan<Measured> values` | `Uncertain` | Form of `Series` with uncertainty. |
| `Timer555Astable` | `double ra, double rb, double c` | `Astable555` | `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function). |
| `Timer555AstablePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain[] Result, double[] Jacobian)` | Form of `Timer555Astable` with uncertainty. |
| `Timer555AstableU` | `Measured ra, Measured rb, Measured c` | `Uncertain[]` | Form of `Timer555Astable` with uncertainty. |
| `Timer555Monostable` | `double r, double c` | `double` | Units: ohm, F -> s. |
| `Timer555MonostablePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `Timer555Monostable` with uncertainty. |
| `Timer555MonostableU` | `Measured r, Measured c` | `Uncertain` | Form of `Timer555Monostable` with uncertainty. |
| `Timer555Parts` | `double frequencyHz, double duty, ESeries series, double c` | `(double Ra, double Rb)` | Units: Hz, none, series, F -> ohm, ohm. |
| `Tolerance` | `double value, double percent` | `Measured` | a part with a tolerance as a `Measured` number. Rule: uniform distribution, standard deviation `percent / 100 * |value| / sqrt(3)`. Errors: `value` or `percent` not finite, `percent` negative. |
| `VoltageDivider` | `double vIn, double rTop, double rBottom` | `double` | v_in r_bottom / (r_top + r_bottom). |
| `VoltageDividerLoaded` | `double vIn, double rTop, double rBottom, double rLoad` | `double` | the divider with a load across `r_bottom`. |
| `VoltageDividerLoadedPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `VoltageDividerLoaded` with uncertainty. |
| `VoltageDividerLoadedU` | `Measured vIn, Measured rTop, Measured rBottom, Measured rLoad` | `Uncertain` | Form of `VoltageDividerLoaded` with uncertainty. |
| `VoltageDividerPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `VoltageDivider` with uncertainty. |
| `VoltageDividerU` | `Measured vIn, Measured rTop, Measured rBottom` | `Uncertain` | Form of `VoltageDivider` with uncertainty. |
| `WattFromDbm` | `double dbm` | `double` | Units: dBm -> W. |
| `WattFromDbmPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `WattFromDbm` with uncertainty. |
| `WattFromDbmU` | `Measured dbm` | `Uncertain` | Form of `WattFromDbm` with uncertainty. |
| `WheatstoneUnknown` | `double r1, double r2, double r3` | `double` | Units: ohm x3 -> ohm. |
| `WheatstoneUnknownPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `WheatstoneUnknown` with uncertainty. |
| `WheatstoneUnknownU` | `Measured r1, Measured r2, Measured r3` | `Uncertain` | Form of `WheatstoneUnknown` with uncertainty. |
| `WheatstoneVoltage` | `double vIn, double r1, double r2, double r3, double r4` | `double` | v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. `wheatstone_unknown(r1, r2, r3)`: r2 r3 / r1. |
| `WheatstoneVoltagePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `WheatstoneVoltage` with uncertainty. |
| `WheatstoneVoltageU` | `Measured vIn, Measured r1, Measured r2, Measured r3, Measured r4` | `Uncertain` | Form of `WheatstoneVoltage` with uncertainty. |
| `WireResistance` | `double lengthM, double areaM2, double resistivityOhmM` | `double` | rho L / A, the resistivity is an argument. |
| `WireResistancePropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain Result, double[] Gradient)` | Form of `WireResistance` with uncertainty. |
| `WireResistanceU` | `Measured lengthM, Measured areaM2, Measured resistivityOhmM` | `Uncertain` | Form of `WireResistance` with uncertainty. |
| `WireVoltageDrop` | `double currentA, double lengthM, double areaMm2, double resistivityOhmM, double vSupply, int circuit` | `WireVoltageDrop` | Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W. |
| `WireVoltageDropU` | `Measured currentA, Measured lengthM, Measured areaMm2, Measured resistivityOhmM, Measured vSupply, int circuit` | `Uncertain` | Form of `WireVoltageDrop` with uncertainty. |
| `WyeToDelta` | `double rA, double rB, double rC` | `double[]` | Units: ohm x3 -> ohm x3. |
| `WyeToDeltaPropagate` | `ReadOnlySpan<double> values, ReadOnlySpan<double> stdDevs, ReadOnlySpan<double> correlation = default` | `(Uncertain[] Result, double[] Jacobian)` | Form of `WyeToDelta` with uncertainty. |
| `WyeToDeltaU` | `Measured rA, Measured rB, Measured rC` | `Uncertain[]` | Form of `WyeToDelta` with uncertainty. |
<!-- functions:end -->

## Release notes

- 0.1.0: first release. All functions of the C library, errors as exceptions, tests with 4 threads.

More: https://github.com/ricemath/ricemath-circuits/tree/main/csharp

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

## Number types

The C names ending in `_f32`, `_ratio` and `_i64` have no wrapper here: the forms of this language come with its own task.
