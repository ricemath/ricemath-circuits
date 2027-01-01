--  Everyday electronics formulas on Long_Float.
--  An input that breaks a rule raises Circuits_Error. The message is
--  "invalid: `<argument>` <rule>": the kind, then the argument name.

with Interfaces;

package Ricemath_Circuits is

   Circuits_Error : exception;

   --  Smallest relative step that the library trusts when it compares reals.
   Relative_Step : constant Long_Float := Long_Float'Model_Epsilon;

   type Real_Array is array (Positive range <>) of Long_Float;
   type Triple is array (1 .. 3) of Long_Float;

   --  E series, colours, marks, exact fractions and uncertain numbers.
   type Series_Kind is (E3, E6, E12, E24, E48, E96, E192);

   type Color is
     (Black, Brown, Red, Orange, Yellow, Green, Blue, Violet, Grey, White, Gold, Silver,
      No_Band);
   type Color_Array is array (Positive range <>) of Color;

   type Resistor_Colors is record
      Value             : Long_Float;
      Tolerance_Percent : Long_Float;
      Has_Temp_Coeff    : Boolean;
      Temp_Coeff_Ppm    : Long_Float;
   end record;

   type Pair_Kind is (Single_Part, Series_Parts, Parallel_Parts);

   type Resistor_Pair is record
      Kind   : Pair_Kind;
      First  : Long_Float;
      Second : Long_Float;
      Value  : Long_Float;
   end record;

   type Real_Pair is array (1 .. 2) of Long_Float;

   type Count_Array is array (Positive range <>) of Interfaces.Unsigned_64;

   type Fraction is record
      Numerator   : Interfaces.Unsigned_64;
      Denominator : Interfaces.Unsigned_64;
   end record;

   --  A value and its standard deviation (spec/uncertainty.md section 1). Std_Dev 0 is exact.
   type Measured is record
      Value   : Long_Float;
      Std_Dev : Long_Float;
   end record;

   type Warning_Kind is (No_Warning, Near_Limit, Outside_Calibration);

   type Uncertain is record
      Value   : Long_Float;
      Std_Dev : Long_Float;
      Warning : Warning_Kind;
   end record;

   --  The result of a Propagate form with one output: the gradient has one entry for each input.
   type Propagated (Count : Natural) is record
      Output   : Uncertain;
      Gradient : Real_Array (1 .. Count);
   end record;

   function Measure (Value, Std_Dev : Long_Float) return Measured;
   function Exact (Value : Long_Float) return Measured;
   function Tolerance (Value, Percent : Long_Float) return Measured;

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

   --  E series and standard parts
   function E_Series_Values (Kind : Series_Kind) return Real_Array;
   function E_Series_Below (Value : Long_Float; Kind : Series_Kind) return Long_Float;
   function E_Series_Above (Value : Long_Float; Kind : Series_Kind) return Long_Float;
   function Nearest_E_Series (Value : Long_Float; Kind : Series_Kind) return Long_Float;
   function Is_E_Series (Value : Long_Float; Kind : Series_Kind) return Boolean;
   function Series_Tolerance_Percent (Kind : Series_Kind) return Long_Float;
   function Divider_Best_Pair
     (Ratio : Long_Float; Kind : Series_Kind; Total_Min, Total_Max : Long_Float)
      return Real_Pair;
   function Resistor_Best_Pair (Value : Long_Float; Kind : Series_Kind) return Resistor_Pair;
   function Rc_Pair_For_Cutoff
     (Frequency_Hz : Long_Float; Kind : Series_Kind; C_Min_F, C_Max_F : Long_Float)
      return Real_Pair;
   function Timer_555_Parts
     (Frequency_Hz, Duty : Long_Float; Kind : Series_Kind; C : Long_Float) return Real_Pair;

   --  Colour codes and marks
   function Resistor_From_Colors (Bands : Color_Array) return Resistor_Colors;
   function Resistor_Color_Code
     (Value, Tolerance_Percent : Long_Float; Bands : Positive) return Color_Array;
   function Resistor_From_Mark (Text : String) return Long_Float;
   function Capacitor_From_Mark (Text : String) return Long_Float;

   --  Exact parallel value of whole numbers, as numerator over denominator
   function Parallel_Exact (Values : Count_Array) return Fraction;

   --  Uncertain forms of the E series functions
   function E_Series_Below_U (Value : Measured; Kind : Series_Kind) return Uncertain;
   function E_Series_Above_U (Value : Measured; Kind : Series_Kind) return Uncertain;
   function Nearest_E_Series_U (Value : Measured; Kind : Series_Kind) return Uncertain;
   function E_Series_Below_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated;
   function E_Series_Above_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated;
   function Nearest_E_Series_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated;
   function Resistor_Color_Code_U
     (Value : Measured; Tolerance_Percent : Long_Float; Bands : Positive) return Uncertain;
   function Resistor_Color_Code_Propagate
     (Values, Std_Devs : Real_Array; Tolerance_Percent : Long_Float; Bands : Positive)
      return Propagated;

   --  Whole circuit results, in the same order as the C interface.
   type Led_Choice is record
      Exact_Ohm, Resistor_Ohm, Real_Current_A : Long_Float;
      Resistor_Power_W, Led_Power_W, Supply_Power_W, Efficiency : Long_Float;
   end record;
   type Divider_Choice is record
      R_Top, R_Bottom, Real_V_Out, Error_Percent : Long_Float;
      Current_A, Power_Top_W, Power_Bottom_W, Source_Resistance_Ohm : Long_Float;
   end record;
   type Wire_Circuit is (Two_Wire, Three_Phase);
   type Wire_Drop is array (1 .. 5) of Long_Float;
   type Wire_Uncertain is array (1 .. 5) of Uncertain;

   function Identity (Value : Long_Float) return Long_Float;
   function Led_Resistor_From_E_Series
     (V_Supply, V_Forward, Current_A : Long_Float; Leds_In_Series : Natural;
      Kind : Series_Kind) return Led_Choice;
   function Divider_From_E_Series
     (V_In, V_Out : Long_Float; Kind : Series_Kind; Total_Min, Total_Max : Long_Float)
      return Divider_Choice;
   function Wire_Voltage_Drop
     (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply : Long_Float;
      Circuit : Wire_Circuit) return Wire_Drop;
   function Wire_Voltage_Drop_U
     (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply : Measured;
      Circuit : Wire_Circuit) return Wire_Uncertain;

end Ricemath_Circuits;
