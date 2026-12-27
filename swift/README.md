# ricemath-circuits for Swift

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Swift: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result. The plain words for each function are on the page [Functions](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/functions.md).

This release is for Swift 6 on Linux. The parts for iPhone and Mac are not in this release. The package has no other package as a dependency.

## Install

The package calls the C library `ricemath_circuits_capi`. Build the library with cargo, then use the folder `swift/` of the repository as a path dependency.

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
```

In the file `Package.swift` of your program:

```swift
dependencies: [
    .package(path: "../ricemath-circuits/swift")
],
targets: [
    .executableTarget(
        name: "MyProgram",
        dependencies: [.product(name: "RiceMathCircuits", package: "swift")])
]
```

Give the linker the folder of the C library, for build and for run:

```sh
swift build -Xlinker -L -Xlinker ../ricemath-circuits/target/release \
    -Xlinker -rpath -Xlinker ../ricemath-circuits/target/release
```

Use the full path of the folder `target/release` for a program that you move to another folder.

## Example

```swift
import RiceMathCircuits

print(try rcCutoffHz(r: 10000.0, c: 1e-8))
let colors = try resistorColorCode(value: 4700.0, tolerancePercent: 5.0, bands: 4)
print(colors.map { "\($0)" }.joined(separator: " "))
let spread = try bandwidthHzUncertain(
    centerHz: Measured(value: 1000.0, stdDev: 10.0), q: Measured(value: 5.0, stdDev: 0.1))
