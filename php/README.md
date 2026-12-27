# ricemath-circuits for PHP

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

<!-- package: in preparation -->
The PHP package is in preparation. A PHP program can call the C library of this project now with the FFI extension of PHP.

Use the page [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) now.

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
<!-- functions:begin (written by tools/gen_php.py) -->
| Function and forms | Inputs | Units | Result |
| --- | --- | --- | --- |
| `adcCode` | `$vIn`, `$vRef`, `$bits` | V, V, none -> code | an int |
| `adcVoltage`, `adcVoltageU`, `adcVoltagePropagate` | `$code`, `$vRef`, `$bits` | code, V, none -> V | a float |
| `amplitudeRatioFromDb`, `amplitudeRatioFromDbU`, `amplitudeRatioFromDbPropagate` | `$db` | dB -> none | a float |
| `awgAreaMm2` | `$gauge` | mm^2 | a float |
| `awgDiameterMm` | `$gauge` | mm | a float |
| `awgFromDiameterMm`, `awgFromDiameterMmU`, `awgFromDiameterMmPropagate` | `$diameterMm` | mm in, gauge number out | a float |
| `bandwidthHz`, `bandwidthHzU`, `bandwidthHzPropagate` | `$centerHz`, `$q` | Hz, number -> Hz | a float |
| `batteryLifeH`, `batteryLifeHU`, `batteryLifeHPropagate` | `$capacityAh`, `$currentA` | Ah, A -> h | a float |
| `capacitorEnergyJ`, `capacitorEnergyJU`, `capacitorEnergyJPropagate` | `$capacitanceF`, `$voltage` | F, V -> J | a float |
| `capacitorFromMark` | `$text` | picofarad | a float |
| `capacitorsParallel`, `capacitorsParallelU` | `$values` | farad | a float |
| `capacitorsSeries`, `capacitorsSeriesU` | `$values` | farad | a float |
| `currentDivider`, `currentDividerU`, `currentDividerPropagate` | `$iIn`, `$rBranch`, `$rOther` | A, ohm, ohm -> A | a float |
| `dbFromAmplitudeRatio`, `dbFromAmplitudeRatioU`, `dbFromAmplitudeRatioPropagate` | `$ratio` | none -> dB | a float |
| `dbFromPowerRatio`, `dbFromPowerRatioU`, `dbFromPowerRatioPropagate` | `$ratio` | none -> dB | a float |
| `dbmFromWatt`, `dbmFromWattU`, `dbmFromWattPropagate` | `$watt` | W -> dBm | a float |
| `deltaToWye`, `deltaToWyeU`, `deltaToWyePropagate` | `$rAb`, `$rBc`, `$rCa` | ohm x3 -> ohm x3 | a list of floats |
| `dividerBestPair` | `$ratio`, `$series`, `$totalMin`, `$totalMax` | ohm | a PartPair |
| `dividerFromESeries` | `$vIn`, `$vOut`, `$series`, `$totalMin`, `$totalMax` | V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source) | a DividerChoice |
| `eSeriesAbove`, `eSeriesAboveU`, `eSeriesAbovePropagate` | `$value`, `$series` | any unit of the part (ohm, farad, ...) | a float |
| `eSeriesBelow`, `eSeriesBelowU`, `eSeriesBelowPropagate` | `$value`, `$series` | any unit of the part (ohm, farad, ...) | a float |
| `eSeriesValues` | `$series` | mantissa times 100 (no unit) | a list of ints |
| `identity` | `$value` | SI units or none | a float |
| `impedanceRlcParallel`, `impedanceRlcParallelU`, `impedanceRlcParallelPropagate` | `$frequencyHz`, `$r`, `$inductanceH`, `$capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | an Impedance |
| `impedanceRlcSeries`, `impedanceRlcSeriesU`, `impedanceRlcSeriesPropagate` | `$frequencyHz`, `$r`, `$inductanceH`, `$capacitanceF` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) | an Impedance |
| `inductorEnergyJ`, `inductorEnergyJU`, `inductorEnergyJPropagate` | `$inductanceH`, `$current` | H, A -> J | a float |
| `isESeries` | `$value`, `$series` | any unit | a bool |
| `lcResonanceHz`, `lcResonanceHzU`, `lcResonanceHzPropagate` | `$inductanceH`, `$capacitanceF` | H, F -> Hz | a float |
| `ledResistor`, `ledResistorU`, `ledResistorPropagate` | `$vSupply`, `$vForward`, `$currentA` | V, V, A -> ohm | a float |
| `ledResistorFromESeries` | `$vSupply`, `$vForward`, `$currentA`, `$ledsInSeries`, `$series` | V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio | a LedResistorChoice |
| `ledResistorPowerW`, `ledResistorPowerWU`, `ledResistorPowerWPropagate` | `$vSupply`, `$vForward`, `$currentA` | V, V, A -> W | a float |
| `nearestESeries`, `nearestESeriesU`, `nearestESeriesPropagate` | `$value`, `$series` | any unit of the part (ohm, farad, ...) | a float |
| `ohmsLawCurrent`, `ohmsLawCurrentU`, `ohmsLawCurrentPropagate` | `$voltage`, `$resistance` | V, ohm -> A | a float |
| `ohmsLawResistance`, `ohmsLawResistanceU`, `ohmsLawResistancePropagate` | `$voltage`, `$current` | V, A -> ohm | a float |
| `ohmsLawVoltage`, `ohmsLawVoltageU`, `ohmsLawVoltagePropagate` | `$current`, `$resistance` | A, ohm -> V | a float |
| `opampBandwidthHz`, `opampBandwidthHzU`, `opampBandwidthHzPropagate` | `$gainBandwidthHz`, `$noiseGain` | Hz, none -> Hz | a float |
| `opampGainInverting`, `opampGainInvertingU`, `opampGainInvertingPropagate` | `$rF`, `$rIn` | ohm, ohm -> none | a float |
| `opampGainNoninverting`, `opampGainNoninvertingU`, `opampGainNoninvertingPropagate` | `$rF`, `$rG` | ohm, ohm -> none | a float |
| `opampOutputDifference`, `opampOutputDifferenceU`, `opampOutputDifferencePropagate` | `$gain`, `$vPlus`, `$vMinus` | none, V, V -> V | a float |
| `parallel`, `parallelU` | `$values` | ohm | a float |
| `parallelExact` | `$values` | any unit of the integers -> (numerator, denominator) | a Fraction |
| `powerFromCurrent`, `powerFromCurrentU`, `powerFromCurrentPropagate` | `$current`, `$resistance` | A, ohm -> W | a float |
| `powerFromVoltage`, `powerFromVoltageU`, `powerFromVoltagePropagate` | `$voltage`, `$resistance` | V, ohm -> W | a float |
| `powerRatioFromDb`, `powerRatioFromDbU`, `powerRatioFromDbPropagate` | `$db` | dB -> none | a float |
| `qualityFactorParallel`, `qualityFactorParallelU`, `qualityFactorParallelPropagate` | `$r`, `$inductanceH`, `$capacitanceF` | ohm, H, F -> number | a float |
| `qualityFactorSeries`, `qualityFactorSeriesU`, `qualityFactorSeriesPropagate` | `$r`, `$inductanceH`, `$capacitanceF` | ohm, H, F -> number | a float |
| `rcChargeVoltage`, `rcChargeVoltageU`, `rcChargeVoltagePropagate` | `$vIn`, `$r`, `$c`, `$timeS` | V, ohm, F, s -> V | a float |
| `rcCutoffHz`, `rcCutoffHzU`, `rcCutoffHzPropagate` | `$r`, `$c` | ohm, F -> Hz | a float |
| `rcDischargeVoltage`, `rcDischargeVoltageU`, `rcDischargeVoltagePropagate` | `$vStart`, `$r`, `$c`, `$timeS` | V, ohm, F, s -> V | a float |
| `rcHighpassGain`, `rcHighpassGainU`, `rcHighpassGainPropagate` | `$frequencyHz`, `$r`, `$c` | Hz, ohm, F -> number | a float |
| `rcHighpassPhaseRad`, `rcHighpassPhaseRadU`, `rcHighpassPhaseRadPropagate` | `$frequencyHz`, `$r`, `$c` | Hz, ohm, F -> rad | a float |
| `rcLowpassGain`, `rcLowpassGainU`, `rcLowpassGainPropagate` | `$frequencyHz`, `$r`, `$c` | Hz, ohm, F -> number | a float |
| `rcLowpassPhaseRad`, `rcLowpassPhaseRadU`, `rcLowpassPhaseRadPropagate` | `$frequencyHz`, `$r`, `$c` | Hz, ohm, F -> rad | a float |
| `rcPairForCutoff` | `$frequencyHz`, `$series`, `$cMinF`, `$cMaxF` | Hz, series, F, F -> (ohm, F) | a PartPair |
| `rcTimeConstant`, `rcTimeConstantU`, `rcTimeConstantPropagate` | `$r`, `$c` | ohm, F -> s | a float |
| `rcTimeToVoltage`, `rcTimeToVoltageU`, `rcTimeToVoltagePropagate` | `$vIn`, `$r`, `$c`, `$vTarget` | V, ohm, F, V -> s | a float |
| `reactanceCapacitor`, `reactanceCapacitorU`, `reactanceCapacitorPropagate` | `$frequencyHz`, `$capacitanceF` | Hz, F -> ohm | a float |
| `reactanceInductor`, `reactanceInductorU`, `reactanceInductorPropagate` | `$frequencyHz`, `$inductanceH` | Hz, H -> ohm | a float |
| `resistorBestPair` | `$value`, `$series` | ohm | a ResistorPair |
| `resistorColorCode`, `resistorColorCodeU`, `resistorColorCodePropagate` | `$value`, `$tolerancePercent`, `$bands` | ohm, percent | a list of Color |
| `resistorFromColors` | `$bands` | ohm, percent, ppm per kelvin | a ResistorColors |
| `resistorFromMark` | `$text` | ohm | a float |
| `rlCutoffHz`, `rlCutoffHzU`, `rlCutoffHzPropagate` | `$r`, `$inductanceH` | ohm, H -> Hz | a float |
| `rlTimeConstant`, `rlTimeConstantU`, `rlTimeConstantPropagate` | `$inductanceH`, `$r` | H, ohm -> s | a float |
| `series`, `seriesU` | `$values` | ohm | a float |
| `seriesTolerancePercent` | `$series` | percent | a float |
| `timer555Astable`, `timer555AstableU`, `timer555AstablePropagate` | `$ra`, `$rb`, `$c` | ohm, ohm, F -> s (high, low, period), Hz, duty | an Astable555 |
| `timer555Monostable`, `timer555MonostableU`, `timer555MonostablePropagate` | `$r`, `$c` | ohm, F -> s | a float |
| `timer555Parts` | `$frequencyHz`, `$duty`, `$series`, `$c` | Hz, none, series, F -> ohm, ohm | a PartPair |
| `tolerance` | `$value`, `$percent` | value in any unit; percent in percent | a Measured |
| `voltageDivider`, `voltageDividerU`, `voltageDividerPropagate` | `$vIn`, `$rTop`, `$rBottom` | V, ohm, ohm -> V | a float |
| `voltageDividerLoaded`, `voltageDividerLoadedU`, `voltageDividerLoadedPropagate` | `$vIn`, `$rTop`, `$rBottom`, `$rLoad` | V, ohm, ohm, ohm -> V | a float |
| `wattFromDbm`, `wattFromDbmU`, `wattFromDbmPropagate` | `$dbm` | dBm -> W | a float |
| `wheatstoneUnknown`, `wheatstoneUnknownU`, `wheatstoneUnknownPropagate` | `$r1`, `$r2`, `$r3` | ohm x3 -> ohm | a float |
| `wheatstoneVoltage`, `wheatstoneVoltageU`, `wheatstoneVoltagePropagate` | `$vIn`, `$r1`, `$r2`, `$r3`, `$r4` | V, ohm x4 -> V | a float |
| `wireResistance`, `wireResistanceU`, `wireResistancePropagate` | `$lengthM`, `$areaM2`, `$resistivityOhmM` | m, m^2, ohm m -> ohm | a float |
| `wireVoltageDrop`, `wireVoltageDropU` | `$currentA`, `$lengthM`, `$areaMm2`, `$resistivityOhmM`, `$vSupply`, `$circuit` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W | a WireVoltageDrop |
| `wyeToDelta`, `wyeToDeltaU`, `wyeToDeltaPropagate` | `$rA`, `$rB`, `$rC` | ohm x3 -> ohm x3 | a list of floats |
<!-- functions:end -->