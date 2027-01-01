# ricemath_circuits (Ada)

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

## What the library does

This library does everyday electronics sums in Ada 2022: Ohm's law, series and parallel parts,
dividers, bridges, reactance and impedance, RC and RL circuits, resonance, LED resistors,
555 timers, op-amp gain, decibels, converter codes, battery life and wire gauges.
All reals are `Long_Float`. The library needs no other package and does not allocate memory.

## Install

Copy the `ada/` folder into your project, or, after the first release, add it with Alire (`alr with ricemath_circuits`).
To build it by hand, run `gprbuild -P ricemath_circuits.gpr` in this folder.
In your own project file, write `with "ricemath_circuits.gpr";`.

## Example

```ada
with Ada.Exceptions;
with Ada.Text_IO;
with Ricemath_Circuits;
procedure Demo is
   package Real_IO is new Ada.Text_IO.Float_IO (Long_Float);
begin
   Real_IO.Put (Ricemath_Circuits.Voltage_Divider (10.0, 1000.0, 1000.0),
                Fore => 1, Aft => 3, Exp => 0);
   Ada.Text_IO.New_Line;
   begin
      Ada.Text_IO.Put_Line (Ricemath_Circuits.Ohms_Law_Current (5.0, 0.0)'Image);
   exception
      when E : Ricemath_Circuits.Circuits_Error =>
         Ada.Text_IO.Put_Line (Ada.Exceptions.Exception_Message (E));
   end;
end Demo;
```

Output:

```text
5.000
invalid: `resistance` must be above 0
```

## Errors

A value that breaks a rule raises `Ricemath_Circuits.Circuits_Error`. Read the message with
`Ada.Exceptions.Exception_Message`. It has the form "invalid: `<argument>` <rule>": the kind of
error, then the name of the argument, then the rule that the value broke. A value that is not a
finite number is refused for every argument. Check the argument name, then the rule.

## Functions

Units: ohm, volt, ampere, watt, farad, henry, hertz, second, radian, decibel. Each function takes
`Long_Float` values in these units and returns a `Long_Float` in the unit named, unless the line
says otherwise. An argument must be finite; an argument that must be above 0 or not below 0 is
named in the error.

Ohm's law and power:
- `Ohms_Law_Voltage (Current, Resistance)`: current (A) times resistance (ohm, not below 0); result in volt.
- `Ohms_Law_Current (Voltage, Resistance)`: volt over resistance (ohm, above 0); result in ampere.
- `Ohms_Law_Resistance (Voltage, Current)`: volt over current (A, above 0); result in ohm.
- `Power_From_Voltage (Voltage, Resistance)`: volt squared over ohm (above 0); result in watt.
- `Power_From_Current (Current, Resistance)`: ampere squared times ohm; result in watt.

Networks:
- `Series (Values)`: sum of resistances (ohm) in a `Real_Array`; result in ohm.
- `Parallel (Values)`: one over the sum of the reciprocals of resistances (ohm, above 0); result in ohm.
- `Capacitors_Series (Values)`: capacitances (F, above 0) in series; result in farad.
- `Capacitors_Parallel (Values)`: capacitances (F) in parallel; result in farad.
- `Voltage_Divider (V_In, R_Top, R_Bottom)`: input volt and two resistances (ohm); the volt across `R_Bottom`.
- `Voltage_Divider_Loaded (V_In, R_Top, R_Bottom, R_Load)`: the same with a load (ohm) across `R_Bottom`; result in volt.
- `Current_Divider (I_In, R_Branch, R_Other)`: input ampere and two resistances (ohm); the ampere in `R_Branch`.
- `Wheatstone_Voltage (V_In, R1, R2, R3, R4)`: supply volt and four resistances (ohm); the bridge voltage in volt, 0 when balanced.
- `Wheatstone_Unknown (R1, R2, R3)`: three resistances (ohm) of a balanced bridge; the unknown resistance in ohm.
- `Delta_To_Wye (R_Ab, R_Bc, R_Ca)`: three delta resistances (ohm); a `Triple` of the three wye resistances in ohm.
- `Wye_To_Delta (R_A, R_B, R_C)`: three wye resistances (ohm); a `Triple` of the three delta resistances in ohm.