print(spread.value, spread.stdDev, spread.warning)
do {
    _ = try rcCutoffHz(r: -1.0, c: 1e-8)
} catch let error as CircuitsError {
    print(error.kind, error.argument, error.reason)
}
```

Output:

```text
1591.5494309189535
yellow violet red gold
200.0 4.47213595499958 clear
invalid r must be above 0
```

## How to read an error

Every function can throw a `CircuitsError`. It has three fields:

- `kind`: `invalid` (an input is not valid), `length` (a length is wrong), `overflow` (a number does not fit), `null` (a value is missing) or `internal` (the library has a fault);
- `argument`: the name of the argument that was rejected;
- `reason`: the reason, in plain words.

After an error, the program goes on. The library keeps no state between calls. Use `do` and `catch`, or `try?`.

## How to read a result with a standard deviation

A function with the name end `Uncertain` takes `Measured` inputs (`value` and `stdDev`) and gives an `Uncertain` result. It has three fields:

- `value`: the result;
- `stdDev`: the standard deviation of the result;
- `warning`: a note. `clear` means no note. `nearLimit` means that an input is near a limit of the valid range. `outsideCalibration` means that an input is outside the range of the calibration.

A function with the name end `Propagate` takes `values`, `stdDevs` and a `correlation` matrix (a list of rows, or `nil`). It gives a `Propagated` result: the `result` and the `gradient` (the change of the result for each input). A function with several results gives a `PropagatedSet`: the `results` and the `jacobian` (row by row).

## Values

- A number is a `Double`. A function with only numbers as input and one number as result also has a `Float` form. The library works in `Double`; the `Float` form changes the inputs and the result.
- A list of numbers is a `[Double]`. A series is an `ESeries` (`e3` to `e192`). A colour is a `Color`.
- A pair (value, standard deviation) is a `Measured`.
- An impedance is an `Impedance`, a 555 timer result is an `Astable555`, and the best pair of parts is a `ResistorPair` or a `PartPair`.
- `parallelExact` takes a `[UInt64]` and gives a `Fraction`.
- The functions can be called from several threads at the same time. Each call keeps no memory after the call. All result types are `Sendable`.
- The units are in the table. See also the page [Functions](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/functions.md).

## Functions

Each function has the lowerCamelCase name of the C function, and each input has a label (for example `rcCutoffHz(r: 10000.0, c: 1e-8)`). The forms with the name end `Uncertain` take `Measured` inputs. The forms with the name end `Propagate` take `values`, `stdDevs` and `correlation`. Each function throws a `CircuitsError` when the library rejects an input.

<!-- functions:begin (written by tools/gen_swift.py) -->
| Function | Inputs | Units (inputs -> result) | Result |
| --- | --- | --- | --- |
| `adcCode` | `vIn`, `vRef`, `bits` | V, V, none -> code | `UInt32` |
| `adcVoltage` | `code`, `vRef`, `bits` | code, V, none -> V | `Double` (also `Float`) |
| `adcVoltagePropagate` | `code`, `bits`, `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `adcVoltageUncertain` | `code`, `vRef`, `bits` | code, V, none -> V | `Uncertain` |
| `amplitudeRatioFromDb` | `db` | dB -> none | `Double` (also `Float`) |
| `amplitudeRatioFromDbPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `amplitudeRatioFromDbUncertain` | `db` | dB -> none | `Uncertain` |
| `awgAreaMm2` | `gauge` | mm^2 | `Double` |
| `awgDiameterMm` | `gauge` | mm | `Double` |
| `awgFromDiameterMm` | `diameterMm` | mm in, gauge number out | `Double` (also `Float`) |
| `awgFromDiameterMmPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `awgFromDiameterMmUncertain` | `diameterMm` | mm in, gauge number out | `Uncertain` |
| `bandwidthHz` | `centerHz`, `q` | Hz, number -> Hz | `Double` (also `Float`) |
| `bandwidthHzPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `bandwidthHzUncertain` | `centerHz`, `q` | Hz, number -> Hz | `Uncertain` |
| `batteryLifeH` | `capacityAh`, `currentA` | Ah, A -> h | `Double` (also `Float`) |
| `batteryLifeHPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `batteryLifeHUncertain` | `capacityAh`, `currentA` | Ah, A -> h | `Uncertain` |
| `capacitorEnergyJ` | `capacitanceF`, `voltage` | F, V -> J | `Double` (also `Float`) |
| `capacitorEnergyJPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `capacitorEnergyJUncertain` | `capacitanceF`, `voltage` | F, V -> J | `Uncertain` |
| `capacitorFromMark` | `text` | picofarad | `Double` |
| `capacitorsParallel` | `values` | farad | `Double` |
| `capacitorsParallelUncertain` | `values` | farad | `Uncertain` |
| `capacitorsSeries` | `values` | farad | `Double` |
| `capacitorsSeriesUncertain` | `values` | farad | `Uncertain` |
| `currentDivider` | `iIn`, `rBranch`, `rOther` | A, ohm, ohm -> A | `Double` (also `Float`) |
| `currentDividerPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `currentDividerUncertain` | `iIn`, `rBranch`, `rOther` | A, ohm, ohm -> A | `Uncertain` |
| `dbFromAmplitudeRatio` | `ratio` | none -> dB | `Double` (also `Float`) |
| `dbFromAmplitudeRatioPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `dbFromAmplitudeRatioUncertain` | `ratio` | none -> dB | `Uncertain` |
| `dbFromPowerRatio` | `ratio` | none -> dB | `Double` (also `Float`) |
| `dbFromPowerRatioPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `dbFromPowerRatioUncertain` | `ratio` | none -> dB | `Uncertain` |
| `dbmFromWatt` | `watt` | W -> dBm | `Double` (also `Float`) |
| `dbmFromWattPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `dbmFromWattUncertain` | `watt` | W -> dBm | `Uncertain` |
| `deltaToWye` | `rAb`, `rBc`, `rCa` | ohm x3 -> ohm x3 | `[Double]` |
| `deltaToWyePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `PropagatedSet` |
| `deltaToWyeUncertain` | `rAb`, `rBc`, `rCa` | ohm x3 -> ohm x3 | `[Uncertain]` |
| `dividerBestPair` | `ratio`, `series`, `totalMin`, `totalMax` | ohm | `PartPair` |
| `dividerFromESeries` | `vIn`, `vOut`, `series`, `totalMin`, `totalMax` | V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source) | `DividerChoice` |
| `eSeriesAbove` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Double` (also `Float`) |
| `eSeriesAbovePropagate` | `values`, `stdDevs`, `correlation`, `series` | SI units or none | `Propagated` |
| `eSeriesAboveUncertain` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Uncertain` |
| `eSeriesBelow` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Double` (also `Float`) |
| `eSeriesBelowPropagate` | `values`, `stdDevs`, `correlation`, `series` | SI units or none | `Propagated` |
| `eSeriesBelowUncertain` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Uncertain` |
| `eSeriesValues` | `series` | mantissa times 100 (no unit) | `[UInt16]` |
| `identity` | `value` | SI units or none | `Double` (also `Float`) |
| `impedanceRlcParallel` | `frequencyHz`, `r`, `inductanceH`, `capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | `Impedance` |
| `impedanceRlcParallelPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `PropagatedSet` |
| `impedanceRlcParallelUncertain` | `frequencyHz`, `r`, `inductanceH`, `capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | `[Uncertain]` |
| `impedanceRlcSeries` | `frequencyHz`, `r`, `inductanceH`, `capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | `Impedance` |
| `impedanceRlcSeriesPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `PropagatedSet` |
| `impedanceRlcSeriesUncertain` | `frequencyHz`, `r`, `inductanceH`, `capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | `[Uncertain]` |
| `inductorEnergyJ` | `inductanceH`, `current` | H, A -> J | `Double` (also `Float`) |
| `inductorEnergyJPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `inductorEnergyJUncertain` | `inductanceH`, `current` | H, A -> J | `Uncertain` |
| `isESeries` | `value`, `series` | any unit | `Bool` |
| `lcResonanceHz` | `inductanceH`, `capacitanceF` | H, F -> Hz | `Double` (also `Float`) |
| `lcResonanceHzPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `lcResonanceHzUncertain` | `inductanceH`, `capacitanceF` | H, F -> Hz | `Uncertain` |
| `ledResistor` | `vSupply`, `vForward`, `currentA` | V, V, A -> ohm | `Double` (also `Float`) |
| `ledResistorFromESeries` | `vSupply`, `vForward`, `currentA`, `ledsInSeries`, `series` | V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio | `LedResistorChoice` |
| `ledResistorPowerW` | `vSupply`, `vForward`, `currentA` | V, V, A -> W | `Double` (also `Float`) |
| `ledResistorPowerWPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `ledResistorPowerWUncertain` | `vSupply`, `vForward`, `currentA` | V, V, A -> W | `Uncertain` |
| `ledResistorPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `ledResistorUncertain` | `vSupply`, `vForward`, `currentA` | V, V, A -> ohm | `Uncertain` |
| `nearestESeries` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Double` (also `Float`) |
| `nearestESeriesPropagate` | `values`, `stdDevs`, `correlation`, `series` | SI units or none | `Propagated` |
| `nearestESeriesUncertain` | `value`, `series` | any unit of the part (ohm, farad, ...) | `Uncertain` |
| `ohmsLawCurrent` | `voltage`, `resistance` | V, ohm -> A | `Double` (also `Float`) |
| `ohmsLawCurrentPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `ohmsLawCurrentUncertain` | `voltage`, `resistance` | V, ohm -> A | `Uncertain` |
| `ohmsLawResistance` | `voltage`, `current` | V, A -> ohm | `Double` (also `Float`) |
| `ohmsLawResistancePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `ohmsLawResistanceUncertain` | `voltage`, `current` | V, A -> ohm | `Uncertain` |
| `ohmsLawVoltage` | `current`, `resistance` | A, ohm -> V | `Double` (also `Float`) |
| `ohmsLawVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `ohmsLawVoltageUncertain` | `current`, `resistance` | A, ohm -> V | `Uncertain` |
| `opampBandwidthHz` | `gainBandwidthHz`, `noiseGain` | Hz, none -> Hz | `Double` (also `Float`) |
| `opampBandwidthHzPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `opampBandwidthHzUncertain` | `gainBandwidthHz`, `noiseGain` | Hz, none -> Hz | `Uncertain` |
| `opampGainInverting` | `rF`, `rIn` | ohm, ohm -> none | `Double` (also `Float`) |
| `opampGainInvertingPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `opampGainInvertingUncertain` | `rF`, `rIn` | ohm, ohm -> none | `Uncertain` |
| `opampGainNoninverting` | `rF`, `rG` | ohm, ohm -> none | `Double` (also `Float`) |
| `opampGainNoninvertingPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `opampGainNoninvertingUncertain` | `rF`, `rG` | ohm, ohm -> none | `Uncertain` |
| `opampOutputDifference` | `gain`, `vPlus`, `vMinus` | none, V, V -> V | `Double` (also `Float`) |
| `opampOutputDifferencePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `opampOutputDifferenceUncertain` | `gain`, `vPlus`, `vMinus` | none, V, V -> V | `Uncertain` |
| `parallel` | `values` | ohm | `Double` |
| `parallelExact` | `values` | any unit of the integers -> (numerator, denominator) | `Fraction` |
| `parallelUncertain` | `values` | ohm | `Uncertain` |
| `powerFromCurrent` | `current`, `resistance` | A, ohm -> W | `Double` (also `Float`) |
| `powerFromCurrentPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `powerFromCurrentUncertain` | `current`, `resistance` | A, ohm -> W | `Uncertain` |
| `powerFromVoltage` | `voltage`, `resistance` | V, ohm -> W | `Double` (also `Float`) |
| `powerFromVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `powerFromVoltageUncertain` | `voltage`, `resistance` | V, ohm -> W | `Uncertain` |
| `powerRatioFromDb` | `db` | dB -> none | `Double` (also `Float`) |
| `powerRatioFromDbPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `powerRatioFromDbUncertain` | `db` | dB -> none | `Uncertain` |
| `qualityFactorParallel` | `r`, `inductanceH`, `capacitanceF` | ohm, H, F -> number | `Double` (also `Float`) |
| `qualityFactorParallelPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `qualityFactorParallelUncertain` | `r`, `inductanceH`, `capacitanceF` | ohm, H, F -> number | `Uncertain` |
| `qualityFactorSeries` | `r`, `inductanceH`, `capacitanceF` | ohm, H, F -> number | `Double` (also `Float`) |
| `qualityFactorSeriesPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `qualityFactorSeriesUncertain` | `r`, `inductanceH`, `capacitanceF` | ohm, H, F -> number | `Uncertain` |
| `rcChargeVoltage` | `vIn`, `r`, `c`, `timeS` | V, ohm, F, s -> V | `Double` (also `Float`) |
| `rcChargeVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcChargeVoltageUncertain` | `vIn`, `r`, `c`, `timeS` | V, ohm, F, s -> V | `Uncertain` |
| `rcCutoffHz` | `r`, `c` | ohm, F -> Hz | `Double` (also `Float`) |
| `rcCutoffHzPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcCutoffHzUncertain` | `r`, `c` | ohm, F -> Hz | `Uncertain` |
| `rcDischargeVoltage` | `vStart`, `r`, `c`, `timeS` | V, ohm, F, s -> V | `Double` (also `Float`) |
| `rcDischargeVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcDischargeVoltageUncertain` | `vStart`, `r`, `c`, `timeS` | V, ohm, F, s -> V | `Uncertain` |
| `rcHighpassGain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> number | `Double` (also `Float`) |
| `rcHighpassGainPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcHighpassGainUncertain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> number | `Uncertain` |
| `rcHighpassPhaseRad` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> rad | `Double` (also `Float`) |
| `rcHighpassPhaseRadPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcHighpassPhaseRadUncertain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> rad | `Uncertain` |
| `rcLowpassGain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> number | `Double` (also `Float`) |
| `rcLowpassGainPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcLowpassGainUncertain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> number | `Uncertain` |
| `rcLowpassPhaseRad` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> rad | `Double` (also `Float`) |
| `rcLowpassPhaseRadPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcLowpassPhaseRadUncertain` | `frequencyHz`, `r`, `c` | Hz, ohm, F -> rad | `Uncertain` |
| `rcPairForCutoff` | `frequencyHz`, `series`, `cMinF`, `cMaxF` | Hz, series, F, F -> (ohm, F) | `PartPair` |
| `rcTimeConstant` | `r`, `c` | ohm, F -> s | `Double` (also `Float`) |
| `rcTimeConstantPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcTimeConstantUncertain` | `r`, `c` | ohm, F -> s | `Uncertain` |
| `rcTimeToVoltage` | `vIn`, `r`, `c`, `vTarget` | V, ohm, F, V -> s | `Double` (also `Float`) |
| `rcTimeToVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rcTimeToVoltageUncertain` | `vIn`, `r`, `c`, `vTarget` | V, ohm, F, V -> s | `Uncertain` |
| `reactanceCapacitor` | `frequencyHz`, `capacitanceF` | Hz, F -> ohm | `Double` (also `Float`) |
| `reactanceCapacitorPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `reactanceCapacitorUncertain` | `frequencyHz`, `capacitanceF` | Hz, F -> ohm | `Uncertain` |
| `reactanceInductor` | `frequencyHz`, `inductanceH` | Hz, H -> ohm | `Double` (also `Float`) |
| `reactanceInductorPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `reactanceInductorUncertain` | `frequencyHz`, `inductanceH` | Hz, H -> ohm | `Uncertain` |
| `resistorBestPair` | `value`, `series` | ohm | `ResistorPair` |
| `resistorColorCode` | `value`, `tolerancePercent`, `bands` | ohm, percent | `[Color]` |
| `resistorColorCodePropagate` | `values`, `stdDevs`, `correlation`, `tolerancePercent`, `bands` | SI units or none | `ColorCodePropagated` |
| `resistorColorCodeUncertain` | `value`, `tolerancePercent`, `bands` | ohm, percent | `ColorCodeUncertain` |
| `resistorFromColors` | `bands` | ohm, percent, ppm per kelvin | `ResistorColors` |
| `resistorFromMark` | `text` | ohm | `Double` |
| `rlCutoffHz` | `r`, `inductanceH` | ohm, H -> Hz | `Double` (also `Float`) |
| `rlCutoffHzPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rlCutoffHzUncertain` | `r`, `inductanceH` | ohm, H -> Hz | `Uncertain` |
| `rlTimeConstant` | `inductanceH`, `r` | H, ohm -> s | `Double` (also `Float`) |
| `rlTimeConstantPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `rlTimeConstantUncertain` | `inductanceH`, `r` | H, ohm -> s | `Uncertain` |
| `series` | `values` | ohm | `Double` |
| `seriesTolerancePercent` | `series` | percent | `Double` |
| `seriesUncertain` | `values` | ohm | `Uncertain` |
| `timer555Astable` | `ra`, `rb`, `c` | ohm, ohm, F -> s (high, low, period), Hz, duty | `Astable555` |
| `timer555AstablePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `PropagatedSet` |
| `timer555AstableUncertain` | `ra`, `rb`, `c` | ohm, ohm, F -> s (high, low, period), Hz, duty | `[Uncertain]` |
| `timer555Monostable` | `r`, `c` | ohm, F -> s | `Double` (also `Float`) |
| `timer555MonostablePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `timer555MonostableUncertain` | `r`, `c` | ohm, F -> s | `Uncertain` |
| `timer555Parts` | `frequencyHz`, `duty`, `series`, `c` | Hz, none, series, F -> ohm, ohm | `PartPair` |
| `tolerance` | `value`, `percent` | value in any unit; percent in percent | `Measured` |
| `voltageDivider` | `vIn`, `rTop`, `rBottom` | V, ohm, ohm -> V | `Double` (also `Float`) |
| `voltageDividerLoaded` | `vIn`, `rTop`, `rBottom`, `rLoad` | V, ohm, ohm, ohm -> V | `Double` (also `Float`) |
| `voltageDividerLoadedPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `voltageDividerLoadedUncertain` | `vIn`, `rTop`, `rBottom`, `rLoad` | V, ohm, ohm, ohm -> V | `Uncertain` |
| `voltageDividerPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `voltageDividerUncertain` | `vIn`, `rTop`, `rBottom` | V, ohm, ohm -> V | `Uncertain` |
| `wattFromDbm` | `dbm` | dBm -> W | `Double` (also `Float`) |
| `wattFromDbmPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `wattFromDbmUncertain` | `dbm` | dBm -> W | `Uncertain` |
| `wheatstoneUnknown` | `r1`, `r2`, `r3` | ohm x3 -> ohm | `Double` (also `Float`) |
| `wheatstoneUnknownPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `wheatstoneUnknownUncertain` | `r1`, `r2`, `r3` | ohm x3 -> ohm | `Uncertain` |
| `wheatstoneVoltage` | `vIn`, `r1`, `r2`, `r3`, `r4` | V, ohm x4 -> V | `Double` (also `Float`) |
| `wheatstoneVoltagePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `wheatstoneVoltageUncertain` | `vIn`, `r1`, `r2`, `r3`, `r4` | V, ohm x4 -> V | `Uncertain` |
| `wireResistance` | `lengthM`, `areaM2`, `resistivityOhmM` | m, m^2, ohm m -> ohm | `Double` (also `Float`) |
| `wireResistancePropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `Propagated` |
| `wireResistanceUncertain` | `lengthM`, `areaM2`, `resistivityOhmM` | m, m^2, ohm m -> ohm | `Uncertain` |
| `wireVoltageDrop` | `currentA`, `lengthM`, `areaMm2`, `resistivityOhmM`, `vSupply`, `circuit` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W | `WireVoltageDrop` |
| `wireVoltageDropUncertain` | `currentA`, `lengthM`, `areaMm2`, `resistivityOhmM`, `vSupply`, `circuit` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W | `Uncertain` |
| `wyeToDelta` | `rA`, `rB`, `rC` | ohm x3 -> ohm x3 | `[Double]` |
| `wyeToDeltaPropagate` | `values`, `stdDevs`, `correlation` | SI units or none | `PropagatedSet` |
| `wyeToDeltaUncertain` | `rA`, `rB`, `rC` | ohm x3 -> ohm x3 | `[Uncertain]` |
<!-- functions:end -->

## Release notes

Version 0.1.0: the first Swift package, for Swift 6 on Linux. It is not on a package index: build it from a copy of the repository. The parts for iPhone and Mac are not in this release.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
