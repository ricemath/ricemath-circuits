# ricemath-circuits for PHP

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for PHP: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result.

The package is `ricemath/circuits`, namespace `RiceMath\Circuits`. It needs PHP 8.2 or newer with the `ffi` extension. It has no other package. It runs on PHP 8.2 to 8.5.

## Install

The package calls the C library `ricemath_circuits_capi`. Copy the folder `php/` of the repository to your project and build the C library with cargo:

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
cp target/release/libricemath_circuits_capi.so php/lib/
```

Then use a Composer path repository. In the `composer.json` of your project:

```json
{
    "repositories": [{ "type": "path", "url": "php" }],
    "require": { "ricemath/circuits": "*@dev" }
}
```

Run `composer update ricemath/circuits`. Without Composer, use `require 'php/src/autoload.php';`.

The package looks for the C library in this order:

1. the file named by the environment variable `RICEMATH_CIRCUITS_LIB`;
2. the folder `php/lib/` of the package (the file `libricemath_circuits_capi.so`, `libricemath_circuits_capi.dylib` or `ricemath_circuits_capi.dll`);
3. the system library search.

When none works, the error lists what was tried.

## Web server

The extension `ffi` must be on. On the command line it works with the default settings. In a web server (PHP-FPM, Apache) the default `ffi.enable=preload` refuses `FFI::cdef`, which this package uses. Set `ffi.enable=true` in `php.ini`, or start a test program with `php -d ffi.enable=1`. Only the programs of your own server may use this setting.

To load the classes once for all requests, preload the package with `opcache.preload=/path/to/php/src/autoload.php`. Preloading does not replace `ffi.enable`. Give the web server user the right to read the C library, or set `RICEMATH_CIRCUITS_LIB` in the pool settings.

## Example

```php
<?php
declare(strict_types=1);

require 'php/src/autoload.php';

use RiceMath\Circuits\Circuits;
use RiceMath\Circuits\CircuitsException;
use RiceMath\Circuits\Measured;

printf("%.2f\n", Circuits::rcCutoffHz(10000.0, 1e-8));
echo implode(' ', array_map(fn ($color) => $color->name, Circuits::resistorColorCode(4700.0, 5.0, 4))), "\n";
$width = Circuits::bandwidthHzU(new Measured(1000.0, 10.0), new Measured(5.0, 0.1));
printf("%.2f %.2f %s\n", $width->value, $width->stdDev, $width->warning->name);
try {
    Circuits::rcCutoffHz(-1.0, 1e-8);
} catch (CircuitsException $error) {
    echo $error->kind->name, ' ', $error->argument, ' ', $error->reason, "\n";
}
```

Output:

```text
1591.55
Yellow Violet Red Gold
200.00 4.47 None
Invalid r must be above 0
```

## How to read an error

Every error is a `CircuitsException`. It has three fields:

- `kind`: an `ErrorKind` (`Invalid`: an input is not valid; `Length`: a length is wrong; `Overflow`: a number does not fit; `Null`: a value is missing; `Internal`; `Library`: the C library could not be loaded);
- `argument`: the name of the argument that was rejected;
- `reason`: the reason, in plain words.

After an error, the program goes on. The library keeps no state between calls.

## How to read a result with a standard deviation

A function with the ending `U` takes a `Measured` (`value` and `stdDev`) for each input. It gives an `Uncertain` with three fields: `value`, `stdDev` (the standard deviation of the result) and `warning`. The `warning` is a `Warning`: `None`, `NearLimit` (an input is near a limit of its range) or `OutsideCalibration` (an input is outside the range where the spread is known).

A function with the ending `Propagate` takes a list of `values`, a list of `stdDevs` and an optional `correlation` matrix (or `null`). It gives a `Propagated`: its `result` is an `Uncertain` (or a list of them), and its `gradient` is a list of floats (the Jacobian, row by row, for a function with more than one result).

## Values

- A number is a `float`. The library has only the `double` form, so there is no other float form.
- A list of numbers is an `array`. A series is an `ESeries` (`E3` to `E192`) or its name as a string. A colour is a `Color` or its name as a string.
- A result with more than one number is an object with readonly fields: `Impedance`, `Astable555`, `LedResistorChoice`, `DividerChoice`, `WireVoltageDrop`, `ResistorPair`, `ResistorColors`, `PartPair`.
- `parallelExact` takes non-negative integers and gives a `Fraction`. Its parts are decimal strings.
- The units are in the table: volt, ohm, farad, henry, hertz, second, watt. See also `docs/pages/functions.md` for the plain words of each function.

## Functions

Each function is a static method of `Circuits`. A line of the table has the function and its forms: the plain form, the form `U` and the form `Propagate`. The calls that take a whole list in one call (`series`, `parallel`, `capacitorsSeries`, `capacitorsParallel`, `eSeriesValues` and the forms `U`) are in the table too.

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
| `dbFromAmplitudeRatioPropagate` | `$values`, `$stdDevs`, `$correlation` | SI units or none | a Propagated |
| `dbFromAmplitudeRatioU` | `$ratio` | SI units or none | an Uncertain |
| `dbFromPowerRatioPropagate` | `$values`, `$stdDevs`, `$correlation` | SI units or none | a Propagated |
| `dbFromPowerRatioU` | `$ratio` | SI units or none | an Uncertain |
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

## Release notes

Version 0.1.0: the first release. It has a method for each function of the C library.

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