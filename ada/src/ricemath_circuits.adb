with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;

package body Ricemath_Circuits is

   subtype Real is Long_Float;

   package Fn renames Ada.Numerics.Long_Elementary_Functions;

   Tau : constant Real := 2.0 * Ada.Numerics.Pi;

   type Limit is (Free, Not_Negative, Positive_Only);

   --  One failure path: the kind, then the argument name, then the rule.
   procedure Fail (Name : String; Rule : String) with No_Return is
   begin
      raise Circuits_Error with "invalid: `" & Name & "` " & Rule;
   end Fail;

   function Is_Finite (X : Real) return Boolean is
     (X'Valid and then abs X <= Real'Last);

   procedure Check (Name : String; X : Real; Bound : Limit) is
   begin
      if not Is_Finite (X) then
         Fail (Name, "must be finite");
      end if;
      case Bound is
         when Free => null;
         when Not_Negative =>
            if X < 0.0 then
               Fail (Name, "must not be negative");
            end if;
         when Positive_Only =>
            if X <= 0.0 then
               Fail (Name, "must be above 0");
            end if;
      end case;
   end Check;

   function Ok (X : Real) return Real is
   begin
      if not Is_Finite (X) then
         Fail ("result", "is not finite for these inputs");
      end if;
      return X;
   end Ok;

   --  exp(x) - 1 and ln(1 + x) without loss near zero.
   function Expm1 (X : Real) return Real is
      U : constant Real := Fn.Exp (X);
   begin
      if U = 1.0 then
         return X;
      elsif U - 1.0 = -1.0 then
         return -1.0;
      else
         return (U - 1.0) * X / Fn.Log (U);
      end if;
   end Expm1;

   function Log1p (X : Real) return Real is
      U : constant Real := 1.0 + X;
   begin
      if U = 1.0 then
         return X;
      else
         return Fn.Log (U) * X / (U - 1.0);
      end if;
   end Log1p;

   function Hypot (A, B : Real) return Real is
      M : constant Real := Real'Max (abs A, abs B);
   begin
      if M = 0.0 then
         return 0.0;
      end if;
      return M * Fn.Sqrt ((A / M) ** 2 + (B / M) ** 2);
   end Hypot;

   function Atan2 (Y, X : Real) return Real is
     (if X = 0.0 and then Y = 0.0 then 0.0 else Fn.Arctan (Y, X));

   function Log10 (X : Real) return Real is (Fn.Log (X, 10.0));

   --  Ohm's law and power
   function Ohms_Law_Voltage (Current, Resistance : Long_Float) return Long_Float is
   begin
      Check ("current", Current, Free);
      Check ("resistance", Resistance, Not_Negative);
      return Ok (Current * Resistance);
   end Ohms_Law_Voltage;

   function Ohms_Law_Current (Voltage, Resistance : Long_Float) return Long_Float is
   begin
      Check ("voltage", Voltage, Free);
      Check ("resistance", Resistance, Positive_Only);
      return Ok (Voltage / Resistance);
   end Ohms_Law_Current;

   function Ohms_Law_Resistance (Voltage, Current : Long_Float) return Long_Float is
   begin
      Check ("voltage", Voltage, Free);
      Check ("current", Current, Positive_Only);
      return Ok (Voltage / Current);
   end Ohms_Law_Resistance;

   function Power_From_Voltage (Voltage, Resistance : Long_Float) return Long_Float is
   begin
      Check ("voltage", Voltage, Free);
      Check ("resistance", Resistance, Positive_Only);
      return Ok (Voltage * Voltage / Resistance);
   end Power_From_Voltage;

   function Power_From_Current (Current, Resistance : Long_Float) return Long_Float is
   begin
      Check ("current", Current, Free);
      Check ("resistance", Resistance, Not_Negative);
      return Ok (Current * Current * Resistance);
   end Power_From_Current;

   --  Series and parallel parts
   procedure Check_Values (Values : Real_Array; Bound : Limit) is
   begin
      if Values'Length = 0 then
         Fail ("values", "must not be empty");
      end if;
      for X of Values loop
         Check ("values", X, Bound);
      end loop;
   end Check_Values;

   function Series (Values : Real_Array) return Long_Float is
      Sum : Real := 0.0;
   begin
      Check_Values (Values, Not_Negative);
      for X of Values loop
         Sum := Sum + X;
      end loop;
      return Ok (Sum);
   end Series;

   function Parallel (Values : Real_Array) return Long_Float is
      Total : Real := 0.0;
   begin
      Check_Values (Values, Positive_Only);
      for X of Values loop
         Total := Total + 1.0 / X;
      end loop;
      if not Is_Finite (Total) or else Total <= 0.0 then
         Fail ("values", "give a result that is not finite");
      end if;
      return Ok (1.0 / Total);
   end Parallel;

   function Capacitors_Series (Values : Real_Array) return Long_Float is
     (Parallel (Values));

   function Capacitors_Parallel (Values : Real_Array) return Long_Float is
     (Series (Values));

   --  Dividers, bridge, delta and wye
   function Split (V, A, B : Real; Name : String) return Real is
   begin
      if A + B = 0.0 then
         Fail (Name, "must not be 0 when the other resistance is 0");
      end if;
      return Ok (V * B / (A + B));
   end Split;

   function Voltage_Divider (V_In, R_Top, R_Bottom : Long_Float) return Long_Float is
   begin
      Check ("v_in", V_In, Free);
      Check ("r_top", R_Top, Not_Negative);
      Check ("r_bottom", R_Bottom, Not_Negative);
      return Split (V_In, R_Top, R_Bottom, "r_bottom");
   end Voltage_Divider;

   function Current_Divider (I_In, R_Branch, R_Other : Long_Float) return Long_Float is
   begin
      Check ("i_in", I_In, Free);
      Check ("r_branch", R_Branch, Not_Negative);
      Check ("r_other", R_Other, Not_Negative);
      return Split (I_In, R_Branch, R_Other, "r_other");
   end Current_Divider;

   function Voltage_Divider_Loaded
     (V_In, R_Top, R_Bottom, R_Load : Long_Float) return Long_Float
   is
   begin
      Check ("v_in", V_In, Free);
      Check ("r_top", R_Top, Not_Negative);
      Check ("r_bottom", R_Bottom, Positive_Only);
      Check ("r_load", R_Load, Positive_Only);
      declare
         N : constant Real := R_Bottom * R_Load;
      begin
         return Ok (V_In * N / (R_Top * (R_Bottom + R_Load) + N));
      end;
   end Voltage_Divider_Loaded;

   function Wheatstone_Voltage (V_In, R1, R2, R3, R4 : Long_Float) return Long_Float is
   begin
      Check ("v_in", V_In, Free);
      Check ("r1", R1, Positive_Only);
      Check ("r2", R2, Positive_Only);
      Check ("r3", R3, Positive_Only);
      Check ("r4", R4, Positive_Only);
      return Ok (V_In * (R3 / (R1 + R3) - R4 / (R2 + R4)));
   end Wheatstone_Voltage;

   function Wheatstone_Unknown (R1, R2, R3 : Long_Float) return Long_Float is
   begin
      Check ("r1", R1, Positive_Only);
      Check ("r2", R2, Positive_Only);
      Check ("r3", R3, Positive_Only);
      return Ok (R2 * R3 / R1);
   end Wheatstone_Unknown;

   function Delta_To_Wye (R_Ab, R_Bc, R_Ca : Long_Float) return Triple is
   begin
      Check ("r_ab", R_Ab, Positive_Only);
      Check ("r_bc", R_Bc, Positive_Only);
      Check ("r_ca", R_Ca, Positive_Only);
      declare
         S : constant Real := R_Ab + R_Bc + R_Ca;
      begin
         return [Ok (R_Ab * R_Ca / S), Ok (R_Ab * R_Bc / S), Ok (R_Bc * R_Ca / S)];
      end;
   end Delta_To_Wye;

   function Wye_To_Delta (R_A, R_B, R_C : Long_Float) return Triple is
   begin
      Check ("r_a", R_A, Positive_Only);
      Check ("r_b", R_B, Positive_Only);
      Check ("r_c", R_C, Positive_Only);
      declare
         P : constant Real := R_A * R_B + R_B * R_C + R_C * R_A;
      begin
         return [Ok (P / R_C), Ok (P / R_A), Ok (P / R_B)];
      end;
   end Wye_To_Delta;

   --  Reactance and impedance
   function Reactance_Capacitor (Frequency_Hz, Capacitance_F : Long_Float) return Long_Float is
   begin
      Check ("frequency_hz", Frequency_Hz, Positive_Only);
      Check ("capacitance_f", Capacitance_F, Positive_Only);
      return Ok (1.0 / (Tau * Frequency_Hz * Capacitance_F));
   end Reactance_Capacitor;

   function Reactance_Inductor (Frequency_Hz, Inductance_H : Long_Float) return Long_Float is
   begin
      Check ("frequency_hz", Frequency_Hz, Not_Negative);
      Check ("inductance_h", Inductance_H, Not_Negative);
      return Ok (Tau * Frequency_Hz * Inductance_H);
   end Reactance_Inductor;

   function Polar (Re, Im : Real) return Impedance is
      Mag : constant Real := Hypot (Re, Im);
      Phi : constant Real := Atan2 (Im, Re);
   begin
      return (Real => Ok (Re), Imag => Ok (Im), Magnitude => Ok (Mag), Phase_Rad => Ok (Phi));
   end Polar;

   function Impedance_Rlc_Series
     (Frequency_Hz, R, Inductance_H, Capacitance_F : Long_Float) return Impedance
   is
   begin
      Check ("frequency_hz", Frequency_Hz, Positive_Only);
      Check ("r", R, Not_Negative);
      Check ("inductance_h", Inductance_H, Not_Negative);
      Check ("capacitance_f", Capacitance_F, Positive_Only);
      declare
         W : constant Real := Tau * Frequency_Hz;
      begin
         return Polar (R, W * Inductance_H - 1.0 / (W * Capacitance_F));
      end;
   end Impedance_Rlc_Series;

   function Impedance_Rlc_Parallel
     (Frequency_Hz, R, Inductance_H, Capacitance_F : Long_Float) return Impedance
   is
   begin
      Check ("frequency_hz", Frequency_Hz, Positive_Only);
      Check ("r", R, Positive_Only);
      Check ("inductance_h", Inductance_H, Positive_Only);
      Check ("capacitance_f", Capacitance_F, Positive_Only);
      declare
         W : constant Real := Tau * Frequency_Hz;
         G : constant Real := 1.0 / R;
         B : constant Real := W * Capacitance_F - 1.0 / (W * Inductance_H);
         D : constant Real := G * G + B * B;
      begin
         return Polar (G / D, -B / D);
      end;
   end Impedance_Rlc_Parallel;

   --  Time constants and filters
   function Rc_Time_Constant (R, C : Long_Float) return Long_Float is
   begin
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      return Ok (R * C);
   end Rc_Time_Constant;

   function Rl_Time_Constant (Inductance_H, R : Long_Float) return Long_Float is
   begin
      Check ("inductance_h", Inductance_H, Positive_Only);
      Check ("r", R, Positive_Only);
      return Ok (Inductance_H / R);
   end Rl_Time_Constant;

   function Rc_Charge_Voltage (V_In, R, C, Time_S : Long_Float) return Long_Float is
   begin
      Check ("v_in", V_In, Free);
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      Check ("time_s", Time_S, Not_Negative);
      return Ok (-V_In * Expm1 (-Time_S / (R * C)));
   end Rc_Charge_Voltage;

   function Rc_Discharge_Voltage (V_Start, R, C, Time_S : Long_Float) return Long_Float is
   begin
      Check ("v_start", V_Start, Free);
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      Check ("time_s", Time_S, Not_Negative);
      return Ok (V_Start * Fn.Exp (-Time_S / (R * C)));
   end Rc_Discharge_Voltage;

   function Rc_Time_To_Voltage (V_In, R, C, V_Target : Long_Float) return Long_Float is
   begin
      Check ("v_in", V_In, Free);
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      Check ("v_target", V_Target, Free);
      if V_In = 0.0 then
         Fail ("v_in", "must not be 0");
      end if;
      declare
         Q : constant Real := V_Target / V_In;
      begin
         if not (Q >= 0.0 and then Q < 1.0) then
            Fail ("v_target", "must have the sign of v_in and a smaller magnitude");
         end if;
         return Ok (-R * C * Log1p (-Q));
      end;
   end Rc_Time_To_Voltage;

   function Rc_Cutoff_Hz (R, C : Long_Float) return Long_Float is
   begin
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      return Ok (1.0 / (Tau * R * C));
   end Rc_Cutoff_Hz;

   function Rl_Cutoff_Hz (R, Inductance_H : Long_Float) return Long_Float is
   begin
      Check ("r", R, Positive_Only);
      Check ("inductance_h", Inductance_H, Positive_Only);
      return Ok (R / (Tau * Inductance_H));
   end Rl_Cutoff_Hz;

   --  The normalised frequency 2 pi f R C of a first-order filter.
   function Filter_X (Frequency_Hz, R, C : Real) return Real is
   begin
      Check ("frequency_hz", Frequency_Hz, Not_Negative);
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      return Ok (Tau * Frequency_Hz * R * C);
   end Filter_X;

   function Rc_Lowpass_Gain (Frequency_Hz, R, C : Long_Float) return Long_Float is
      X : constant Real := Filter_X (Frequency_Hz, R, C);
   begin
      return 1.0 / Fn.Sqrt (1.0 + X * X);
   end Rc_Lowpass_Gain;

   function Rc_Highpass_Gain (Frequency_Hz, R, C : Long_Float) return Long_Float is
      X : constant Real := Filter_X (Frequency_Hz, R, C);
   begin
      return X / Fn.Sqrt (1.0 + X * X);
   end Rc_Highpass_Gain;

   function Rc_Lowpass_Phase_Rad (Frequency_Hz, R, C : Long_Float) return Long_Float is
     (-Fn.Arctan (Filter_X (Frequency_Hz, R, C)));

   function Rc_Highpass_Phase_Rad (Frequency_Hz, R, C : Long_Float) return Long_Float is
     (Ada.Numerics.Pi / 2.0 - Fn.Arctan (Filter_X (Frequency_Hz, R, C)));

   --  Resonance and energy
   function Lc_Resonance_Hz (Inductance_H, Capacitance_F : Long_Float) return Long_Float is
   begin
      Check ("inductance_h", Inductance_H, Positive_Only);
      Check ("capacitance_f", Capacitance_F, Positive_Only);
      return Ok (1.0 / (Tau * Fn.Sqrt (Inductance_H * Capacitance_F)));
   end Lc_Resonance_Hz;

   procedure Check_Rlc (R, L, C : Real) is
   begin
      Check ("r", R, Positive_Only);
      Check ("inductance_h", L, Positive_Only);
      Check ("capacitance_f", C, Positive_Only);
   end Check_Rlc;

   function Quality_Factor_Series (R, Inductance_H, Capacitance_F : Long_Float) return Long_Float is
   begin
      Check_Rlc (R, Inductance_H, Capacitance_F);
      return Ok (Fn.Sqrt (Inductance_H / Capacitance_F) / R);
   end Quality_Factor_Series;

   function Quality_Factor_Parallel
     (R, Inductance_H, Capacitance_F : Long_Float) return Long_Float
   is
   begin
      Check_Rlc (R, Inductance_H, Capacitance_F);
      return Ok (R * Fn.Sqrt (Capacitance_F / Inductance_H));
   end Quality_Factor_Parallel;

   function Bandwidth_Hz (Center_Hz, Q : Long_Float) return Long_Float is
   begin
      Check ("center_hz", Center_Hz, Positive_Only);
      Check ("q", Q, Positive_Only);
      return Ok (Center_Hz / Q);
   end Bandwidth_Hz;

   function Capacitor_Energy_J (Capacitance_F, Voltage : Long_Float) return Long_Float is
   begin
      Check ("capacitance_f", Capacitance_F, Not_Negative);
      Check ("voltage", Voltage, Free);
      return Ok (0.5 * Capacitance_F * Voltage * Voltage);
   end Capacitor_Energy_J;

   function Inductor_Energy_J (Inductance_H, Current : Long_Float) return Long_Float is
   begin
      Check ("inductance_h", Inductance_H, Not_Negative);
      Check ("current", Current, Free);
      return Ok (0.5 * Inductance_H * Current * Current);
   end Inductor_Energy_J;

   --  LED and 555 timer
   function Led_Drop (V_Supply, V_Forward, Current_A : Real) return Real is
   begin
      Check ("v_supply", V_Supply, Free);
      Check ("v_forward", V_Forward, Not_Negative);
      Check ("current_a", Current_A, Positive_Only);
      if not (V_Supply > V_Forward) then
         Fail ("v_supply", "must be above v_forward");
      end if;
      return V_Supply - V_Forward;
   end Led_Drop;

   function Led_Resistor (V_Supply, V_Forward, Current_A : Long_Float) return Long_Float is
     (Ok (Led_Drop (V_Supply, V_Forward, Current_A) / Current_A));

   function Led_Resistor_Power_W (V_Supply, V_Forward, Current_A : Long_Float) return Long_Float is
     (Ok (Led_Drop (V_Supply, V_Forward, Current_A) * Current_A));

   function Timer_555_Astable (Ra, Rb, C : Long_Float) return Astable_555 is
   begin
      Check ("ra", Ra, Positive_Only);
      Check ("rb", Rb, Positive_Only);
      Check ("c", C, Positive_Only);
      declare
         Ln2    : constant Real := Fn.Log (2.0);
         High   : constant Real := Ln2 * (Ra + Rb) * C;
         Low    : constant Real := Ln2 * Rb * C;
         Period : constant Real := High + Low;
      begin
         return (Time_High_S  => Ok (High),
                 Time_Low_S   => Ok (Low),
                 Period_S     => Ok (Period),
                 Frequency_Hz => Ok (1.0 / Period),
                 Duty         => Ok (High / Period));
      end;
   end Timer_555_Astable;

   function Timer_555_Monostable (R, C : Long_Float) return Long_Float is
   begin
      Check ("r", R, Positive_Only);
      Check ("c", C, Positive_Only);
      return Ok (Fn.Log (3.0) * R * C);
   end Timer_555_Monostable;

   --  Operational amplifier
   function Opamp_Gain_Inverting (R_F, R_In : Long_Float) return Long_Float is
   begin
      Check ("r_f", R_F, Not_Negative);
      Check ("r_in", R_In, Positive_Only);
      return Ok (-R_F / R_In);
   end Opamp_Gain_Inverting;

   function Opamp_Gain_Noninverting (R_F, R_G : Long_Float) return Long_Float is
   begin
      Check ("r_f", R_F, Not_Negative);
      Check ("r_g", R_G, Positive_Only);
      return Ok (1.0 + R_F / R_G);
   end Opamp_Gain_Noninverting;

   function Opamp_Output_Difference (Gain, V_Plus, V_Minus : Long_Float) return Long_Float is
   begin
      Check ("gain", Gain, Free);
      Check ("v_plus", V_Plus, Free);
      Check ("v_minus", V_Minus, Free);
      return Ok (Gain * (V_Plus - V_Minus));
   end Opamp_Output_Difference;

   function Opamp_Bandwidth_Hz (Gain_Bandwidth_Hz, Noise_Gain : Long_Float) return Long_Float is
   begin
      Check ("gain_bandwidth_hz", Gain_Bandwidth_Hz, Positive_Only);
      Check ("noise_gain", Noise_Gain, Positive_Only);
      return Ok (Gain_Bandwidth_Hz / Noise_Gain);
   end Opamp_Bandwidth_Hz;

   --  Decibel
   function Db_From_Power_Ratio (Ratio : Long_Float) return Long_Float is
   begin
      Check ("ratio", Ratio, Positive_Only);
      return Ok (10.0 * Log10 (Ratio));
   end Db_From_Power_Ratio;

   function Db_From_Amplitude_Ratio (Ratio : Long_Float) return Long_Float is
   begin
      Check ("ratio", Ratio, Positive_Only);
      return Ok (20.0 * Log10 (Ratio));
   end Db_From_Amplitude_Ratio;

   function Power_Ratio_From_Db (Db : Long_Float) return Long_Float is
   begin
      Check ("db", Db, Free);
      return Ok (Fn."**" (10.0, Db / 10.0));
   end Power_Ratio_From_Db;

   function Amplitude_Ratio_From_Db (Db : Long_Float) return Long_Float is
   begin
      Check ("db", Db, Free);
      return Ok (Fn."**" (10.0, Db / 20.0));
   end Amplitude_Ratio_From_Db;

   function Dbm_From_Watt (Watt : Long_Float) return Long_Float is
   begin
      Check ("watt", Watt, Positive_Only);
      return Ok (10.0 * (Log10 (Watt) + 3.0));
   end Dbm_From_Watt;

   function Watt_From_Dbm (Dbm : Long_Float) return Long_Float is
   begin
      Check ("dbm", Dbm, Free);
      return Ok (Fn."**" (10.0, Dbm / 10.0) / 1.0e3);
   end Watt_From_Dbm;

   --  Converter and battery
   function Levels (V_Ref : Real; Bits : Natural) return Real is
   begin
      if Bits not in 1 .. 24 then
         Fail ("bits", "must be from 1 to 24");
      end if;
      if not (Is_Finite (V_Ref) and then V_Ref > 0.0) then
         Fail ("v_ref", "must be finite and above 0");
      end if;
      return Real (2 ** Bits);
   end Levels;

   function Adc_Code (V_In, V_Ref : Long_Float; Bits : Natural) return Natural is
      N : constant Real := Levels (V_Ref, Bits);
   begin
      if not (Is_Finite (V_In) and then V_In >= 0.0 and then V_In <= V_Ref) then
         Fail ("v_in", "must be finite, from 0 to v_ref");
      end if;
      return Natural (Real'Min (Real'Floor (V_In / V_Ref * N), N - 1.0));
   end Adc_Code;

   function Adc_Voltage (Code : Natural; V_Ref : Long_Float; Bits : Natural) return Long_Float is
      N : constant Real := Levels (V_Ref, Bits);
   begin
      if Real (Code) >= N then
         Fail ("code", "must be below 2^bits");
      end if;
      return Ok (Real (Code) / N * V_Ref);
   end Adc_Voltage;

   function Battery_Life_H (Capacity_Ah, Current_A : Long_Float) return Long_Float is
   begin
      Check ("capacity_ah", Capacity_Ah, Positive_Only);
      Check ("current_a", Current_A, Positive_Only);
      return Ok (Capacity_Ah / Current_A);
   end Battery_Life_H;

   --  Wire
   Min_Gauge : constant := -3;
   Max_Gauge : constant := 60;

   function Diameter (N : Real) return Real is
     (0.127 * Fn."**" (92.0, (36.0 - N) / 39.0));

   function Awg_Diameter_Mm (Gauge : Integer) return Long_Float is
   begin
      if Gauge not in Min_Gauge .. Max_Gauge then
         Fail ("gauge", "must be from -3 (4/0) to 60; 1/0 is 0, 2/0 is -1, 3/0 is -2");
      end if;
      return Diameter (Real (Gauge));
   end Awg_Diameter_Mm;

   function Awg_Area_Mm2 (Gauge : Integer) return Long_Float is
      D : constant Real := Awg_Diameter_Mm (Gauge);
   begin
      return Ada.Numerics.Pi / 4.0 * D * D;
   end Awg_Area_Mm2;

   function Awg_From_Diameter_Mm (Diameter_Mm : Long_Float) return Long_Float is
   begin
      Check ("diameter_mm", Diameter_Mm, Free);
      if Diameter_Mm < Diameter (Real (Max_Gauge))
        or else Diameter_Mm > Diameter (Real (Min_Gauge))
      then
         Fail ("diameter_mm",
               "must be from the diameter of gauge 60 to that of gauge -3 (4/0)");
      end if;
      return 36.0 - 39.0 * Fn.Log (Diameter_Mm / 0.127) / Fn.Log (92.0);
   end Awg_From_Diameter_Mm;

   function Wire_Resistance
     (Length_M, Area_M2, Resistivity_Ohm_M : Long_Float) return Long_Float is
   begin
      Check ("length_m", Length_M, Not_Negative);
      Check ("area_m2", Area_M2, Positive_Only);
      Check ("resistivity_ohm_m", Resistivity_Ohm_M, Not_Negative);
      if not Is_Finite (Resistivity_Ohm_M * Length_M / Area_M2) then
         Fail ("length_m", "gives a resistance that is not finite");
      end if;
      return Resistivity_Ohm_M * Length_M / Area_M2;
   end Wire_Resistance;

end Ricemath_Circuits;