Reactance and impedance:
- `Reactance_Capacitor (Frequency_Hz, Capacitance_F)`: hertz and farad; result in ohm.
- `Reactance_Inductor (Frequency_Hz, Inductance_H)`: hertz and henry; result in ohm.
- `Impedance_Rlc_Series (Frequency_Hz, R, Inductance_H, Capacitance_F)`: hertz, ohm, henry, farad; an `Impedance` record with `Real`, `Imag`, `Magnitude` (ohm) and `Phase_Rad` (radian).
- `Impedance_Rlc_Parallel (Frequency_Hz, R, Inductance_H, Capacitance_F)`: the same inputs for the parallel circuit; the same record.

Time constants and filters:
- `Rc_Time_Constant (R, C)`: ohm and farad; result in second.
- `Rl_Time_Constant (Inductance_H, R)`: henry and ohm; result in second.
- `Rc_Charge_Voltage (V_In, R, C, Time_S)`: supply volt, ohm, farad, second; the capacitor volt after that time.
- `Rc_Discharge_Voltage (V_Start, R, C, Time_S)`: start volt, ohm, farad, second; the capacitor volt after that time.
- `Rc_Time_To_Voltage (V_In, R, C, V_Target)`: volt, ohm, farad, target volt (below `V_In` in size); the charge time in second.
- `Rc_Cutoff_Hz (R, C)`: ohm and farad; the cutoff in hertz.
- `Rl_Cutoff_Hz (R, Inductance_H)`: ohm and henry; the cutoff in hertz.
- `Rc_Lowpass_Gain (Frequency_Hz, R, C)`: hertz, ohm, farad; the gain as a plain ratio.
- `Rc_Highpass_Gain (Frequency_Hz, R, C)`: the same inputs; the gain as a plain ratio.
- `Rc_Lowpass_Phase_Rad (Frequency_Hz, R, C)`: the same inputs; the phase in radian, 0 to -pi/2.
- `Rc_Highpass_Phase_Rad (Frequency_Hz, R, C)`: the same inputs; the phase in radian, pi/2 to 0.

Resonance and energy:
- `Lc_Resonance_Hz (Inductance_H, Capacitance_F)`: henry and farad; the resonance in hertz.
- `Quality_Factor_Series (R, Inductance_H, Capacitance_F)`: ohm, henry, farad; the Q as a plain ratio.
- `Quality_Factor_Parallel (R, Inductance_H, Capacitance_F)`: the same inputs; the Q as a plain ratio.
- `Bandwidth_Hz (Center_Hz, Q)`: centre hertz and Q (above 0); the bandwidth in hertz.
- `Capacitor_Energy_J (Capacitance_F, Voltage)`: farad and volt; the stored energy in joule.
- `Inductor_Energy_J (Inductance_H, Current)`: henry and ampere; the stored energy in joule.

LED, timer, op-amp:
- `Led_Resistor (V_Supply, V_Forward, Current_A)`: supply volt (above `V_Forward`), LED volt, ampere (above 0); the resistor in ohm.
- `Led_Resistor_Power_W (V_Supply, V_Forward, Current_A)`: the same inputs; the heat in that resistor in watt.
- `Timer_555_Astable (Ra, Rb, C)`: ohm, ohm, farad; an `Astable_555` record with `Time_High_S`, `Time_Low_S`, `Period_S` (second), `Frequency_Hz` (hertz) and `Duty` (ratio).
- `Timer_555_Monostable (R, C)`: ohm and farad; the pulse length in second.
- `Opamp_Gain_Inverting (R_F, R_In)`: ohm and ohm; the gain as a plain ratio, negative.
- `Opamp_Gain_Noninverting (R_F, R_G)`: ohm and ohm; the gain as a plain ratio, 1 or more.
- `Opamp_Output_Difference (Gain, V_Plus, V_Minus)`: gain and two volt; gain times the difference, in volt, not limited by the supply.
- `Opamp_Bandwidth_Hz (Gain_Bandwidth_Hz, Noise_Gain)`: hertz and a plain ratio; the bandwidth in hertz.

