# ricemath-circuits for Java

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

Everyday electronics formulas for Java: standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and decibels. Each function also has a form that takes a tolerance (a standard deviation) and gives the spread of the result.

The package is `com.ricemath.circuits`. It needs Java 22 or newer. It uses the Foreign Function and Memory API, so it has no JNI code and no other package.

## Install

Add the Maven dependency:

```xml
<dependency>
  <groupId>com.ricemath</groupId>
  <artifactId>ricemath-circuits</artifactId>
  <version>0.1.0</version>
</dependency>
```

Or use Gradle:

```groovy
implementation 'com.ricemath:ricemath-circuits:0.1.0'
```

The jar includes the native library. There is no C library to install. Start Java with
`--enable-native-access=ALL-UNNAMED`.

The jar supports Linux x86_64 and aarch64, macOS x86_64 and aarch64, and Windows x86_64.
It reads `native/<os>-<arch>/<file>` from the jar, extracts it to a private temporary
folder, and removes it when Java exits.

To use your own native library, set the system property `ricemath.circuits.lib` or the
environment variable `RICEMATH_CIRCUITS_LIB` to its full path. The property takes
precedence over the variable; both take precedence over the bundled library.
If the jar has no library for your platform, the error names the platform and the property.

## Example

```java
import com.ricemath.circuits.*;
import java.util.Arrays;

public class Example {
    public static void main(String[] args) {
        System.out.println(Circuits.rcCutoffHz(10000.0, 1e-8));
        System.out.println(Arrays.toString(Circuits.resistorColorCode(4700.0, 5.0, 4)));
        System.out.println(Circuits.bandwidthHzU(new Measured(1000.0, 10.0), new Measured(5.0, 0.1)));
        try {
            Circuits.rcCutoffHz(-1.0, 1e-8);
        } catch (CircuitsException error) {
            System.out.println(error.kind() + " " + error.argument() + " " + error.reason());
        }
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

## Values

- A number is a `double`. The library has only the `double` form, so there is no `float` overload.
- A list of numbers is a `double[]`. A pair (value, standard deviation) is a `Measured`. A series is an `ESeries` (`E3` to `E192`). A colour is a `Color`.
- A result with a spread is an `Uncertain` (`value`, `stdDev`, `warning`). A `Propagated` result has the gradient too.
- An impedance is an `Impedance`, a 555 timer result is an `Astable555`, a best pair of parts is a `ResistorPair` or a `PartPair`.
- `parallelExact` takes unsigned 64-bit integers in a `long[]` and gives a `Fraction`. Read its parts with `Long.toUnsignedString`.
- The units are in each method: volt, ohm, farad, henry, hertz, second, watt. See also `docs/pages/functions.md` for the plain words of each function.
- The methods may be called from several threads at the same time. Each call uses its own memory and keeps none after the call.

## Functions

Each method has the Java name (lowerCamelCase) of the C function. The forms `...U` take `Measured` inputs; the forms `...Propagate` take `values`, `stdDevs` and a `correlation` matrix (or `null`).

<!-- functions:begin (written by java/gen/gen_java.py) -->
| Method | Result | Units |
| --- | --- | --- |
| `adcCode(double vIn, double vRef, long bits)` | `long` | V, V, none -> code |
| `adcVoltage(long code, double vRef, long bits)` | `double` | code, V, none -> V |
| `adcVoltagePropagate(long code, long bits, double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | code, V, none -> V |
| `adcVoltageU(long code, Measured vRef, long bits)` | `Uncertain` | code, V, none -> V |
| `amplitudeRatioFromDb(double db)` | `double` | dB -> none |
| `amplitudeRatioFromDbPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | dB -> none |
| `amplitudeRatioFromDbU(Measured db)` | `Uncertain` | dB -> none |
| `awgAreaMm2(int gauge)` | `double` | mm^2 |
| `awgDiameterMm(int gauge)` | `double` | mm |
| `awgFromDiameterMm(double diameterMm)` | `double` | mm in, gauge number out |
| `awgFromDiameterMmPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | mm in, gauge number out |
| `awgFromDiameterMmU(Measured diameterMm)` | `Uncertain` | mm in, gauge number out |
| `bandwidthHz(double centerHz, double q)` | `double` | Hz, number -> Hz |
| `bandwidthHzPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, number -> Hz |
| `bandwidthHzU(Measured centerHz, Measured q)` | `Uncertain` | Hz, number -> Hz |
| `batteryLifeH(double capacityAh, double currentA)` | `double` | Ah, A -> h |
| `batteryLifeHPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Ah, A -> h |
| `batteryLifeHU(Measured capacityAh, Measured currentA)` | `Uncertain` | Ah, A -> h |
| `capacitorEnergyJ(double capacitanceF, double voltage)` | `double` | F, V -> J |
| `capacitorEnergyJPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | F, V -> J |
| `capacitorEnergyJU(Measured capacitanceF, Measured voltage)` | `Uncertain` | F, V -> J |
| `capacitorFromMark(String text)` | `double` | picofarad |
| `capacitorsParallel(double[] values)` | `double` | farad |
| `capacitorsParallelU(Measured[] values)` | `Uncertain` | farad |
| `capacitorsSeries(double[] values)` | `double` | farad |
| `capacitorsSeriesU(Measured[] values)` | `Uncertain` | farad |
| `currentDivider(double iIn, double rBranch, double rOther)` | `double` | A, ohm, ohm -> A |
| `currentDividerPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | A, ohm, ohm -> A |
| `currentDividerU(Measured iIn, Measured rBranch, Measured rOther)` | `Uncertain` | A, ohm, ohm -> A |
| `dbFromAmplitudeRatio(double ratio)` | `double` | none -> dB |
| `dbFromAmplitudeRatioPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | none -> dB |
| `dbFromAmplitudeRatioU(Measured ratio)` | `Uncertain` | none -> dB |
| `dbFromPowerRatio(double ratio)` | `double` | none -> dB |
| `dbFromPowerRatioPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | none -> dB |
| `dbFromPowerRatioU(Measured ratio)` | `Uncertain` | none -> dB |
| `dbmFromWatt(double watt)` | `double` | W -> dBm |
| `dbmFromWattPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | W -> dBm |
| `dbmFromWattU(Measured watt)` | `Uncertain` | W -> dBm |
| `deltaToWye(double rAb, double rBc, double rCa)` | `double[]` | ohm x3 -> ohm x3 |
| `deltaToWyePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `PropagatedSet` | ohm x3 -> ohm x3 |
| `deltaToWyeU(Measured rAb, Measured rBc, Measured rCa)` | `Uncertain[]` | ohm x3 -> ohm x3 |
| `dividerBestPair(double ratio, ESeries series, double totalMin, double totalMax)` | `PartPair` | ohm |
| `dividerFromESeries(double vIn, double vOut, ESeries series, double totalMin, double totalMax)` | `DividerChoice` | V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source) |
| `eSeriesAbove(double value, ESeries series)` | `double` | any unit of the part (ohm, farad, ...) |
| `eSeriesAbovePropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series)` | `Propagated` | any unit of the part (ohm, farad, ...) |
| `eSeriesAboveU(Measured value, ESeries series)` | `Uncertain` | any unit of the part (ohm, farad, ...) |
| `eSeriesBelow(double value, ESeries series)` | `double` | any unit of the part (ohm, farad, ...) |
| `eSeriesBelowPropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series)` | `Propagated` | any unit of the part (ohm, farad, ...) |
| `eSeriesBelowU(Measured value, ESeries series)` | `Uncertain` | any unit of the part (ohm, farad, ...) |
| `eSeriesValues(ESeries series)` | `int[]` | mantissa times 100 (no unit) |
| `identity(double value)` | `double` |  |
| `impedanceRlcParallel(double frequencyHz, double r, double inductanceH, double capacitanceF)` | `Impedance` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `impedanceRlcParallelPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `PropagatedSet` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `impedanceRlcParallelU(Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF)` | `Uncertain[]` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `impedanceRlcSeries(double frequencyHz, double r, double inductanceH, double capacitanceF)` | `Impedance` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `impedanceRlcSeriesPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `PropagatedSet` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `impedanceRlcSeriesU(Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF)` | `Uncertain[]` | Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase) |
| `inductorEnergyJ(double inductanceH, double current)` | `double` | H, A -> J |
| `inductorEnergyJPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | H, A -> J |
| `inductorEnergyJU(Measured inductanceH, Measured current)` | `Uncertain` | H, A -> J |
| `isESeries(double value, ESeries series)` | `boolean` | any unit |
| `lcResonanceHz(double inductanceH, double capacitanceF)` | `double` | H, F -> Hz |
| `lcResonanceHzPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | H, F -> Hz |
| `lcResonanceHzU(Measured inductanceH, Measured capacitanceF)` | `Uncertain` | H, F -> Hz |
| `ledResistor(double vSupply, double vForward, double currentA)` | `double` | V, V, A -> ohm |
| `ledResistorFromESeries(double vSupply, double vForward, double currentA, long ledsInSeries, ESeries series)` | `LedResistorChoice` | V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio |
| `ledResistorPowerW(double vSupply, double vForward, double currentA)` | `double` | V, V, A -> W |
| `ledResistorPowerWPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, V, A -> W |
| `ledResistorPowerWU(Measured vSupply, Measured vForward, Measured currentA)` | `Uncertain` | V, V, A -> W |
| `ledResistorPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, V, A -> ohm |
| `ledResistorU(Measured vSupply, Measured vForward, Measured currentA)` | `Uncertain` | V, V, A -> ohm |
| `nearestESeries(double value, ESeries series)` | `double` | any unit of the part (ohm, farad, ...) |
| `nearestESeriesPropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series)` | `Propagated` | any unit of the part (ohm, farad, ...) |
| `nearestESeriesU(Measured value, ESeries series)` | `Uncertain` | any unit of the part (ohm, farad, ...) |
| `ohmsLawCurrent(double voltage, double resistance)` | `double` | V, ohm -> A |
| `ohmsLawCurrentPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm -> A |
| `ohmsLawCurrentU(Measured voltage, Measured resistance)` | `Uncertain` | V, ohm -> A |
| `ohmsLawResistance(double voltage, double current)` | `double` | V, A -> ohm |
| `ohmsLawResistancePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, A -> ohm |
| `ohmsLawResistanceU(Measured voltage, Measured current)` | `Uncertain` | V, A -> ohm |
| `ohmsLawVoltage(double current, double resistance)` | `double` | A, ohm -> V |
| `ohmsLawVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | A, ohm -> V |
| `ohmsLawVoltageU(Measured current, Measured resistance)` | `Uncertain` | A, ohm -> V |
| `opampBandwidthHz(double gainBandwidthHz, double noiseGain)` | `double` | Hz, none -> Hz |
| `opampBandwidthHzPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, none -> Hz |
| `opampBandwidthHzU(Measured gainBandwidthHz, Measured noiseGain)` | `Uncertain` | Hz, none -> Hz |
| `opampGainInverting(double rF, double rIn)` | `double` | ohm, ohm -> none |
| `opampGainInvertingPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, ohm -> none |
| `opampGainInvertingU(Measured rF, Measured rIn)` | `Uncertain` | ohm, ohm -> none |
| `opampGainNoninverting(double rF, double rG)` | `double` | ohm, ohm -> none |
| `opampGainNoninvertingPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, ohm -> none |
| `opampGainNoninvertingU(Measured rF, Measured rG)` | `Uncertain` | ohm, ohm -> none |
| `opampOutputDifference(double gain, double vPlus, double vMinus)` | `double` | none, V, V -> V |
| `opampOutputDifferencePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | none, V, V -> V |
| `opampOutputDifferenceU(Measured gain, Measured vPlus, Measured vMinus)` | `Uncertain` | none, V, V -> V |
| `parallel(double[] values)` | `double` | ohm |
| `parallelExact(long[] values)` | `Fraction` | any unit of the integers -> (numerator, denominator) |
| `parallelU(Measured[] values)` | `Uncertain` | ohm |
| `powerFromCurrent(double current, double resistance)` | `double` | A, ohm -> W |
| `powerFromCurrentPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | A, ohm -> W |
| `powerFromCurrentU(Measured current, Measured resistance)` | `Uncertain` | A, ohm -> W |
| `powerFromVoltage(double voltage, double resistance)` | `double` | V, ohm -> W |
| `powerFromVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm -> W |
| `powerFromVoltageU(Measured voltage, Measured resistance)` | `Uncertain` | V, ohm -> W |
| `powerRatioFromDb(double db)` | `double` | dB -> none |
| `powerRatioFromDbPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | dB -> none |
| `powerRatioFromDbU(Measured db)` | `Uncertain` | dB -> none |
| `qualityFactorParallel(double r, double inductanceH, double capacitanceF)` | `double` | ohm, H, F -> number |
| `qualityFactorParallelPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, H, F -> number |
| `qualityFactorParallelU(Measured r, Measured inductanceH, Measured capacitanceF)` | `Uncertain` | ohm, H, F -> number |
| `qualityFactorSeries(double r, double inductanceH, double capacitanceF)` | `double` | ohm, H, F -> number |
| `qualityFactorSeriesPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, H, F -> number |
| `qualityFactorSeriesU(Measured r, Measured inductanceH, Measured capacitanceF)` | `Uncertain` | ohm, H, F -> number |
| `rcChargeVoltage(double vIn, double r, double c, double timeS)` | `double` | V, ohm, F, s -> V |
| `rcChargeVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm, F, s -> V |
| `rcChargeVoltageU(Measured vIn, Measured r, Measured c, Measured timeS)` | `Uncertain` | V, ohm, F, s -> V |
| `rcCutoffHz(double r, double c)` | `double` | ohm, F -> Hz |
| `rcCutoffHzPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, F -> Hz |
| `rcCutoffHzU(Measured r, Measured c)` | `Uncertain` | ohm, F -> Hz |
| `rcDischargeVoltage(double vStart, double r, double c, double timeS)` | `double` | V, ohm, F, s -> V |
| `rcDischargeVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm, F, s -> V |
| `rcDischargeVoltageU(Measured vStart, Measured r, Measured c, Measured timeS)` | `Uncertain` | V, ohm, F, s -> V |
| `rcHighpassGain(double frequencyHz, double r, double c)` | `double` | Hz, ohm, F -> number |
| `rcHighpassGainPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, ohm, F -> number |
| `rcHighpassGainU(Measured frequencyHz, Measured r, Measured c)` | `Uncertain` | Hz, ohm, F -> number |
| `rcHighpassPhaseRad(double frequencyHz, double r, double c)` | `double` | Hz, ohm, F -> rad |
| `rcHighpassPhaseRadPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, ohm, F -> rad |
| `rcHighpassPhaseRadU(Measured frequencyHz, Measured r, Measured c)` | `Uncertain` | Hz, ohm, F -> rad |
| `rcLowpassGain(double frequencyHz, double r, double c)` | `double` | Hz, ohm, F -> number |
| `rcLowpassGainPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, ohm, F -> number |
| `rcLowpassGainU(Measured frequencyHz, Measured r, Measured c)` | `Uncertain` | Hz, ohm, F -> number |
| `rcLowpassPhaseRad(double frequencyHz, double r, double c)` | `double` | Hz, ohm, F -> rad |
| `rcLowpassPhaseRadPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, ohm, F -> rad |
| `rcLowpassPhaseRadU(Measured frequencyHz, Measured r, Measured c)` | `Uncertain` | Hz, ohm, F -> rad |
| `rcPairForCutoff(double frequencyHz, ESeries series, double cMinF, double cMaxF)` | `PartPair` | Hz, series, F, F -> (ohm, F) |
| `rcTimeConstant(double r, double c)` | `double` | ohm, F -> s |
| `rcTimeConstantPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, F -> s |
| `rcTimeConstantU(Measured r, Measured c)` | `Uncertain` | ohm, F -> s |
| `rcTimeToVoltage(double vIn, double r, double c, double vTarget)` | `double` | V, ohm, F, V -> s |
| `rcTimeToVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm, F, V -> s |
| `rcTimeToVoltageU(Measured vIn, Measured r, Measured c, Measured vTarget)` | `Uncertain` | V, ohm, F, V -> s |
| `reactanceCapacitor(double frequencyHz, double capacitanceF)` | `double` | Hz, F -> ohm |
| `reactanceCapacitorPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, F -> ohm |
| `reactanceCapacitorU(Measured frequencyHz, Measured capacitanceF)` | `Uncertain` | Hz, F -> ohm |
| `reactanceInductor(double frequencyHz, double inductanceH)` | `double` | Hz, H -> ohm |
| `reactanceInductorPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | Hz, H -> ohm |
| `reactanceInductorU(Measured frequencyHz, Measured inductanceH)` | `Uncertain` | Hz, H -> ohm |
| `resistorBestPair(double value, ESeries series)` | `ResistorPair` | ohm |
| `resistorColorCode(double value, double tolerancePercent, int bands)` | `Color[]` | ohm, percent |
| `resistorColorCodePropagate(double[] values, double[] stdDevs, double[][] correlation, double tolerancePercent, int bands)` | `ColorCode` | ohm, percent |
| `resistorColorCodeU(Measured value, double tolerancePercent, int bands)` | `ColorCode` | ohm, percent |
| `resistorFromColors(Color[] bands)` | `ResistorColors` | ohm, percent, ppm per kelvin |
| `resistorFromMark(String text)` | `double` | ohm |
| `rlCutoffHz(double r, double inductanceH)` | `double` | ohm, H -> Hz |
| `rlCutoffHzPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, H -> Hz |
| `rlCutoffHzU(Measured r, Measured inductanceH)` | `Uncertain` | ohm, H -> Hz |
| `rlTimeConstant(double inductanceH, double r)` | `double` | H, ohm -> s |
| `rlTimeConstantPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | H, ohm -> s |
| `rlTimeConstantU(Measured inductanceH, Measured r)` | `Uncertain` | H, ohm -> s |
| `series(double[] values)` | `double` | ohm |
| `seriesTolerancePercent(ESeries series)` | `double` | percent |
| `seriesU(Measured[] values)` | `Uncertain` | ohm |
| `timer555Astable(double ra, double rb, double c)` | `Astable555` | ohm, ohm, F -> s (high, low, period), Hz, duty |
| `timer555AstablePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `PropagatedSet` | ohm, ohm, F -> s (high, low, period), Hz, duty |
| `timer555AstableU(Measured ra, Measured rb, Measured c)` | `Uncertain[]` | ohm, ohm, F -> s (high, low, period), Hz, duty |
| `timer555Monostable(double r, double c)` | `double` | ohm, F -> s |
| `timer555MonostablePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm, F -> s |
| `timer555MonostableU(Measured r, Measured c)` | `Uncertain` | ohm, F -> s |
| `timer555Parts(double frequencyHz, double duty, ESeries series, double c)` | `PartPair` | Hz, none, series, F -> ohm, ohm |
| `tolerance(double value, double percent)` | `Measured` | value in any unit; percent in percent |
| `voltageDivider(double vIn, double rTop, double rBottom)` | `double` | V, ohm, ohm -> V |
| `voltageDividerLoaded(double vIn, double rTop, double rBottom, double rLoad)` | `double` | V, ohm, ohm, ohm -> V |
| `voltageDividerLoadedPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm, ohm, ohm -> V |
| `voltageDividerLoadedU(Measured vIn, Measured rTop, Measured rBottom, Measured rLoad)` | `Uncertain` | V, ohm, ohm, ohm -> V |
| `voltageDividerPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm, ohm -> V |
| `voltageDividerU(Measured vIn, Measured rTop, Measured rBottom)` | `Uncertain` | V, ohm, ohm -> V |
| `wattFromDbm(double dbm)` | `double` | dBm -> W |
| `wattFromDbmPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | dBm -> W |
| `wattFromDbmU(Measured dbm)` | `Uncertain` | dBm -> W |
| `wheatstoneUnknown(double r1, double r2, double r3)` | `double` | ohm x3 -> ohm |
| `wheatstoneUnknownPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | ohm x3 -> ohm |
| `wheatstoneUnknownU(Measured r1, Measured r2, Measured r3)` | `Uncertain` | ohm x3 -> ohm |
| `wheatstoneVoltage(double vIn, double r1, double r2, double r3, double r4)` | `double` | V, ohm x4 -> V |
| `wheatstoneVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | V, ohm x4 -> V |
| `wheatstoneVoltageU(Measured vIn, Measured r1, Measured r2, Measured r3, Measured r4)` | `Uncertain` | V, ohm x4 -> V |
| `wireResistance(double lengthM, double areaM2, double resistivityOhmM)` | `double` | m, m^2, ohm m -> ohm |
| `wireResistancePropagate(double[] values, double[] stdDevs, double[][] correlation)` | `Propagated` | m, m^2, ohm m -> ohm |
| `wireResistanceU(Measured lengthM, Measured areaM2, Measured resistivityOhmM)` | `Uncertain` | m, m^2, ohm m -> ohm |
| `wireVoltageDrop(double currentA, double lengthM, double areaMm2, double resistivityOhmM, double vSupply, int circuit)` | `WireVoltageDrop` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W |
| `wireVoltageDropU(Measured currentA, Measured lengthM, Measured areaMm2, Measured resistivityOhmM, Measured vSupply, int circuit)` | `Uncertain` | A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W |
| `wyeToDelta(double rA, double rB, double rC)` | `double[]` | ohm x3 -> ohm x3 |
| `wyeToDeltaPropagate(double[] values, double[] stdDevs, double[][] correlation)` | `PropagatedSet` | ohm x3 -> ohm x3 |
| `wyeToDeltaU(Measured rA, Measured rB, Measured rC)` | `Uncertain[]` | ohm x3 -> ohm x3 |
<!-- functions:end -->

## Functions with no Java method

None. Every function of the C header has a Java method. No function takes a callback, so the package has no functional interface. No function has an `f32` form, so there is no `float` overload.

## Release notes

- 0.1.0: first version. One method for each function of the C library, records for the structure results, `CircuitsException` with kind, argument and reason, and a loader for the C library.

More: https://github.com/ricemath/ricemath-circuits/tree/main/java

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->

## Number types

The C names ending in `_f32`, `_ratio` and `_i64` have no wrapper here: the forms of this language come with its own task.
