--  Everyday electronics formulas on Long_Float.
--  An input that breaks a rule raises Circuits_Error. The message is
--  "invalid: `<argument>` <rule>": the kind, then the argument name.

package Ricemath_Circuits is

   Circuits_Error : exception;

   --  Smallest relative step that the library trusts when it compares reals.
   Tolerance : constant Long_Float := Long_Float'Model_Epsilon;

   type Real_Array is array (Positive range <>) of Long_Float;
   type Triple is array (1 .. 3) of Long_Float;

   type Impedance is record
      Real      : Long_Float;
      Imag      : Long_Float;
      Magnitude : Long_Float;
      Phase_Rad : Long_Float;
   end record;

   type Astable_555 is record
      Time_High_S  : Long_Float;
      Time_Low_S   : Long_Float;
      Period_S     : Long_Float;
      Frequency_Hz : Long_Float;
      Duty         : Long_Float;
   end record;

   --  Ohm's law and power
   function Ohms_Law_Voltage (Current, Resistance : Long_Float) return Long_Float;
   function Ohms_Law_Current (Voltage, Resistance : Long_Float) return Long_Float;
   function Ohms_Law_Resistance (Voltage, Current : Long_Float) return Long_Float;
   function Power_From_Voltage (Voltage, Resistance : Long_Float) return Long_Float;
   function Power_From_Current (Current, Resistance : Long_Float) return Long_Float;

   --  Series and parallel parts
   function Series (Values : Real_Array) return Long_Float;
   function Parallel (Values : Real_Array) return Long_Float;
   function Capacitors_Series (Values : Real_Array) return Long_Float;
   function Capacitors_Parallel (Values : Real_Array) return Long_Float;

   --  Dividers, bridge, delta and wye
   function Voltage_Divider (V_In, R_Top, R_Bottom : Long_Float) return Long_Float;
   function Current_Divider (I_In, R_Branch, R_Other : Long_Float) return Long_Float;
   function Voltage_Divider_Loaded
     (V_In, R_Top, R_Bottom, R_Load : Long_Float) return Long_Float;
   function Wheatstone_Voltage (V_In, R1, R2, R3, R4 : Long_Float) return Long_Float;
   function Wheatstone_Unknown (R1, R2, R3 : Long_Float) return Long_Float;
   function Delta_To_Wye (R_Ab, R_Bc, R_Ca : Long_Float) return Triple;
   function Wye_To_Delta (R_A, R_B, R_C : Long_Float) return Triple;

   --  Reactance and impedance
   function Reactance_Capacitor (Frequency_Hz, Capacitance_F : Long_Float) return Long_Float;
   function Reactance_Inductor (Frequency_Hz, Inductance_H : Long_Float) return Long_Float;
   function Impedance_Rlc_Series
     (Frequency_Hz, R, Inductance_H, Capacitance_F : Long_Float) return Impedance;
   function Impedance_Rlc_Parallel
     (Frequency_Hz, R, Inductance_H, Capacitance_F : Long_Float) return Impedance;

   --  Time constants and filters
   function Rc_Time_Constant (R, C : Long_Float) return Long_Float;
   function Rl_Time_Constant (Inductance_H, R : Long_Float) return Long_Float;
   function Rc_Charge_Voltage (V_In, R, C, Time_S : Long_Float) return Long_Float;
   function Rc_Discharge_Voltage (V_Start, R, C, Time_S : Long_Float) return Long_Float;
   function Rc_Time_To_Voltage (V_In, R, C, V_Target : Long_Float) return Long_Float;
   function Rc_Cutoff_Hz (R, C : Long_Float) return Long_Float;
   function Rl_Cutoff_Hz (R, Inductance_H : Long_Float) return Long_Float;
   function Rc_Lowpass_Gain (Frequency_Hz, R, C : Long_Float) return Long_Float;
   function Rc_Highpass_Gain (Frequency_Hz, R, C : Long_Float) return Long_Float;
   function Rc_Lowpass_Phase_Rad (Frequency_Hz, R, C : Long_Float) return Long_Float;
   function Rc_Highpass_Phase_Rad (Frequency_Hz, R, C : Long_Float) return Long_Float;

   --  Resonance and energy
   function Lc_Resonance_Hz (Inductance_H, Capacitance_F : Long_Float) return Long_Float;
   function Quality_Factor_Series (R, Inductance_H, Capacitance_F : Long_Float) return Long_Float;
   function Quality_Factor_Parallel
     (R, Inductance_H, Capacitance_F : Long_Float) return Long_Float;
   function Bandwidth_Hz (Center_Hz, Q : Long_Float) return Long_Float;
   function Capacitor_Energy_J (Capacitance_F, Voltage : Long_Float) return Long_Float;
   function Inductor_Energy_J (Inductance_H, Current : Long_Float) return Long_Float;

   --  LED and 555 timer
   function Led_Resistor (V_Supply, V_Forward, Current_A : Long_Float) return Long_Float;
   function Led_Resistor_Power_W (V_Supply, V_Forward, Current_A : Long_Float) return Long_Float;
   function Timer_555_Astable (Ra, Rb, C : Long_Float) return Astable_555;
   function Timer_555_Monostable (R, C : Long_Float) return Long_Float;

   --  Operational amplifier
   function Opamp_Gain_Inverting (R_F, R_In : Long_Float) return Long_Float;
   function Opamp_Gain_Noninverting (R_F, R_G : Long_Float) return Long_Float;
   function Opamp_Output_Difference (Gain, V_Plus, V_Minus : Long_Float) return Long_Float;
   function Opamp_Bandwidth_Hz (Gain_Bandwidth_Hz, Noise_Gain : Long_Float) return Long_Float;

   --  Decibel
   function Db_From_Power_Ratio (Ratio : Long_Float) return Long_Float;
   function Db_From_Amplitude_Ratio (Ratio : Long_Float) return Long_Float;
   function Power_Ratio_From_Db (Db : Long_Float) return Long_Float;
   function Amplitude_Ratio_From_Db (Db : Long_Float) return Long_Float;
   function Dbm_From_Watt (Watt : Long_Float) return Long_Float;
   function Watt_From_Dbm (Dbm : Long_Float) return Long_Float;

   --  Converter and battery
   function Adc_Code (V_In, V_Ref : Long_Float; Bits : Natural) return Natural;
   function Adc_Voltage (Code : Natural; V_Ref : Long_Float; Bits : Natural) return Long_Float;
   function Battery_Life_H (Capacity_Ah, Current_A : Long_Float) return Long_Float;

   --  Wire
   function Awg_Diameter_Mm (Gauge : Integer) return Long_Float;
   function Awg_Area_Mm2 (Gauge : Integer) return Long_Float;
   function Awg_From_Diameter_Mm (Diameter_Mm : Long_Float) return Long_Float;
   function Wire_Resistance
     (Length_M, Area_M2, Resistivity_Ohm_M : Long_Float) return Long_Float;

end Ricemath_Circuits;