Decibel, converter, battery, wire:
- `Db_From_Power_Ratio (Ratio)`: a power ratio above 0; the result in decibel.
- `Db_From_Amplitude_Ratio (Ratio)`: an amplitude ratio above 0; the result in decibel.
- `Power_Ratio_From_Db (Db)`: decibel; the power ratio.
- `Amplitude_Ratio_From_Db (Db)`: decibel; the amplitude ratio.
- `Dbm_From_Watt (Watt)`: watt above 0; the result in dBm (0 dBm is 1 mW).
- `Watt_From_Dbm (Dbm)`: dBm; the result in watt.
- `Adc_Code (V_In, V_Ref, Bits)`: volt from 0 to `V_Ref`, reference volt, 1 to 24 bits; the converter code as a `Natural`.
- `Adc_Voltage (Code, V_Ref, Bits)`: a code, reference volt, 1 to 24 bits; the lower edge of the code in volt.
- `Battery_Life_H (Capacity_Ah, Current_A)`: ampere-hour and ampere (above 0); the ideal life in hour.
- `Awg_Diameter_Mm (Gauge)`: a whole gauge from -3 (4/0) to 60; the diameter in millimetre.
- `Awg_Area_Mm2 (Gauge)`: a whole gauge from -3 to 60; the area in square millimetre.
- `Awg_From_Diameter_Mm (Diameter_Mm)`: millimetre; the gauge as a fraction.
- `Wire_Resistance (Length_M, Area_M2, Resistivity_Ohm_M)`: metre, square metre, ohm metre; the resistance in ohm.

E series and standard parts (`Series_Kind` is `E3`, `E6`, `E12`, `E24`, `E48`, `E96` or `E192`; values are from 1e-12 to 1e15 in any unit):
- `E_Series_Values (Kind)`: a series; a `Real_Array` of its digits, the mantissa times 100 (470 is 4.7).
- `E_Series_Below (Value, Kind)`: a value; the largest standard value at or below it.
- `E_Series_Above (Value, Kind)`: a value; the smallest standard value at or above it.
- `Nearest_E_Series (Value, Kind)`: a value; the closest standard value by ratio.
- `Is_E_Series (Value, Kind)`: a value; `True` when it is a standard value of the series.
- `Series_Tolerance_Percent (Kind)`: a series; its tolerance in percent. `E3` has no value and raises `Circuits_Error` with the kind "no value".
- `Divider_Best_Pair (Ratio, Kind, Total_Min, Total_Max)`: the ratio of `R_Bottom` to the total (above 0, below 1), a series and a range for the total in ohm; a `Real_Pair` with the top and bottom resistance in ohm.
- `Resistor_Best_Pair (Value, Kind)`: a resistance in ohm and a series; a `Resistor_Pair` with `Kind` (`Single_Part`, `Series_Parts` or `Parallel_Parts`), `First`, `Second` and `Value` in ohm.
- `Rc_Pair_For_Cutoff (Frequency_Hz, Kind, C_Min_F, C_Max_F)`: hertz, a series and a range of capacitance in farad; a `Real_Pair` with the resistor in ohm and the capacitor in farad.
- `Timer_555_Parts (Frequency_Hz, Duty, Kind, C)`: hertz, duty (above 1/2, below 1), a series and a capacitor in farad; a `Real_Pair` with `Ra` and `Rb` in ohm.

Colour codes and marks (`Color` is `Black`, `Brown`, `Red`, `Orange`, `Yellow`, `Green`, `Blue`, `Violet`, `Grey`, `White`, `Gold`, `Silver` or `No_Band`):
- `Resistor_From_Colors (Bands)`: a `Color_Array` of 3 to 6 colours; a `Resistor_Colors` record with `Value` (ohm), `Tolerance_Percent`, `Has_Temp_Coeff` and `Temp_Coeff_Ppm`.
- `Resistor_Color_Code (Value, Tolerance_Percent, Bands)`: ohm from 0.1 to 1e12, a tolerance in percent and 3, 4 or 5 bands; the `Color_Array` of that length.
- `Resistor_From_Mark (Text)`: a mark such as `4K7` or `472`; the resistance in ohm.
- `Capacitor_From_Mark (Text)`: a mark such as `4n7` or `473`; the capacitance in farad (pico code: 473 is 47000 pF).

