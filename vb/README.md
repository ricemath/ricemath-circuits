# ricemath-circuits for Visual Basic

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Visual Basic (VB.NET): standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a value with its standard deviation (`...U`) and a form that spreads the errors of many inputs (`...Propagate`).

Visual Basic calls the assembly `RiceMath.Circuits` of the C# package. There is no second wrapper. The assembly calls the C library `ricemath_circuits_capi`. This page is for VB.NET on .NET 10 or newer. VBA in Office is not covered: use the page [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md).

## Install

Build the C library with cargo:

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
```

Add a project reference to `csharp/src/RiceMath.Circuits.csproj` in your `.vbproj` file:

```xml
<ItemGroup>
  <ProjectReference Include="csharp/src/RiceMath.Circuits.csproj" />
</ItemGroup>
```

Set the environment variable `RICEMATH_CIRCUITS_LIB` to the built library, for example `target/release/libricemath_circuits_capi.so`. The library is not on a package index, so there is no package command.

## Example

```vb
Imports RiceMath.Circuits

Module Program
    Sub Main()
        Console.WriteLine(Circuits.RcCutoffHz(10000.0, 0.00000001))
        Console.WriteLine(String.Join(", ", Circuits.ResistorColorCode(4700.0, 5.0, 4)))
        Console.WriteLine(Circuits.BandwidthHzU(New Measured(1000.0, 10.0), New Measured(5.0, 0.1)))
        Console.WriteLine(Circuits.NearestESeries(4800.0, ESeries.E12))
        Try
            Circuits.RcCutoffHz(-1.0, 0.00000001)
        Catch ex As CircuitsException
            Console.WriteLine($"{ex.Kind} {ex.Argument} {ex.Reason}")
        End Try
    End Sub
