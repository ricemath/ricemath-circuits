# ricemath-circuits for Kotlin

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Kotlin: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result.

The package is `com.ricemath.circuits.kotlin`. It is a thin layer over the Java package `com.ricemath.circuits`: it adds named arguments and default arguments, and it does no calculation. It is for the desktop and server JVM, Java 22 or later. It is not for Android.

## Install

The package calls the C library `ricemath_circuits_capi`, through the Java package. Build the library and the package from the source folder of a copy of the repository:

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
javac --release 22 -d classes $(find java/src/main -name '*.java')
kotlinc -jvm-target 22 -cp classes -d classes kotlin/src/main/kotlin
```

Put the folder `classes` and the file `kotlin-stdlib.jar` of your Kotlin install on the class path. Start Java with `--enable-native-access=ALL-UNNAMED` and the system property `ricemath.circuits.lib` set to the file `libricemath_circuits_capi.so` (`.dylib` or `.dll` on other systems). The Java page says where else the package looks for the C library.

## Example

```kotlin
import com.ricemath.circuits.CircuitsException
import com.ricemath.circuits.Measured
import com.ricemath.circuits.kotlin.*

fun main() {
    println(rcCutoffHz(r = 10000.0, c = 1e-8))
    println(resistorColorCode(value = 4700.0, tolerancePercent = 5.0, bands = 4).toList())
    println(bandwidthHzU(Measured(1000.0, 10.0), Measured(5.0, 0.1)))
    try {
        rcCutoffHz(r = -1.0, c = 1e-8)
    } catch (error: CircuitsException) {
        println("${error.kind()} ${error.argument()} ${error.reason()}")
    }
}
```

Output:

```text
1591.5494309189535
[YELLOW, VIOLET, RED, GOLD]
Uncertain[value=200.0, stdDev=4.47213595499958, warning=NONE]
INVALID r must be above 0
```

## How to read an error

Every error is a `CircuitsException`. It is an unchecked exception. It has three fields:

- `kind()`: `INVALID` (an input is not valid), `LENGTH` (a length is wrong), `OVERFLOW` (a number does not fit), `NULL` (a value is missing), `INTERNAL` or `LIBRARY` (the C library could not be loaded);
- `argument()`: the name of the argument that was rejected;
- `reason()`: the reason, in plain words.

After an error, the program goes on. The library keeps no state between calls.

## How to read a result with a standard deviation

A function with the end `U` takes `Measured(value, stdDev)` inputs. It gives an `Uncertain` result with three fields: `value`, `stdDev` (the standard deviation, in the unit of the value) and `warning`. The note `warning` is `NONE` (no problem), `NEAR_LIMIT` (an input is near a limit of its range) or `OUTSIDE_CALIBRATION` (an input is outside the range where the spread is trusted). A function with the end `Propagate` takes `values`, `stdDevs` and a `correlation` matrix. The argument `correlation` is `null` by default, which means independent inputs. It gives a `Propagated` result: `result` (an `Uncertain`) and `gradient`.

## Values

- A number is a `Double`. The library has only the `Double` form, so there is no `Float` form.
- A list of numbers is a `DoubleArray`. A series is an `ESeries` (`E3` to `E192`). A colour is a `Color`.
- A structure result has field names: `Astable555`, `DividerChoice`, `Fraction`, `Impedance`, `PartPair`, `ResistorPair` and others. Read a field as a property, for example `result.value`.
- `parallelExact` takes unsigned 64-bit integers in a `LongArray` and gives a `Fraction`.
- The units are in the table below. See also `docs/pages/functions.md` for the plain words of each function.
- You can call the functions from several threads at the same time.

## Functions

Each line is one function with its other forms. The forms `...U` take `Measured` inputs. The forms `...Propagate` take `values`, `stdDevs` and `correlation`. The package has no `bulk` or `batch` call. The call has the name of the C function in lowerCamelCase.

<!-- functions:begin (written by tools/gen_kotlin.py) -->
| Function | Inputs, with units | Result, with unit | Other forms |
| --- | --- | --- | --- |
| `adcCode(vIn: Double, vRef: Double, bits: Long)` | vIn (V), vRef (V), bits (none) | `Long`: code | none |
| `adcVoltage(code: Long, vRef: Double, bits: Long)` | code (code), vRef (V), bits (none) | `Double`: V | `adcVoltagePropagate`, `adcVoltageU` |
| `amplitudeRatioFromDb(db: Double)` | db (dB) | `Double`: none | `amplitudeRatioFromDbPropagate`, `amplitudeRatioFromDbU` |
| `awgAreaMm2(gauge: Int)` | gauge | `Double`: mm^2 | none |
| `awgDiameterMm(gauge: Int)` | gauge | `Double`: mm | none |
| `awgFromDiameterMm(diameterMm: Double)` | diameterMm | `Double`: mm in, gauge number out | `awgFromDiameterMmPropagate`, `awgFromDiameterMmU` |
| `bandwidthHz(centerHz: Double, q: Double)` | centerHz (Hz), q (number) | `Double`: Hz | `bandwidthHzPropagate`, `bandwidthHzU` |
| `batteryLifeH(capacityAh: Double, currentA: Double)` | capacityAh (Ah), currentA (A) | `Double`: h | `batteryLifeHPropagate`, `batteryLifeHU` |
| `capacitorEnergyJ(capacitanceF: Double, voltage: Double)` | capacitanceF (F), voltage (V) | `Double`: J | `capacitorEnergyJPropagate`, `capacitorEnergyJU` |
| `capacitorFromMark(text: String)` | text | `Double`: picofarad | none |
| `capacitorsParallel(values: DoubleArray)` | values | `Double`: farad | `capacitorsParallelU` |
| `capacitorsSeries(values: DoubleArray)` | values | `Double`: farad | `capacitorsSeriesU` |
| `currentDivider(iIn: Double, rBranch: Double, rOther: Double)` | iIn (A), rBranch (ohm), rOther (ohm) | `Double`: A | `currentDividerPropagate`, `currentDividerU` |
| `dbFromAmplitudeRatio(ratio: Double)` | ratio (none) | `Double`: dB | `dbFromAmplitudeRatioPropagate`, `dbFromAmplitudeRatioU` |
| `dbFromPowerRatio(ratio: Double)` | ratio (none) | `Double`: dB | `dbFromPowerRatioPropagate`, `dbFromPowerRatioU` |
| `dbmFromWatt(watt: Double)` | watt (W) | `Double`: dBm | `dbmFromWattPropagate`, `dbmFromWattU` |
| `deltaToWye(rAb: Double, rBc: Double, rCa: Double)` | ohm x3 | `DoubleArray`: ohm x3 | `deltaToWyePropagate`, `deltaToWyeU` |
| `dividerBestPair(ratio: Double, series: ESeries, totalMin: Double, totalMax: Double)` | ratio, series, totalMin, totalMax | `PartPair`: ohm | none |
| `dividerFromESeries(vIn: Double, vOut: Double, series: ESeries, totalMin: Double, totalMax: Double)` | vIn (V), vOut (V), series (series), totalMin (ohm), totalMax (ohm) | `DividerChoice`: ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source) | none |
| `eSeriesAbove(value: Double, series: ESeries)` | value, series | `Double`: any unit of the part (ohm, farad, ...) | `eSeriesAbovePropagate`, `eSeriesAboveU` |
| `eSeriesBelow(value: Double, series: ESeries)` | value, series | `Double`: any unit of the part (ohm, farad, ...) | `eSeriesBelowPropagate`, `eSeriesBelowU` |
| `eSeriesValues(series: ESeries)` | series | `IntArray`: mantissa times 100 (no unit) | none |
| `identity(value: Double)` | value | `Double`:  | none |
| `impedanceRlcParallel(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double)` | frequencyHz (Hz), r (ohm), inductanceH (H), capacitanceF (F) | `Impedance`: ohm (real, imag, magnitude), rad (phase) | `impedanceRlcParallelPropagate`, `impedanceRlcParallelU` |
| `impedanceRlcSeries(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double)` | frequencyHz (Hz), r (ohm), inductanceH (H), capacitanceF (F) | `Impedance`: ohm (real, imag, magnitude), rad (phase) | `impedanceRlcSeriesPropagate`, `impedanceRlcSeriesU` |
| `inductorEnergyJ(inductanceH: Double, current: Double)` | inductanceH (H), current (A) | `Double`: J | `inductorEnergyJPropagate`, `inductorEnergyJU` |
| `isESeries(value: Double, series: ESeries)` | value, series | `Boolean`: any unit | none |
| `lcResonanceHz(inductanceH: Double, capacitanceF: Double)` | inductanceH (H), capacitanceF (F) | `Double`: Hz | `lcResonanceHzPropagate`, `lcResonanceHzU` |
| `ledResistor(vSupply: Double, vForward: Double, currentA: Double)` | vSupply (V), vForward (V), currentA (A) | `Double`: ohm | `ledResistorPropagate`, `ledResistorU` |
| `ledResistorFromESeries(vSupply: Double, vForward: Double, currentA: Double, ledsInSeries: Long, series: ESeries)` | vSupply (V), vForward (V), currentA (A), ledsInSeries (count), series (series) | `LedResistorChoice`: ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio | none |
| `ledResistorPowerW(vSupply: Double, vForward: Double, currentA: Double)` | vSupply (V), vForward (V), currentA (A) | `Double`: W | `ledResistorPowerWPropagate`, `ledResistorPowerWU` |
| `nearestESeries(value: Double, series: ESeries)` | value, series | `Double`: any unit of the part (ohm, farad, ...) | `nearestESeriesPropagate`, `nearestESeriesU` |
| `ohmsLawCurrent(voltage: Double, resistance: Double)` | voltage (V), resistance (ohm) | `Double`: A | `ohmsLawCurrentPropagate`, `ohmsLawCurrentU` |
| `ohmsLawResistance(voltage: Double, current: Double)` | voltage (V), current (A) | `Double`: ohm | `ohmsLawResistancePropagate`, `ohmsLawResistanceU` |
| `ohmsLawVoltage(current: Double, resistance: Double)` | current (A), resistance (ohm) | `Double`: V | `ohmsLawVoltagePropagate`, `ohmsLawVoltageU` |
| `opampBandwidthHz(gainBandwidthHz: Double, noiseGain: Double)` | gainBandwidthHz (Hz), noiseGain (none) | `Double`: Hz | `opampBandwidthHzPropagate`, `opampBandwidthHzU` |
| `opampGainInverting(rF: Double, rIn: Double)` | rF (ohm), rIn (ohm) | `Double`: none | `opampGainInvertingPropagate`, `opampGainInvertingU` |
| `opampGainNoninverting(rF: Double, rG: Double)` | rF (ohm), rG (ohm) | `Double`: none | `opampGainNoninvertingPropagate`, `opampGainNoninvertingU` |
| `opampOutputDifference(gain: Double, vPlus: Double, vMinus: Double)` | gain (none), vPlus (V), vMinus (V) | `Double`: V | `opampOutputDifferencePropagate`, `opampOutputDifferenceU` |
| `parallel(values: DoubleArray)` | values | `Double`: ohm | `parallelU` |
| `parallelExact(values: LongArray)` | values (any unit of the integers) | `Fraction`: (numerator, denominator) | none |
| `powerFromCurrent(current: Double, resistance: Double)` | current (A), resistance (ohm) | `Double`: W | `powerFromCurrentPropagate`, `powerFromCurrentU` |
| `powerFromVoltage(voltage: Double, resistance: Double)` | voltage (V), resistance (ohm) | `Double`: W | `powerFromVoltagePropagate`, `powerFromVoltageU` |
| `powerRatioFromDb(db: Double)` | db (dB) | `Double`: none | `powerRatioFromDbPropagate`, `powerRatioFromDbU` |
| `qualityFactorParallel(r: Double, inductanceH: Double, capacitanceF: Double)` | r (ohm), inductanceH (H), capacitanceF (F) | `Double`: number | `qualityFactorParallelPropagate`, `qualityFactorParallelU` |
| `qualityFactorSeries(r: Double, inductanceH: Double, capacitanceF: Double)` | r (ohm), inductanceH (H), capacitanceF (F) | `Double`: number | `qualityFactorSeriesPropagate`, `qualityFactorSeriesU` |
| `rcChargeVoltage(vIn: Double, r: Double, c: Double, timeS: Double)` | vIn (V), r (ohm), c (F), timeS (s) | `Double`: V | `rcChargeVoltagePropagate`, `rcChargeVoltageU` |
| `rcCutoffHz(r: Double, c: Double)` | r (ohm), c (F) | `Double`: Hz | `rcCutoffHzPropagate`, `rcCutoffHzU` |
| `rcDischargeVoltage(vStart: Double, r: Double, c: Double, timeS: Double)` | vStart (V), r (ohm), c (F), timeS (s) | `Double`: V | `rcDischargeVoltagePropagate`, `rcDischargeVoltageU` |
| `rcHighpassGain(frequencyHz: Double, r: Double, c: Double)` | frequencyHz (Hz), r (ohm), c (F) | `Double`: number | `rcHighpassGainPropagate`, `rcHighpassGainU` |
| `rcHighpassPhaseRad(frequencyHz: Double, r: Double, c: Double)` | frequencyHz (Hz), r (ohm), c (F) | `Double`: rad | `rcHighpassPhaseRadPropagate`, `rcHighpassPhaseRadU` |
| `rcLowpassGain(frequencyHz: Double, r: Double, c: Double)` | frequencyHz (Hz), r (ohm), c (F) | `Double`: number | `rcLowpassGainPropagate`, `rcLowpassGainU` |
| `rcLowpassPhaseRad(frequencyHz: Double, r: Double, c: Double)` | frequencyHz (Hz), r (ohm), c (F) | `Double`: rad | `rcLowpassPhaseRadPropagate`, `rcLowpassPhaseRadU` |
| `rcPairForCutoff(frequencyHz: Double, series: ESeries, cMinF: Double, cMaxF: Double)` | frequencyHz (Hz), series (series), cMinF (F), cMaxF (F) | `PartPair`: (ohm, F) | none |
| `rcTimeConstant(r: Double, c: Double)` | r (ohm), c (F) | `Double`: s | `rcTimeConstantPropagate`, `rcTimeConstantU` |
| `rcTimeToVoltage(vIn: Double, r: Double, c: Double, vTarget: Double)` | vIn (V), r (ohm), c (F), vTarget (V) | `Double`: s | `rcTimeToVoltagePropagate`, `rcTimeToVoltageU` |
| `reactanceCapacitor(frequencyHz: Double, capacitanceF: Double)` | frequencyHz (Hz), capacitanceF (F) | `Double`: ohm | `reactanceCapacitorPropagate`, `reactanceCapacitorU` |
| `reactanceInductor(frequencyHz: Double, inductanceH: Double)` | frequencyHz (Hz), inductanceH (H) | `Double`: ohm | `reactanceInductorPropagate`, `reactanceInductorU` |
| `resistorBestPair(value: Double, series: ESeries)` | value, series | `ResistorPair`: ohm | none |
| `resistorColorCode(value: Double, tolerancePercent: Double, bands: Int)` | value, tolerancePercent, bands | `Array<Color>`: ohm, percent | `resistorColorCodePropagate`, `resistorColorCodeU` |
| `resistorFromColors(bands: Array<Color>)` | bands | `ResistorColors`: ohm, percent, ppm per kelvin | none |
| `resistorFromMark(text: String)` | text | `Double`: ohm | none |
| `rlCutoffHz(r: Double, inductanceH: Double)` | r (ohm), inductanceH (H) | `Double`: Hz | `rlCutoffHzPropagate`, `rlCutoffHzU` |
| `rlTimeConstant(inductanceH: Double, r: Double)` | inductanceH (H), r (ohm) | `Double`: s | `rlTimeConstantPropagate`, `rlTimeConstantU` |
| `series(values: DoubleArray)` | values | `Double`: ohm | `seriesU` |
| `seriesTolerancePercent(series: ESeries)` | series | `Double`: percent | none |
| `timer555Astable(ra: Double, rb: Double, c: Double)` | ra (ohm), rb (ohm), c (F) | `Astable555`: s (high, low, period), Hz, duty | `timer555AstablePropagate`, `timer555AstableU` |
| `timer555Monostable(r: Double, c: Double)` | r (ohm), c (F) | `Double`: s | `timer555MonostablePropagate`, `timer555MonostableU` |
| `timer555Parts(frequencyHz: Double, duty: Double, series: ESeries, c: Double)` | frequencyHz (Hz), duty (none), series (series), c (F) | `PartPair`: ohm, ohm | none |
| `tolerance(value: Double, percent: Double)` | value, percent | `Measured`: value in any unit; percent in percent | none |
| `voltageDivider(vIn: Double, rTop: Double, rBottom: Double)` | vIn (V), rTop (ohm), rBottom (ohm) | `Double`: V | `voltageDividerPropagate`, `voltageDividerU` |
| `voltageDividerLoaded(vIn: Double, rTop: Double, rBottom: Double, rLoad: Double)` | vIn (V), rTop (ohm), rBottom (ohm), rLoad (ohm) | `Double`: V | `voltageDividerLoadedPropagate`, `voltageDividerLoadedU` |
| `wattFromDbm(dbm: Double)` | dbm (dBm) | `Double`: W | `wattFromDbmPropagate`, `wattFromDbmU` |
| `wheatstoneUnknown(r1: Double, r2: Double, r3: Double)` | ohm x3 | `Double`: ohm | `wheatstoneUnknownPropagate`, `wheatstoneUnknownU` |
| `wheatstoneVoltage(vIn: Double, r1: Double, r2: Double, r3: Double, r4: Double)` | V, ohm x4 | `Double`: V | `wheatstoneVoltagePropagate`, `wheatstoneVoltageU` |
| `wireResistance(lengthM: Double, areaM2: Double, resistivityOhmM: Double)` | lengthM (m), areaM2 (m^2), resistivityOhmM (ohm m) | `Double`: ohm | `wireResistancePropagate`, `wireResistanceU` |
| `wireVoltageDrop(currentA: Double, lengthM: Double, areaMm2: Double, resistivityOhmM: Double, vSupply: Double, circuit: Int)` | A, m (one way), mm^2, ohm m, V | `WireVoltageDrop`: ohm, V, percent, V, W | `wireVoltageDropU` |
| `wyeToDelta(rA: Double, rB: Double, rC: Double)` | ohm x3 | `DoubleArray`: ohm x3 | `wyeToDeltaPropagate`, `wyeToDeltaU` |

C functions without a Kotlin call:

| C function | Reason |
| --- | --- |
| `resistor_color_code_f32` | the forms of this language come with its own task |
| `resistor_color_code_ratio` | the forms of this language come with its own task |
| `resistor_color_code_i64` | the forms of this language come with its own task |
| `led_resistor_f32` | the forms of this language come with its own task |
| `led_resistor_ratio` | the forms of this language come with its own task |
| `led_resistor_i64` | the forms of this language come with its own task |
| `led_resistor_power_w_f32` | the forms of this language come with its own task |
| `led_resistor_power_w_ratio` | the forms of this language come with its own task |
| `led_resistor_power_w_i64` | the forms of this language come with its own task |
| `timer_555_astable_f32` | the forms of this language come with its own task |
| `timer_555_astable_ratio` | the forms of this language come with its own task |
| `timer_555_astable_i64` | the forms of this language come with its own task |
| `timer_555_monostable_f32` | the forms of this language come with its own task |
| `timer_555_monostable_ratio` | the forms of this language come with its own task |
| `timer_555_monostable_i64` | the forms of this language come with its own task |
| `timer_555_parts_f32` | the forms of this language come with its own task |
| `timer_555_parts_ratio` | the forms of this language come with its own task |
| `timer_555_parts_i64` | the forms of this language come with its own task |
| `opamp_gain_inverting_f32` | the forms of this language come with its own task |
| `opamp_gain_inverting_ratio` | the forms of this language come with its own task |
| `opamp_gain_inverting_i64` | the forms of this language come with its own task |
| `opamp_gain_noninverting_f32` | the forms of this language come with its own task |
| `opamp_gain_noninverting_ratio` | the forms of this language come with its own task |
| `opamp_gain_noninverting_i64` | the forms of this language come with its own task |
| `opamp_output_difference_f32` | the forms of this language come with its own task |
| `opamp_output_difference_ratio` | the forms of this language come with its own task |
| `opamp_output_difference_i64` | the forms of this language come with its own task |
| `opamp_bandwidth_hz_f32` | the forms of this language come with its own task |
| `opamp_bandwidth_hz_ratio` | the forms of this language come with its own task |
| `opamp_bandwidth_hz_i64` | the forms of this language come with its own task |
| `db_from_power_ratio_f32` | the forms of this language come with its own task |
| `db_from_power_ratio_ratio` | the forms of this language come with its own task |
| `db_from_power_ratio_i64` | the forms of this language come with its own task |
| `db_from_amplitude_ratio_f32` | the forms of this language come with its own task |
| `db_from_amplitude_ratio_ratio` | the forms of this language come with its own task |
| `db_from_amplitude_ratio_i64` | the forms of this language come with its own task |
| `power_ratio_from_db_f32` | the forms of this language come with its own task |
| `power_ratio_from_db_ratio` | the forms of this language come with its own task |
| `power_ratio_from_db_i64` | the forms of this language come with its own task |
| `amplitude_ratio_from_db_f32` | the forms of this language come with its own task |
| `amplitude_ratio_from_db_ratio` | the forms of this language come with its own task |
| `amplitude_ratio_from_db_i64` | the forms of this language come with its own task |
| `dbm_from_watt_f32` | the forms of this language come with its own task |
| `dbm_from_watt_ratio` | the forms of this language come with its own task |
| `dbm_from_watt_i64` | the forms of this language come with its own task |
| `watt_from_dbm_f32` | the forms of this language come with its own task |
| `watt_from_dbm_ratio` | the forms of this language come with its own task |
| `watt_from_dbm_i64` | the forms of this language come with its own task |
| `adc_code_f32` | the forms of this language come with its own task |
| `adc_code_ratio` | the forms of this language come with its own task |
| `adc_code_i64` | the forms of this language come with its own task |
| `adc_voltage_f32` | the forms of this language come with its own task |
| `adc_voltage_ratio` | the forms of this language come with its own task |
| `adc_voltage_i64` | the forms of this language come with its own task |
| `battery_life_h_f32` | the forms of this language come with its own task |
| `battery_life_h_ratio` | the forms of this language come with its own task |
| `battery_life_h_i64` | the forms of this language come with its own task |
| `resistor_from_mark_f32` | the forms of this language come with its own task |
| `capacitor_from_mark_f32` | the forms of this language come with its own task |
| `ohms_law_voltage_f32` | the forms of this language come with its own task |
| `ohms_law_voltage_ratio` | the forms of this language come with its own task |
| `ohms_law_voltage_i64` | the forms of this language come with its own task |
| `ohms_law_current_f32` | the forms of this language come with its own task |
| `ohms_law_current_ratio` | the forms of this language come with its own task |
| `ohms_law_current_i64` | the forms of this language come with its own task |
| `ohms_law_resistance_f32` | the forms of this language come with its own task |
| `ohms_law_resistance_ratio` | the forms of this language come with its own task |
| `ohms_law_resistance_i64` | the forms of this language come with its own task |
| `power_from_voltage_f32` | the forms of this language come with its own task |
| `power_from_voltage_ratio` | the forms of this language come with its own task |
| `power_from_voltage_i64` | the forms of this language come with its own task |
| `power_from_current_f32` | the forms of this language come with its own task |
| `power_from_current_ratio` | the forms of this language come with its own task |
| `power_from_current_i64` | the forms of this language come with its own task |
| `series_f32` | the forms of this language come with its own task |
| `series_ratio` | the forms of this language come with its own task |
| `series_i64` | the forms of this language come with its own task |
| `parallel_f32` | the forms of this language come with its own task |
| `parallel_ratio` | the forms of this language come with its own task |
| `parallel_i64` | the forms of this language come with its own task |
| `capacitors_series_f32` | the forms of this language come with its own task |
| `capacitors_series_ratio` | the forms of this language come with its own task |
| `capacitors_series_i64` | the forms of this language come with its own task |
| `capacitors_parallel_f32` | the forms of this language come with its own task |
| `capacitors_parallel_ratio` | the forms of this language come with its own task |
| `capacitors_parallel_i64` | the forms of this language come with its own task |
| `voltage_divider_f32` | the forms of this language come with its own task |
| `voltage_divider_ratio` | the forms of this language come with its own task |
| `voltage_divider_i64` | the forms of this language come with its own task |
| `current_divider_f32` | the forms of this language come with its own task |
| `current_divider_ratio` | the forms of this language come with its own task |
| `current_divider_i64` | the forms of this language come with its own task |
| `voltage_divider_loaded_f32` | the forms of this language come with its own task |
| `voltage_divider_loaded_ratio` | the forms of this language come with its own task |
| `voltage_divider_loaded_i64` | the forms of this language come with its own task |
| `wheatstone_voltage_f32` | the forms of this language come with its own task |
| `wheatstone_voltage_ratio` | the forms of this language come with its own task |
| `wheatstone_voltage_i64` | the forms of this language come with its own task |
| `wheatstone_unknown_f32` | the forms of this language come with its own task |
| `wheatstone_unknown_ratio` | the forms of this language come with its own task |
| `wheatstone_unknown_i64` | the forms of this language come with its own task |
| `delta_to_wye_f32` | the forms of this language come with its own task |
| `delta_to_wye_ratio` | the forms of this language come with its own task |
| `delta_to_wye_i64` | the forms of this language come with its own task |
| `wye_to_delta_f32` | the forms of this language come with its own task |
| `wye_to_delta_ratio` | the forms of this language come with its own task |
| `wye_to_delta_i64` | the forms of this language come with its own task |
| `divider_best_pair_f32` | the forms of this language come with its own task |
| `divider_best_pair_ratio` | the forms of this language come with its own task |
| `divider_best_pair_i64` | the forms of this language come with its own task |
| `resistor_best_pair_f32` | the forms of this language come with its own task |
| `resistor_best_pair_ratio` | the forms of this language come with its own task |
| `resistor_best_pair_i64` | the forms of this language come with its own task |
| `reactance_capacitor_f32` | the forms of this language come with its own task |
| `reactance_capacitor_ratio` | the forms of this language come with its own task |
| `reactance_capacitor_i64` | the forms of this language come with its own task |
| `reactance_inductor_f32` | the forms of this language come with its own task |
| `reactance_inductor_ratio` | the forms of this language come with its own task |
| `reactance_inductor_i64` | the forms of this language come with its own task |
| `impedance_rlc_series_f32` | the forms of this language come with its own task |
| `impedance_rlc_series_ratio` | the forms of this language come with its own task |
| `impedance_rlc_series_i64` | the forms of this language come with its own task |
| `impedance_rlc_parallel_f32` | the forms of this language come with its own task |
| `impedance_rlc_parallel_ratio` | the forms of this language come with its own task |
| `impedance_rlc_parallel_i64` | the forms of this language come with its own task |
| `rc_time_constant_f32` | the forms of this language come with its own task |
| `rc_time_constant_ratio` | the forms of this language come with its own task |
| `rc_time_constant_i64` | the forms of this language come with its own task |
| `rl_time_constant_f32` | the forms of this language come with its own task |
| `rl_time_constant_ratio` | the forms of this language come with its own task |
| `rl_time_constant_i64` | the forms of this language come with its own task |
| `rc_charge_voltage_f32` | the forms of this language come with its own task |
| `rc_charge_voltage_ratio` | the forms of this language come with its own task |
| `rc_charge_voltage_i64` | the forms of this language come with its own task |
| `rc_discharge_voltage_f32` | the forms of this language come with its own task |
| `rc_discharge_voltage_ratio` | the forms of this language come with its own task |
| `rc_discharge_voltage_i64` | the forms of this language come with its own task |
| `rc_time_to_voltage_f32` | the forms of this language come with its own task |
| `rc_time_to_voltage_ratio` | the forms of this language come with its own task |
| `rc_time_to_voltage_i64` | the forms of this language come with its own task |
| `rc_cutoff_hz_f32` | the forms of this language come with its own task |
| `rc_cutoff_hz_ratio` | the forms of this language come with its own task |
| `rc_cutoff_hz_i64` | the forms of this language come with its own task |
| `rl_cutoff_hz_f32` | the forms of this language come with its own task |
| `rl_cutoff_hz_ratio` | the forms of this language come with its own task |
| `rl_cutoff_hz_i64` | the forms of this language come with its own task |
| `rc_lowpass_gain_f32` | the forms of this language come with its own task |
| `rc_lowpass_gain_ratio` | the forms of this language come with its own task |
| `rc_lowpass_gain_i64` | the forms of this language come with its own task |
| `rc_highpass_gain_f32` | the forms of this language come with its own task |
| `rc_highpass_gain_ratio` | the forms of this language come with its own task |
| `rc_highpass_gain_i64` | the forms of this language come with its own task |
| `rc_lowpass_phase_rad_f32` | the forms of this language come with its own task |
| `rc_lowpass_phase_rad_ratio` | the forms of this language come with its own task |
| `rc_lowpass_phase_rad_i64` | the forms of this language come with its own task |
| `rc_highpass_phase_rad_f32` | the forms of this language come with its own task |
| `rc_highpass_phase_rad_ratio` | the forms of this language come with its own task |
| `rc_highpass_phase_rad_i64` | the forms of this language come with its own task |
| `lc_resonance_hz_f32` | the forms of this language come with its own task |
| `lc_resonance_hz_ratio` | the forms of this language come with its own task |
| `lc_resonance_hz_i64` | the forms of this language come with its own task |
| `quality_factor_series_f32` | the forms of this language come with its own task |
| `quality_factor_series_ratio` | the forms of this language come with its own task |
| `quality_factor_series_i64` | the forms of this language come with its own task |
| `quality_factor_parallel_f32` | the forms of this language come with its own task |
| `quality_factor_parallel_ratio` | the forms of this language come with its own task |
| `quality_factor_parallel_i64` | the forms of this language come with its own task |
| `bandwidth_hz_f32` | the forms of this language come with its own task |
| `bandwidth_hz_ratio` | the forms of this language come with its own task |
| `bandwidth_hz_i64` | the forms of this language come with its own task |
| `capacitor_energy_j_f32` | the forms of this language come with its own task |
| `capacitor_energy_j_ratio` | the forms of this language come with its own task |
| `capacitor_energy_j_i64` | the forms of this language come with its own task |
| `inductor_energy_j_f32` | the forms of this language come with its own task |
| `inductor_energy_j_ratio` | the forms of this language come with its own task |
| `inductor_energy_j_i64` | the forms of this language come with its own task |
| `rc_pair_for_cutoff_f32` | the forms of this language come with its own task |
| `rc_pair_for_cutoff_ratio` | the forms of this language come with its own task |
| `rc_pair_for_cutoff_i64` | the forms of this language come with its own task |
| `e_series_below_f32` | the forms of this language come with its own task |
| `e_series_below_ratio` | the forms of this language come with its own task |
| `e_series_below_i64` | the forms of this language come with its own task |
| `e_series_above_f32` | the forms of this language come with its own task |
| `e_series_above_ratio` | the forms of this language come with its own task |
| `e_series_above_i64` | the forms of this language come with its own task |
| `nearest_e_series_f32` | the forms of this language come with its own task |
| `nearest_e_series_ratio` | the forms of this language come with its own task |
| `nearest_e_series_i64` | the forms of this language come with its own task |
| `is_e_series_ratio` | the forms of this language come with its own task |
| `is_e_series_i64` | the forms of this language come with its own task |
| `series_tolerance_percent_f32` | the forms of this language come with its own task |
| `tolerance_f32` | the forms of this language come with its own task |
| `tolerance_ratio` | the forms of this language come with its own task |
| `tolerance_i64` | the forms of this language come with its own task |
| `led_resistor_from_e_series_f32` | the forms of this language come with its own task |
| `led_resistor_from_e_series_ratio` | the forms of this language come with its own task |
| `led_resistor_from_e_series_i64` | the forms of this language come with its own task |
| `divider_from_e_series_f32` | the forms of this language come with its own task |
| `divider_from_e_series_ratio` | the forms of this language come with its own task |
| `divider_from_e_series_i64` | the forms of this language come with its own task |
| `awg_diameter_mm_f32` | the forms of this language come with its own task |
| `awg_area_mm2_f32` | the forms of this language come with its own task |
| `awg_from_diameter_mm_f32` | the forms of this language come with its own task |
| `awg_from_diameter_mm_ratio` | the forms of this language come with its own task |
| `awg_from_diameter_mm_i64` | the forms of this language come with its own task |
| `wire_resistance_f32` | the forms of this language come with its own task |
| `wire_resistance_ratio` | the forms of this language come with its own task |
| `wire_resistance_i64` | the forms of this language come with its own task |
| `identity_f32` | the forms of this language come with its own task |
| `identity_ratio` | the forms of this language come with its own task |
| `identity_i64` | the forms of this language come with its own task |
<!-- functions:end -->

## Functions with no Kotlin call

None. The file `kotlin/not-in-this-package.tsv` lists each function of the C library that this package does not have, with the reason.

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
