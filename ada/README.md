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