End Module
```

Output:

```text
1591.5494309189535
Yellow, Violet, Red, Gold
Uncertain { Value = 200, StdDev = 4.47213595499958, Warning = None }
4700
Invalid r must be above 0
```

## Errors

A rejected input throws a `CircuitsException`. It has:

- `Kind`: a `CircuitsErrorKind`: `Invalid` (a value outside its range, or an unknown name), `Length` (a list of the wrong size), `Overflow`, `Null` or `Internal` (a fault of the library).
- `Argument`: the name of the argument.
- `Reason`: the rule, in plain words.

Catch it with `Try ... Catch ex As CircuitsException`. The program goes on after the exception.

## Values with a standard deviation

A method that ends in `U` takes `Measured(value, stdDev)` values and gives an `Uncertain` with three items:

- `Value`: the result.
- `StdDev`: the standard deviation of the result.
- `Warning`: a note. It is `None`, `NearLimit` (an input is near the limit of its range) or `OutsideCalibration` (an input is outside the range that the formula was checked for).

A method that ends in `Propagate` takes `values`, `stdDevs` and an optional `correlation`, and gives the result and its gradient.

## Functions

Each line is one method of the class `Circuits`. The inputs, results and units of each method are in the table of the page [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md); the names are the same in Visual Basic.

| Method | Form |
| --- | --- |
| `AdcCode` | Plain numbers |
| `AdcVoltage` | Plain numbers |
| `AdcVoltagePropagate` | Propagate: result and gradient, many inputs |
| `AdcVoltageU` | U: values with a standard deviation |
| `AmplitudeRatioFromDb` | Plain numbers |
| `AmplitudeRatioFromDbPropagate` | Propagate: result and gradient, many inputs |
| `AmplitudeRatioFromDbU` | U: values with a standard deviation |
| `AwgAreaMm2` | Plain numbers |
| `AwgDiameterMm` | Plain numbers |
| `AwgFromDiameterMm` | Plain numbers |
| `AwgFromDiameterMmPropagate` | Propagate: result and gradient, many inputs |
| `AwgFromDiameterMmU` | U: values with a standard deviation |
| `BandwidthHz` | Plain numbers |
| `BandwidthHzPropagate` | Propagate: result and gradient, many inputs |
| `BandwidthHzU` | U: values with a standard deviation |
| `BatteryLifeH` | Plain numbers |
| `BatteryLifeHPropagate` | Propagate: result and gradient, many inputs |
| `BatteryLifeHU` | U: values with a standard deviation |
| `CapacitorEnergyJ` | Plain numbers |
| `CapacitorEnergyJPropagate` | Propagate: result and gradient, many inputs |
| `CapacitorEnergyJU` | U: values with a standard deviation |
| `CapacitorFromMark` | Plain numbers |
| `CapacitorsParallel` | Plain numbers |
| `CapacitorsParallelU` | U: values with a standard deviation |
| `CapacitorsSeries` | Plain numbers |
| `CapacitorsSeriesU` | U: values with a standard deviation |
| `CurrentDivider` | Plain numbers |
| `CurrentDividerPropagate` | Propagate: result and gradient, many inputs |
| `CurrentDividerU` | U: values with a standard deviation |
| `DbFromAmplitudeRatio` | Plain numbers |
| `DbFromAmplitudeRatioPropagate` | Propagate: result and gradient, many inputs |
| `DbFromAmplitudeRatioU` | U: values with a standard deviation |
| `DbFromPowerRatio` | Plain numbers |
| `DbFromPowerRatioPropagate` | Propagate: result and gradient, many inputs |
| `DbFromPowerRatioU` | U: values with a standard deviation |
| `DbmFromWatt` | Plain numbers |
| `DbmFromWattPropagate` | Propagate: result and gradient, many inputs |
| `DbmFromWattU` | U: values with a standard deviation |
| `DeltaToWye` | Plain numbers |
| `DeltaToWyePropagate` | Propagate: result and gradient, many inputs |
| `DeltaToWyeU` | U: values with a standard deviation |
| `DividerBestPair` | Plain numbers |
| `DividerFromESeries` | Plain numbers |
| `ESeriesAbove` | Plain numbers |
| `ESeriesAbovePropagate` | Propagate: result and gradient, many inputs |
| `ESeriesAboveU` | U: values with a standard deviation |
| `ESeriesBelow` | Plain numbers |
| `ESeriesBelowPropagate` | Propagate: result and gradient, many inputs |
| `ESeriesBelowU` | U: values with a standard deviation |
| `ESeriesValues` | Plain numbers |
| `Identity` | Plain numbers |
| `ImpedanceRlcParallel` | Plain numbers |
| `ImpedanceRlcParallelPropagate` | Propagate: result and gradient, many inputs |
| `ImpedanceRlcParallelU` | U: values with a standard deviation |
| `ImpedanceRlcSeries` | Plain numbers |
| `ImpedanceRlcSeriesPropagate` | Propagate: result and gradient, many inputs |
| `ImpedanceRlcSeriesU` | U: values with a standard deviation |
| `InductorEnergyJ` | Plain numbers |
| `InductorEnergyJPropagate` | Propagate: result and gradient, many inputs |
| `InductorEnergyJU` | U: values with a standard deviation |
| `IsESeries` | Plain numbers |
| `LcResonanceHz` | Plain numbers |
| `LcResonanceHzPropagate` | Propagate: result and gradient, many inputs |
| `LcResonanceHzU` | U: values with a standard deviation |
| `LedResistor` | Plain numbers |
| `LedResistorFromESeries` | Plain numbers |
| `LedResistorPowerW` | Plain numbers |
| `LedResistorPowerWPropagate` | Propagate: result and gradient, many inputs |
| `LedResistorPowerWU` | U: values with a standard deviation |
| `LedResistorPropagate` | Propagate: result and gradient, many inputs |
| `LedResistorU` | U: values with a standard deviation |
| `NearestESeries` | Plain numbers |
| `NearestESeriesPropagate` | Propagate: result and gradient, many inputs |
| `NearestESeriesU` | U: values with a standard deviation |
| `OhmsLawCurrent` | Plain numbers |
| `OhmsLawCurrentPropagate` | Propagate: result and gradient, many inputs |
| `OhmsLawCurrentU` | U: values with a standard deviation |
| `OhmsLawResistance` | Plain numbers |
| `OhmsLawResistancePropagate` | Propagate: result and gradient, many inputs |
| `OhmsLawResistanceU` | U: values with a standard deviation |
| `OhmsLawVoltage` | Plain numbers |
| `OhmsLawVoltagePropagate` | Propagate: result and gradient, many inputs |
| `OhmsLawVoltageU` | U: values with a standard deviation |
| `OpampBandwidthHz` | Plain numbers |
| `OpampBandwidthHzPropagate` | Propagate: result and gradient, many inputs |
| `OpampBandwidthHzU` | U: values with a standard deviation |
| `OpampGainInverting` | Plain numbers |
| `OpampGainInvertingPropagate` | Propagate: result and gradient, many inputs |
| `OpampGainInvertingU` | U: values with a standard deviation |
| `OpampGainNoninverting` | Plain numbers |
| `OpampGainNoninvertingPropagate` | Propagate: result and gradient, many inputs |
| `OpampGainNoninvertingU` | U: values with a standard deviation |
| `OpampOutputDifference` | Plain numbers |
| `OpampOutputDifferencePropagate` | Propagate: result and gradient, many inputs |
| `OpampOutputDifferenceU` | U: values with a standard deviation |
| `Parallel` | Plain numbers |
| `ParallelExact` | Plain numbers |
| `ParallelU` | U: values with a standard deviation |
| `PowerFromCurrent` | Plain numbers |
| `PowerFromCurrentPropagate` | Propagate: result and gradient, many inputs |
| `PowerFromCurrentU` | U: values with a standard deviation |
| `PowerFromVoltage` | Plain numbers |
| `PowerFromVoltagePropagate` | Propagate: result and gradient, many inputs |
| `PowerFromVoltageU` | U: values with a standard deviation |
| `PowerRatioFromDb` | Plain numbers |
| `PowerRatioFromDbPropagate` | Propagate: result and gradient, many inputs |
| `PowerRatioFromDbU` | U: values with a standard deviation |
| `QualityFactorParallel` | Plain numbers |
| `QualityFactorParallelPropagate` | Propagate: result and gradient, many inputs |
| `QualityFactorParallelU` | U: values with a standard deviation |
| `QualityFactorSeries` | Plain numbers |
| `QualityFactorSeriesPropagate` | Propagate: result and gradient, many inputs |
| `QualityFactorSeriesU` | U: values with a standard deviation |
| `RcChargeVoltage` | Plain numbers |
| `RcChargeVoltagePropagate` | Propagate: result and gradient, many inputs |
| `RcChargeVoltageU` | U: values with a standard deviation |
| `RcCutoffHz` | Plain numbers |
| `RcCutoffHzPropagate` | Propagate: result and gradient, many inputs |
| `RcCutoffHzU` | U: values with a standard deviation |
| `RcDischargeVoltage` | Plain numbers |
| `RcDischargeVoltagePropagate` | Propagate: result and gradient, many inputs |
| `RcDischargeVoltageU` | U: values with a standard deviation |
| `RcHighpassGain` | Plain numbers |
| `RcHighpassGainPropagate` | Propagate: result and gradient, many inputs |
| `RcHighpassGainU` | U: values with a standard deviation |
| `RcHighpassPhaseRad` | Plain numbers |
| `RcHighpassPhaseRadPropagate` | Propagate: result and gradient, many inputs |
| `RcHighpassPhaseRadU` | U: values with a standard deviation |
| `RcLowpassGain` | Plain numbers |
| `RcLowpassGainPropagate` | Propagate: result and gradient, many inputs |
| `RcLowpassGainU` | U: values with a standard deviation |
| `RcLowpassPhaseRad` | Plain numbers |
| `RcLowpassPhaseRadPropagate` | Propagate: result and gradient, many inputs |
| `RcLowpassPhaseRadU` | U: values with a standard deviation |
| `RcPairForCutoff` | Plain numbers |
| `RcTimeConstant` | Plain numbers |
| `RcTimeConstantPropagate` | Propagate: result and gradient, many inputs |
| `RcTimeConstantU` | U: values with a standard deviation |
| `RcTimeToVoltage` | Plain numbers |
| `RcTimeToVoltagePropagate` | Propagate: result and gradient, many inputs |
| `RcTimeToVoltageU` | U: values with a standard deviation |
| `ReactanceCapacitor` | Plain numbers |
| `ReactanceCapacitorPropagate` | Propagate: result and gradient, many inputs |
| `ReactanceCapacitorU` | U: values with a standard deviation |
| `ReactanceInductor` | Plain numbers |
| `ReactanceInductorPropagate` | Propagate: result and gradient, many inputs |
| `ReactanceInductorU` | U: values with a standard deviation |
| `ResistorBestPair` | Plain numbers |
| `ResistorColorCode` | Plain numbers |
| `ResistorColorCodePropagate` | Propagate: result and gradient, many inputs |
| `ResistorColorCodeU` | U: values with a standard deviation |
| `ResistorFromColors` | Plain numbers |
| `ResistorFromMark` | Plain numbers |
| `RlCutoffHz` | Plain numbers |
| `RlCutoffHzPropagate` | Propagate: result and gradient, many inputs |
| `RlCutoffHzU` | U: values with a standard deviation |
| `RlTimeConstant` | Plain numbers |
| `RlTimeConstantPropagate` | Propagate: result and gradient, many inputs |
| `RlTimeConstantU` | U: values with a standard deviation |
| `Series` | Plain numbers |
| `SeriesTolerancePercent` | Plain numbers |
| `SeriesU` | U: values with a standard deviation |
| `Timer555Astable` | Plain numbers |
| `Timer555AstablePropagate` | Propagate: result and gradient, many inputs |
| `Timer555AstableU` | U: values with a standard deviation |
| `Timer555Monostable` | Plain numbers |
| `Timer555MonostablePropagate` | Propagate: result and gradient, many inputs |
| `Timer555MonostableU` | U: values with a standard deviation |
| `Timer555Parts` | Plain numbers |
| `Tolerance` | Plain numbers |
| `VoltageDivider` | Plain numbers |
| `VoltageDividerLoaded` | Plain numbers |
| `VoltageDividerLoadedPropagate` | Propagate: result and gradient, many inputs |
| `VoltageDividerLoadedU` | U: values with a standard deviation |
| `VoltageDividerPropagate` | Propagate: result and gradient, many inputs |
| `VoltageDividerU` | U: values with a standard deviation |
| `WattFromDbm` | Plain numbers |
| `WattFromDbmPropagate` | Propagate: result and gradient, many inputs |
| `WattFromDbmU` | U: values with a standard deviation |
| `WheatstoneUnknown` | Plain numbers |
| `WheatstoneUnknownPropagate` | Propagate: result and gradient, many inputs |
| `WheatstoneUnknownU` | U: values with a standard deviation |
| `WheatstoneVoltage` | Plain numbers |
| `WheatstoneVoltagePropagate` | Propagate: result and gradient, many inputs |
| `WheatstoneVoltageU` | U: values with a standard deviation |
| `WireResistance` | Plain numbers |
| `WireResistancePropagate` | Propagate: result and gradient, many inputs |
| `WireResistanceU` | U: values with a standard deviation |
| `WireVoltageDrop` | Plain numbers |
| `WireVoltageDropU` | U: values with a standard deviation |
| `WyeToDelta` | Plain numbers |
| `WyeToDeltaPropagate` | Propagate: result and gradient, many inputs |
| `WyeToDeltaU` | U: values with a standard deviation |

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
