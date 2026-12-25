# ricemath_circuits (Ada)

Native Ada 2022 port of the ricemath circuits library. All reals are `Long_Float`.
An input that breaks a rule raises `Ricemath_Circuits.Circuits_Error`; the message is
"invalid: `<argument>` <rule>".

```ada
with Ada.Text_IO;
with Ricemath_Circuits;
procedure Demo is
begin
   Ada.Text_IO.Put_Line (Ricemath_Circuits.Voltage_Divider (10.0, 1000.0, 1000.0)'Image);
end Demo;
```

Build: `gprbuild -P ricemath_circuits.gpr` in this folder, or `alr build`.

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