Exact numbers:
- `Parallel_Exact (Values)`: a `Count_Array` of whole numbers above 0; a `Fraction` with `Numerator` and `Denominator` of the parallel value in lowest terms, in the unit of the numbers.

Measured and uncertain numbers (`Measured` has `Value` and `Std_Dev`, `Std_Dev` 0 is exact; `Uncertain` adds `Warning`, one of `No_Warning`, `Near_Limit`, `Outside_Calibration`):
- `Measure (Value, Std_Dev)`: a value and a standard deviation (not below 0); a `Measured`.
- `Exact (Value)`: a value; a `Measured` with `Std_Dev` 0.
- `Tolerance (Value, Percent)`: a part value and its tolerance in percent; a `Measured` whose `Std_Dev` is the half-width over the square root of 3 (rectangular distribution).
- `E_Series_Below_U (Value, Kind)`: a `Measured` value and a series; an `Uncertain` result with `Std_Dev` 0, a `Near_Limit` warning near a limit, and `Circuits_Error` ("unavailable") when the result steps within 2 standard deviations.
- `E_Series_Above_U (Value, Kind)`: a `Measured` value and a series; the same rules, for the next standard value above.
- `Nearest_E_Series_U (Value, Kind)`: a `Measured` value and a series; the same rules, for the nearest standard value.
- `E_Series_Below_Propagate (Values, Std_Devs, Kind)`: one value and one standard deviation in `Real_Array`s and a series; a `Propagated` record with `Output` and `Gradient` (0).
- `E_Series_Above_Propagate (Values, Std_Devs, Kind)`: the same inputs; the same record, with the next standard value.
- `Nearest_E_Series_Propagate (Values, Std_Devs, Kind)`: the same inputs; the same record, with the nearest standard value.
- `Resistor_Color_Code_U (Value, Tolerance_Percent, Bands)`: a `Measured` resistance, a tolerance and bands; an `Uncertain` result, and `Circuits_Error` ("unavailable") when the colours change within 2 standard deviations.
- `Resistor_Color_Code_Propagate (Values, Std_Devs, Tolerance_Percent, Bands)`: one value and one standard deviation, a tolerance and bands; a `Propagated` record.

## Release notes

Version 0.1.0: the first release. It has the functions above on `Long_Float`.

## Whole circuit results

The following functions return a whole circuit result.

<<<<<<< HEAD
- `divider_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `led_resistor_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `wire_voltage_drop`: It gives a record of several results; the single functions that it joins are in this language.
- `db_from_power_ratio_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
- `lc_resonance_hz_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
- `led_resistor_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
- `ohms_law_voltage_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
- `rc_cutoff_hz_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
- `voltage_divider_batch`: It writes into a buffer of the caller for a table; Ada code calls the single function in a loop.
=======
- `Identity (Value)`: any value; returns it unchanged.
- `Divider_From_E_Series (V_In, V_Out, Kind, Total_Min, Total_Max)`: supply and wanted volt, series and total ohm limits; a `Divider_Choice` with top and bottom ohm, output volt, error percent, ampere, top and bottom watt and source ohm.
- `Led_Resistor_From_E_Series (V_Supply, V_Forward, Current_A, Leds_In_Series, Kind)`: supply and LED volt, wanted ampere, LED count and series; a `Led_Choice` with ideal and selected ohm, ampere, resistor, LED and supply watt and efficiency ratio.
- `Wire_Voltage_Drop (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply, Circuit)`: ampere, one-way metre, square millimetre, ohm metre, volt and `Two_Wire` or `Three_Phase`; a `Wire_Drop` of conductor ohm, drop volt, drop percent, load volt and loss watt.
- `Wire_Voltage_Drop_U (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply, Circuit)`: the same inputs as measured values; five `Uncertain` results in the same order with independent input errors.
>>>>>>> 1a08ef70ef8857bb5d3aa5fb65f9bd9c8b2af665

The `_u` and `_propagate` forms exist for the E series functions and `Resistor_Color_Code` and `Wire_Voltage_Drop` (`_u`) only.
The other functions have no `_u` or `_propagate` form in Ada yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
