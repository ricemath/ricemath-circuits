# @ricemath/circuits

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for web pages and Node: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result. The code is the Rust library `ricemath-circuits`, built to WebAssembly. It has no dependency.

## Install

After the first release, install the package from npm:

```sh
npm install @ricemath/circuits
```

The package includes WebAssembly and types (`index.d.ts`); no build step is needed. Node 22 or newer and current browsers can run it.

## Example

```js
import { load, rcCutoffHz, resistorColorCode, resistorBestPair, bandwidthHzU, CircuitsError } from "@ricemath/circuits";

await load(); // loads the adjacent ricemath_circuits.wasm; load(bytes) also works

console.log(rcCutoffHz(10000, 1e-8));
console.log(resistorColorCode(4700, 5, 4));
console.log(resistorBestPair(1234, "E12"));
console.log(bandwidthHzU({ value: 1000, stdDev: 10 }, { value: 5, stdDev: 0.1 }));
try {
  rcCutoffHz(-1, 1e-8);
} catch (error) {
  if (error instanceof CircuitsError) console.log(error.kind, error.argument, error.reason);
}
```

Output:

```text
1591.5494309189535
[ 'yellow', 'violet', 'red', 'gold' ]
{ kind: 'series', first: 33, second: 1200, value: 1233 }
{ value: 200, stdDev: 4.47213595499958, warning: 'none' }
invalid r must be above 0
```

## Values

- A number is a JavaScript `number`. A list is an array or a typed array (`Float64Array`).
- An integer that can be above 2^53 (`parallelExact`) is a `bigint`.
- Text (`resistorFromMark`, `capacitorFromMark`) is a `string`. A series is `"E3"`, `"E6"`, `"E12"`, `"E24"`, `"E48"`, `"E96"` or `"E192"`. A colour is a name such as `"red"`, or `"none"`.
- A value with a tolerance is `{ value, stdDev }`. A function that ends in `U` takes such values and gives `{ value, stdDev, warning }`.
- A function that ends in `Propagate` takes one object `{ values, stdDevs, correlation }` as its last argument (`correlation` is optional: a flat list of n by n numbers, row by row). It gives `{ result, gradient }`, or `{ result, jacobian }` when the function has several results.
- A function with one result returns it. A function with several results returns an object with a name for each.
- The functions use no global state. Work memory is given back after each call, also after an error (`liveBytes()` is 0 between calls).

## Number types

The plain functions take JavaScript numbers. Add `F32` to round each real input
with `Math.fround` and round each real result to single precision. A finite value
outside that range throws `CircuitsError`. Lists and result fields follow the
same rule; counts, series names and colour names keep their types.

Add `Ratio` to pass integers as `bigint`, or fractions as `{ num, den }` with
`bigint` parts. You can mix them in one call. Add `I64` for bigint inputs only.
Each integer part must fit a signed 64-bit integer. A zero denominator is an
error. Exact arithmetic returns `{ num, den }` in lowest terms. Other calls
return the same number, list or record as the plain function. A rounded call
refuses an integer that cannot be converted to a number without losing precision,
including `2n ** 53n + 1n`.

```js
console.log(identity(2));                    // 2
console.log(identityF32(2));                 // 2
console.log(identityI64(2n));                // { num: 2n, den: 1n }
console.log(identityRatio({ num: 2n, den: 1n })); // { num: 2n, den: 1n }
```

`resistorFromColors`, `parallelExact` and `eSeriesValues` have none of these
suffixes: they have no real number input or result in the number-form list.
`isESeries` has no `F32` form because its boolean result has no single-precision
form in that list. `wireVoltageDrop` has no suffix forms because the list has
none for its circuit type input. `resistorFromMark`, `capacitorFromMark`,
`seriesTolerancePercent`, `awgDiameterMm` and `awgAreaMm2` have only `F32`:
their inputs are text, a series name or an integer count, rather than real numbers.
All listed forms for arrays and records use the binding's existing caller work
memory; the core library does not allocate it.

## Errors

A rejected input throws a `CircuitsError`. It has `kind`, `argument` and `reason` (and `message` with all three):

- `kind`: `"invalid"` (a value outside its range, or a name that is not known), `"length"` (a list of the wrong size), `"overflow"` (a result that does not fit), `"null"` or `"internal"` (a fault of the package).
- `argument`: the name of the argument, in the form of the JavaScript function.
- `reason`: the rule, in plain words.

## Functions

Every function is a named export. The list is the same as the functions of the Rust library; `U` and `Propagate` forms are listed too.

