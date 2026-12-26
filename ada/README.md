# ricemath_circuits (Ada)

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-circuits/blob/main/docs/pages/under-construction.md#vb)

## What the library does

This library does everyday electronics sums in Ada 2022: Ohm's law, series and parallel parts,
dividers, bridges, reactance and impedance, RC and RL circuits, resonance, LED resistors,
555 timers, op-amp gain, decibels, converter codes, battery life and wire gauges.
All reals are `Long_Float`. The library needs no other package and does not allocate memory.

## Install

Copy the `ada/` folder into your project, or add it with Alire (`alr with ricemath_circuits`).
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

## Release notes

Version 0.1.0: the first release. It has the functions above on `Long_Float`. The functions
below are not in this release.

## Functions that this library does not have

Each public function of the Rust crate is in this library, except the functions below.
Each of them takes a series, a text, a colour list or an uncertainty type, and the Ada
library has no such type yet.

- `capacitor_from_mark`: takes a text mark.
- `divider_best_pair`: takes a series type.
- `e_series_above`: takes a series type.
- `e_series_below`: takes a series type.
- `e_series_values`: takes a series type and returns a list of the series.
- `is_e_series`: takes a series type.
- `divider_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `led_resistor_from_e_series`: It gives a record of several results; the single functions that it joins are in this language.
- `nearest_e_series`: takes a series type.
- `parallel_exact`: takes exact integer fractions.
- `rc_pair_for_cutoff`: takes a series type.
- `resistor_best_pair`: takes a series type.
- `resistor_color_code`: takes a colour list.
- `resistor_from_colors`: takes a colour list.
- `resistor_from_mark`: takes a text mark.
- `series_tolerance_percent`: takes a series type.
- `timer_555_parts`: takes a series type.
- `tolerance`: takes an uncertainty type.
- `wire_voltage_drop`: It gives a record of several results; the single functions that it joins are in this language.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