<!-- functions:begin (written by tools/gen_wasm.py) -->
| Function | Arguments | Result |
| --- | --- | --- |
| `adcCode` | `vIn, vRef, bits` | `number` |
| `adcVoltage` | `code, vRef, bits` | `number` |
| `adcVoltagePropagate` | `code, bits, input` | `{ result: Uncertain; gradient: number[] }` |
| `adcVoltageU` | `code, vRef, bits` | `Uncertain` |
| `amplitudeRatioFromDb` | `db` | `number` |
| `amplitudeRatioFromDbPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `amplitudeRatioFromDbU` | `db` | `Uncertain` |
| `awgAreaMm2` | `gauge` | `number` |
| `awgDiameterMm` | `gauge` | `number` |
| `awgFromDiameterMm` | `diameterMm` | `number` |
| `awgFromDiameterMmPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `awgFromDiameterMmU` | `diameterMm` | `Uncertain` |
| `bandwidthHz` | `centerHz, q` | `number` |
| `bandwidthHzPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `bandwidthHzU` | `centerHz, q` | `Uncertain` |
| `batteryLifeH` | `capacityAh, currentA` | `number` |
| `batteryLifeHPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `batteryLifeHU` | `capacityAh, currentA` | `Uncertain` |
| `capacitorEnergyJ` | `capacitanceF, voltage` | `number` |
| `capacitorEnergyJPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `capacitorEnergyJU` | `capacitanceF, voltage` | `Uncertain` |
| `capacitorFromMark` | `text` | `number` |
| `capacitorsParallel` | `values` | `number` |
| `capacitorsParallelU` | `values` | `Uncertain` |
| `capacitorsSeries` | `values` | `number` |
| `capacitorsSeriesU` | `values` | `Uncertain` |
| `currentDivider` | `iIn, rBranch, rOther` | `number` |
| `currentDividerPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `currentDividerU` | `iIn, rBranch, rOther` | `Uncertain` |
| `dbFromAmplitudeRatio` | `ratio` | `number` |
| `dbFromAmplitudeRatioPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `dbFromAmplitudeRatioU` | `ratio` | `Uncertain` |
| `dbFromPowerRatio` | `ratio` | `number` |
| `dbFromPowerRatioBatch` | `ratio, out` | `void` |
| `dbFromPowerRatioPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `dbFromPowerRatioU` | `ratio` | `Uncertain` |
| `dbmFromWatt` | `watt` | `number` |
| `dbmFromWattPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `dbmFromWattU` | `watt` | `Uncertain` |
| `deltaToWye` | `rAb, rBc, rCa` | `number[]` |
| `deltaToWyePropagate` | `input` | `{ result: Uncertain[]; jacobian: number[] }` |
| `deltaToWyeU` | `rAb, rBc, rCa` | `Uncertain[]` |
| `dividerBestPair` | `ratio, series, totalMin, totalMax` | `{ top: number; bottom: number }` |
| `dividerFromESeries` | `vIn, vOut, series, totalMin, totalMax` | `DividerChoice` |
| `eSeriesAbove` | `value, series` | `number` |
| `eSeriesAbovePropagate` | `series, input` | `{ result: Uncertain; gradient: number[] }` |
| `eSeriesAboveU` | `value, series` | `Uncertain` |
| `eSeriesBelow` | `value, series` | `number` |
| `eSeriesBelowPropagate` | `series, input` | `{ result: Uncertain; gradient: number[] }` |
| `eSeriesBelowU` | `value, series` | `Uncertain` |
| `eSeriesValues` | `series` | `number[]` |
| `identity` | `value` | `number` |
| `impedanceRlcParallel` | `frequencyHz, r, inductanceH, capacitanceF` | `Impedance` |
| `impedanceRlcParallelPropagate` | `input` | `{ result: Uncertain[]; jacobian: number[] }` |
| `impedanceRlcParallelU` | `frequencyHz, r, inductanceH, capacitanceF` | `Uncertain[]` |
| `impedanceRlcSeries` | `frequencyHz, r, inductanceH, capacitanceF` | `Impedance` |
| `impedanceRlcSeriesPropagate` | `input` | `{ result: Uncertain[]; jacobian: number[] }` |
| `impedanceRlcSeriesU` | `frequencyHz, r, inductanceH, capacitanceF` | `Uncertain[]` |
| `inductorEnergyJ` | `inductanceH, current` | `number` |
| `inductorEnergyJPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `inductorEnergyJU` | `inductanceH, current` | `Uncertain` |
| `isESeries` | `value, series` | `boolean` |
| `lcResonanceHz` | `inductanceH, capacitanceF` | `number` |
| `lcResonanceHzBatch` | `inductanceH, capacitanceF, out` | `void` |
| `lcResonanceHzPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `lcResonanceHzU` | `inductanceH, capacitanceF` | `Uncertain` |
| `ledResistor` | `vSupply, vForward, currentA` | `number` |
| `ledResistorBatch` | `vSupply, vForward, currentA, out` | `void` |
| `ledResistorFromESeries` | `vSupply, vForward, currentA, ledsInSeries, series` | `LedResistorChoice` |
| `ledResistorPowerW` | `vSupply, vForward, currentA` | `number` |
| `ledResistorPowerWPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `ledResistorPowerWU` | `vSupply, vForward, currentA` | `Uncertain` |
| `ledResistorPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `ledResistorU` | `vSupply, vForward, currentA` | `Uncertain` |
| `nearestESeries` | `value, series` | `number` |
| `nearestESeriesPropagate` | `series, input` | `{ result: Uncertain; gradient: number[] }` |
| `nearestESeriesU` | `value, series` | `Uncertain` |
| `ohmsLawCurrent` | `voltage, resistance` | `number` |
| `ohmsLawCurrentPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `ohmsLawCurrentU` | `voltage, resistance` | `Uncertain` |
| `ohmsLawResistance` | `voltage, current` | `number` |
| `ohmsLawResistancePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `ohmsLawResistanceU` | `voltage, current` | `Uncertain` |
| `ohmsLawVoltage` | `current, resistance` | `number` |
| `ohmsLawVoltageBatch` | `current, resistance, out` | `void` |
| `ohmsLawVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `ohmsLawVoltageU` | `current, resistance` | `Uncertain` |
| `opampBandwidthHz` | `gainBandwidthHz, noiseGain` | `number` |
| `opampBandwidthHzPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `opampBandwidthHzU` | `gainBandwidthHz, noiseGain` | `Uncertain` |
| `opampGainInverting` | `rF, rIn` | `number` |
| `opampGainInvertingPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `opampGainInvertingU` | `rF, rIn` | `Uncertain` |
| `opampGainNoninverting` | `rF, rG` | `number` |
| `opampGainNoninvertingPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `opampGainNoninvertingU` | `rF, rG` | `Uncertain` |
| `opampOutputDifference` | `gain, vPlus, vMinus` | `number` |
| `opampOutputDifferencePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `opampOutputDifferenceU` | `gain, vPlus, vMinus` | `Uncertain` |
| `parallel` | `values` | `number` |
| `parallelExact` | `values` | `{ numerator: bigint; denominator: bigint }` |
| `parallelU` | `values` | `Uncertain` |
| `powerFromCurrent` | `current, resistance` | `number` |
| `powerFromCurrentPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `powerFromCurrentU` | `current, resistance` | `Uncertain` |
| `powerFromVoltage` | `voltage, resistance` | `number` |
| `powerFromVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `powerFromVoltageU` | `voltage, resistance` | `Uncertain` |
| `powerRatioFromDb` | `db` | `number` |
| `powerRatioFromDbPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `powerRatioFromDbU` | `db` | `Uncertain` |
| `qualityFactorParallel` | `r, inductanceH, capacitanceF` | `number` |
| `qualityFactorParallelPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `qualityFactorParallelU` | `r, inductanceH, capacitanceF` | `Uncertain` |
| `qualityFactorSeries` | `r, inductanceH, capacitanceF` | `number` |
| `qualityFactorSeriesPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `qualityFactorSeriesU` | `r, inductanceH, capacitanceF` | `Uncertain` |
| `rcChargeVoltage` | `vIn, r, c, timeS` | `number` |
| `rcChargeVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcChargeVoltageU` | `vIn, r, c, timeS` | `Uncertain` |
| `rcCutoffHz` | `r, c` | `number` |
| `rcCutoffHzBatch` | `r, c, out` | `void` |
| `rcCutoffHzPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcCutoffHzU` | `r, c` | `Uncertain` |
| `rcDischargeVoltage` | `vStart, r, c, timeS` | `number` |
| `rcDischargeVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcDischargeVoltageU` | `vStart, r, c, timeS` | `Uncertain` |
| `rcHighpassGain` | `frequencyHz, r, c` | `number` |
| `rcHighpassGainPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcHighpassGainU` | `frequencyHz, r, c` | `Uncertain` |
| `rcHighpassPhaseRad` | `frequencyHz, r, c` | `number` |
| `rcHighpassPhaseRadPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcHighpassPhaseRadU` | `frequencyHz, r, c` | `Uncertain` |
| `rcLowpassGain` | `frequencyHz, r, c` | `number` |
| `rcLowpassGainPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcLowpassGainU` | `frequencyHz, r, c` | `Uncertain` |
| `rcLowpassPhaseRad` | `frequencyHz, r, c` | `number` |
| `rcLowpassPhaseRadPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcLowpassPhaseRadU` | `frequencyHz, r, c` | `Uncertain` |
| `rcPairForCutoff` | `frequencyHz, series, cMinF, cMaxF` | `{ r: number; c: number }` |
| `rcTimeConstant` | `r, c` | `number` |
| `rcTimeConstantPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcTimeConstantU` | `r, c` | `Uncertain` |
| `rcTimeToVoltage` | `vIn, r, c, vTarget` | `number` |
| `rcTimeToVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rcTimeToVoltageU` | `vIn, r, c, vTarget` | `Uncertain` |
| `reactanceCapacitor` | `frequencyHz, capacitanceF` | `number` |
| `reactanceCapacitorPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `reactanceCapacitorU` | `frequencyHz, capacitanceF` | `Uncertain` |
| `reactanceInductor` | `frequencyHz, inductanceH` | `number` |
| `reactanceInductorPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `reactanceInductorU` | `frequencyHz, inductanceH` | `Uncertain` |
| `resistorBestPair` | `value, series` | `ResistorPair` |
| `resistorColorCode` | `value, tolerancePercent, bands` | `Color[]` |
| `resistorColorCodePropagate` | `tolerancePercent, bands, input` | `{ colors: Color[]; result: Uncertain; gradient: number[] }` |
| `resistorColorCodeU` | `value, tolerancePercent, bands` | `{ colors: Color[]; result: Uncertain }` |
| `resistorFromColors` | `bands` | `ResistorColors` |
| `resistorFromMark` | `text` | `number` |
| `rlCutoffHz` | `r, inductanceH` | `number` |
| `rlCutoffHzPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rlCutoffHzU` | `r, inductanceH` | `Uncertain` |
| `rlTimeConstant` | `inductanceH, r` | `number` |
| `rlTimeConstantPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `rlTimeConstantU` | `inductanceH, r` | `Uncertain` |
| `series` | `values` | `number` |
| `seriesTolerancePercent` | `series` | `number` |
| `seriesU` | `values` | `Uncertain` |
| `timer555Astable` | `ra, rb, c` | `Astable555` |
| `timer555AstablePropagate` | `input` | `{ result: Uncertain[]; jacobian: number[] }` |
| `timer555AstableU` | `ra, rb, c` | `Uncertain[]` |
| `timer555Monostable` | `r, c` | `number` |
| `timer555MonostablePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `timer555MonostableU` | `r, c` | `Uncertain` |
| `timer555Parts` | `frequencyHz, duty, series, c` | `{ ra: number; rb: number }` |
| `tolerance` | `value, percent` | `Measured` |
| `voltageDivider` | `vIn, rTop, rBottom` | `number` |
| `voltageDividerBatch` | `vIn, rTop, rBottom, out` | `void` |
| `voltageDividerLoaded` | `vIn, rTop, rBottom, rLoad` | `number` |
| `voltageDividerLoadedPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `voltageDividerLoadedU` | `vIn, rTop, rBottom, rLoad` | `Uncertain` |
| `voltageDividerPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `voltageDividerU` | `vIn, rTop, rBottom` | `Uncertain` |
| `wattFromDbm` | `dbm` | `number` |
| `wattFromDbmPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `wattFromDbmU` | `dbm` | `Uncertain` |
| `wheatstoneUnknown` | `r1, r2, r3` | `number` |
| `wheatstoneUnknownPropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `wheatstoneUnknownU` | `r1, r2, r3` | `Uncertain` |
| `wheatstoneVoltage` | `vIn, r1, r2, r3, r4` | `number` |
| `wheatstoneVoltagePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `wheatstoneVoltageU` | `vIn, r1, r2, r3, r4` | `Uncertain` |
| `wireResistance` | `lengthM, areaM2, resistivityOhmM` | `number` |
| `wireResistancePropagate` | `input` | `{ result: Uncertain; gradient: number[] }` |
| `wireResistanceU` | `lengthM, areaM2, resistivityOhmM` | `Uncertain` |
| `wireVoltageDrop` | `currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit` | `WireVoltageDrop` |
| `wireVoltageDropU` | `currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit` | `Uncertain` |
| `wyeToDelta` | `rA, rB, rC` | `number[]` |
| `wyeToDeltaPropagate` | `input` | `{ result: Uncertain[]; jacobian: number[] }` |
| `wyeToDeltaU` | `rA, rB, rC` | `Uncertain[]` |
<!-- functions:end -->

## Licence

MIT OR Apache-2.0, at your option. Copyright (c) 2026 Kevin J. Rice.

## Release notes

- 0.1.0: not released yet. First version.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
