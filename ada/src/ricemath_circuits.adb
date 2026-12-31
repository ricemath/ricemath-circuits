with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
with Ricemath_Tables;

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

   ---------------------------------------------------------------------------
   --  E series, pairs, colours, marks, exact fractions, uncertain numbers.
   --  Ported from src/series.rs, src/pairs.rs, src/color.rs, src/marks.rs,
   --  src/network.rs (parallel_exact), src/reactance.rs (rc_pair_for_cutoff),
   --  src/led_timer.rs (timer_555_parts) and src/uncertain.rs (tolerance).
   ---------------------------------------------------------------------------

   Min_Value : constant Real := 1.0 / 1.0e12;
   Max_Value : constant Real := 1.0e15;
   Min_Exp   : constant := -12;
   Max_Exp   : constant := 15;
   Equal     : constant Real := 1.0 / 1.0e15;
   Ln_2      : constant Real := 0.693147180559945309417232121458176568;

   function Pow10 (K : Natural) return Real is
      X : Real := 1.0;
   begin
      for I in 1 .. K loop
         X := X * 10.0;
      end loop;
      return X;
   end Pow10;

   --  digits times 10 to the power (exp - 2): the digits are the mantissa times 100.
   function Scale (Digits_X100 : Natural; Exp : Integer) return Real is
   begin
      if Exp >= 2 then
         return Real (Digits_X100) * Pow10 (Exp - 2);
      else
         return Real (Digits_X100) / Pow10 (2 - Exp);
      end if;
   end Scale;

   function Scaled (N : Natural; Exp : Integer) return Real is
   begin
      if Exp >= 0 then
         return Real (N) * Pow10 (Exp);
      else
         return Real (N) / Pow10 (-Exp);
      end if;
   end Scaled;

   function Count_Of (Kind : Series_Kind) return Positive is
     (case Kind is
         when E3 => Ricemath_Tables.E3'Length,
         when E6 => Ricemath_Tables.E6'Length,
         when E12 => Ricemath_Tables.E12'Length,
         when E24 => Ricemath_Tables.E24'Length,
         when E48 => Ricemath_Tables.E48'Length,
         when E96 => Ricemath_Tables.E96'Length,
         when E192 => Ricemath_Tables.E192'Length);

   function Digit_Of (Kind : Series_Kind; Index : Positive) return Natural is
     (case Kind is
         when E3 => Ricemath_Tables.E3 (Index),
         when E6 => Ricemath_Tables.E6 (Index),
         when E12 => Ricemath_Tables.E12 (Index),
         when E24 => Ricemath_Tables.E24 (Index),
         when E48 => Ricemath_Tables.E48 (Index),
         when E96 => Ricemath_Tables.E96 (Index),
         when E192 => Ricemath_Tables.E192 (Index));

   function E_Series_Values (Kind : Series_Kind) return Real_Array is
      Result : Real_Array (1 .. Count_Of (Kind));
   begin
      for I in Result'Range loop
         Result (I) := Real (Digit_Of (Kind, I));
      end loop;
      return Result;
   end E_Series_Values;

   procedure Check_Series_Value (Value : Real) is
   begin
      if not Is_Finite (Value) then
         Fail ("value", "must be finite");
      elsif Value < Min_Value or else Value > Max_Value then
         Fail ("value", "must be from 1e-12 to 1e15");
      end if;
   end Check_Series_Value;

   function Decade (Value : Real) return Integer is
      Exp : Integer := Min_Exp;
   begin
      while Exp < Max_Exp and then Scale (100, Exp + 1) <= Value loop
         Exp := Exp + 1;
      end loop;
      return Exp;
   end Decade;

   function Below_Checked (Value : Real; Kind : Series_Kind) return Real is
      Exp  : constant Integer := Decade (Value);
      Best : Real := Scale (100, Exp);
   begin
      for I in 1 .. Count_Of (Kind) loop
         declare
            C : constant Real := Scale (Digit_Of (Kind, I), Exp);
         begin
            if C <= Value then
               Best := C;
            end if;
         end;
      end loop;
      return Best;
   end Below_Checked;

   function Above_Checked (Value : Real; Kind : Series_Kind) return Real is
      Exp : constant Integer := Decade (Value);
   begin
      for I in 1 .. Count_Of (Kind) loop
         declare
            C : constant Real := Scale (Digit_Of (Kind, I), Exp);
         begin
            if C >= Value then
               return C;
            end if;
         end;
      end loop;
      return Scale (100, Exp + 1);
   end Above_Checked;

   function E_Series_Below (Value : Long_Float; Kind : Series_Kind) return Long_Float is
   begin
      Check_Series_Value (Value);
      return Below_Checked (Value, Kind);
   end E_Series_Below;

   function E_Series_Above (Value : Long_Float; Kind : Series_Kind) return Long_Float is
   begin
      Check_Series_Value (Value);
      return Above_Checked (Value, Kind);
   end E_Series_Above;

   function Nearest_E_Series (Value : Long_Float; Kind : Series_Kind) return Long_Float is
   begin
      Check_Series_Value (Value);
      declare
         Below : constant Real := Below_Checked (Value, Kind);
         Above : constant Real := Above_Checked (Value, Kind);
      begin
         return (if Value / Below <= Above / Value then Below else Above);
      end;
   end Nearest_E_Series;

   function Is_E_Series (Value : Long_Float; Kind : Series_Kind) return Boolean is
   begin
      return Is_Finite (Value) and then Value >= Min_Value and then Value <= Max_Value
        and then Below_Checked (Value, Kind) = Value;
   end Is_E_Series;

   function Series_Tolerance_Percent (Kind : Series_Kind) return Long_Float is
      Percent : constant Real := Ricemath_Tables.Series_Tol (Series_Kind'Pos (Kind));
   begin
      if Percent < 0.0 then
         raise Circuits_Error with "no value: `series` has no value: no free source gives it";
      end if;
      return Percent;
   end Series_Tolerance_Percent;

   --  The standard values just below and above a target that is clamped to the range.
   procedure Neighbours
     (Target : Real; Kind : Series_Kind; Below, Above : out Real; Ok : out Boolean) is
   begin
      Below := 0.0;
      Above := 0.0;
      Ok := Target = Target;
      if Ok then
         declare
            T : constant Real := Real'Max (Min_Value, Real'Min (Max_Value, Target));
         begin
            Below := Below_Checked (T, Kind);
            Above := Above_Checked (T, Kind);
         end;
      end if;
   end Neighbours;

   --  The K-th standard value of all decades; In_Range is false outside 1e-12 to 1e15.
   function Nth_Value (Kind : Series_Kind; K : Positive; In_Range : out Boolean) return Real is
      N : constant Positive := Count_Of (Kind);
      V : constant Real := Scale (Digit_Of (Kind, 1 + (K - 1) mod N), Min_Exp + (K - 1) / N);
   begin
      In_Range := V >= Min_Value and then V <= Max_Value;
      return V;
   end Nth_Value;

   function Value_Total (Kind : Series_Kind) return Positive is
     (Count_Of (Kind) * (Max_Exp - Min_Exp + 1));

   pragma Annotate (Gnatcheck, Exempt_On, "Metrics_Cyclomatic_Complexity", "search over series and decades kept as one function");
   function Divider_Best_Pair
     (Ratio : Long_Float; Kind : Series_Kind; Total_Min, Total_Max : Long_Float)
      return Real_Pair
   is
      Found                         : Boolean := False;
      Best_Err, Best_Total, Best_Top : Real := 0.0;
      Best_Bottom                   : Real := 0.0;
   begin
      if not (Ratio > 0.0 and then Ratio < 1.0) then
         Fail ("ratio", "must be finite, above 0 and below 1");
      end if;
      if not (Is_Finite (Total_Min) and then Total_Min > 0.0) then
         Fail ("total_min", "must be finite and above 0");
      end if;
      if not (Is_Finite (Total_Max) and then Total_Max >= Total_Min
              and then Total_Max <= Max_Value)
      then
         Fail ("total_max", "must be finite, at least total_min and at most 1e15");
      end if;
      for K in 1 .. Value_Total (Kind) loop
         declare
            In_Range : Boolean;
            Rb       : constant Real := Nth_Value (Kind, K, In_Range);
            Lo       : constant Real := Real'Max (Total_Min - Rb, Min_Value);
            Hi       : constant Real := Real'Min (Total_Max - Rb, Max_Value);
            Ideal    : Real;
            Below, Above, Dummy_1, Dummy_2, Edge_Lo, Edge_Hi : Real;
            Ok_1, Ok_2, Ok_3 : Boolean;
         begin
            if In_Range and then Hi >= Lo then
               Ideal := Rb * (1.0 - Ratio) / Ratio;
               Neighbours (Real'Max (Lo, Real'Min (Hi, Ideal)), Kind, Below, Above, Ok_1);
               Neighbours (Lo, Kind, Dummy_1, Edge_Lo, Ok_2);
               Neighbours (Hi, Kind, Edge_Hi, Dummy_2, Ok_3);
               for Which in 1 .. 4 loop
                  declare
                     Present : constant Boolean :=
                       (case Which is
                           when 1 | 2 => Ok_1, when 3 => Ok_2, when others => Ok_3);
                     Rt      : constant Real :=
                       (case Which is
                           when 1 => Below, when 2 => Above,
                           when 3 => Edge_Lo, when others => Edge_Hi);
                     Total   : constant Real := Rt + Rb;
                     Err     : Real;
                  begin
                     if Present and then Total >= Total_Min and then Total <= Total_Max then
                        Err := abs (Rb / Total - Ratio) / Ratio;
                        if not Found
                          or else Err < Best_Err - Equal
                          or else (abs (Err - Best_Err) <= Equal
                                   and then (Total < Best_Total
                                             or else (Total = Best_Total and then Rt < Best_Top)))
                        then
                           Found := True;
                           Best_Err := Err;
                           Best_Total := Total;
                           Best_Top := Rt;
                           Best_Bottom := Rb;
                        end if;
                     end if;
                  end;
               end loop;
            end if;
         end;
      end loop;
      if not Found then
         Fail ("total_min", "leaves no pair of series values with a total in range");
      end if;
      return [Best_Top, Best_Bottom];
   end Divider_Best_Pair;
   pragma Annotate (Gnatcheck, Exempt_Off, "Metrics_Cyclomatic_Complexity");

   function Resistor_Best_Pair (Value : Long_Float; Kind : Series_Kind) return Resistor_Pair is
      Found    : Boolean := False;
      Best_Err : Real := 0.0;
      Best     : Resistor_Pair := (Single_Part, 0.0, 0.0, 0.0);

      function Rank (K : Pair_Kind) return Natural is (Pair_Kind'Pos (K));

      --  The candidate is better when its error is less, or equal and the key (kind, first, second) is less.
      procedure Offer (Kind_Of_Pair : Pair_Kind; X, Y : Real) is
         First  : constant Real := (if X <= Y or else Kind_Of_Pair = Single_Part then X else Y);
         Second : constant Real := (if X <= Y or else Kind_Of_Pair = Single_Part then Y else X);
         Total  : constant Real :=
           (case Kind_Of_Pair is
               when Single_Part => First,
               when Series_Parts => First + Second,
               when Parallel_Parts => First * Second / (First + Second));
         Err    : constant Real := abs (Total / Value - 1.0);
         Cand   : constant Resistor_Pair :=
           (Kind_Of_Pair, First, (if Kind_Of_Pair = Single_Part then 0.0 else Second), Total);
         Less   : Boolean;
      begin
         if Found then
            Less :=
              Rank (Cand.Kind) < Rank (Best.Kind)
              or else (Rank (Cand.Kind) = Rank (Best.Kind)
                       and then (Cand.First < Best.First
                                 or else (Cand.First = Best.First
                                          and then Cand.Second < Best.Second)));
         end if;
         if not Found or else Err < Best_Err - Equal
           or else (abs (Err - Best_Err) <= Equal and then Less)
         then
            Found := True;
            Best_Err := Err;
            Best := Cand;
         end if;
      end Offer;

      procedure Offer_Near (Kind_Of_Pair : Pair_Kind; A, Target : Real) is
         Below, Above : Real;
         Ok           : Boolean;
      begin
         Neighbours (Target, Kind, Below, Above, Ok);
         if Ok then
            Offer (Kind_Of_Pair, A, Below);
            Offer (Kind_Of_Pair, A, Above);
         end if;
      end Offer_Near;

      Below, Above : Real;
      Ok           : Boolean;
   begin
      Check_Series_Value (Value);
      Neighbours (Value, Kind, Below, Above, Ok);
      if Ok then
         Offer (Single_Part, Below, 0.0);
         Offer (Single_Part, Above, 0.0);
      end if;
      for K in 1 .. Value_Total (Kind) loop
         declare
            In_Range : Boolean;
            A        : constant Real := Nth_Value (Kind, K, In_Range);
         begin
            if In_Range then
               if A < Value then
                  Offer_Near (Series_Parts, A, Value - A);
               end if;
               if A > Value then
                  Offer_Near (Parallel_Parts, A, A * Value / (A - Value));
               end if;
            end if;
         end;
      end loop;
      if not Found then
         Fail ("value", "has no pair of series values");
      end if;
      return Best;
   end Resistor_Best_Pair;

   pragma Annotate (Gnatcheck, Exempt_On, "Metrics_Cyclomatic_Complexity", "search over series and decades kept as one function");
   function Rc_Pair_For_Cutoff
     (Frequency_Hz : Long_Float; Kind : Series_Kind; C_Min_F, C_Max_F : Long_Float)
      return Real_Pair
   is
      Found                : Boolean := False;
      Best_Err, Best_C, Best_R : Real := 0.0;
   begin
      if not (Is_Finite (Frequency_Hz) and then Frequency_Hz > 0.0) then
         Fail ("frequency_hz", "must be finite and above 0");
      end if;
      if not (Is_Finite (C_Min_F) and then C_Min_F > 0.0) then
         Fail ("c_min_f", "must be finite and above 0");
      end if;
      if not (Is_Finite (C_Max_F) and then C_Max_F >= C_Min_F and then C_Max_F <= Max_Value)
      then
         Fail ("c_max_f", "must be finite, at least c_min_f and at most 1e15");
      end if;
      for K in 1 .. Value_Total (Kind) loop
         declare
            In_Range : Boolean;
            C        : constant Real := Nth_Value (Kind, K, In_Range);
         begin
            if In_Range and then C >= C_Min_F and then C <= C_Max_F then
               declare
                  Ideal        : constant Real := 1.0 / (Tau * Frequency_Hz * C);
                  Below, Above : Real;
                  Ok           : Boolean;
               begin
                  if Is_Finite (Ideal) then
                     Neighbours (Ideal, Kind, Below, Above, Ok);
                     for Which in 1 .. 2 loop
                        declare
                           R   : constant Real := (if Which = 1 then Below else Above);
                           Err : constant Real := abs (1.0 / (Tau * R * C * Frequency_Hz) - 1.0);
                        begin
                           if not Found or else Err < Best_Err - Equal
                             or else (abs (Err - Best_Err) <= Equal
                                      and then (C < Best_C
                                                or else (C = Best_C and then R < Best_R)))
                           then
                              Found := True;
                              Best_Err := Err;
                              Best_C := C;
                              Best_R := R;
                           end if;
                        end;
                     end loop;
                  end if;
               end;
            end if;
         end;
      end loop;
      if not Found then
         Fail ("c_min_f", "leaves no series value from c_min_f to c_max_f");
      end if;
      return [Best_R, Best_C];
   end Rc_Pair_For_Cutoff;
   pragma Annotate (Gnatcheck, Exempt_Off, "Metrics_Cyclomatic_Complexity");

   function Timer_555_Parts
     (Frequency_Hz, Duty : Long_Float; Kind : Series_Kind; C : Long_Float) return Real_Pair
   is
      Ra, Rb : Real;
      Unit   : Real;
   begin
      if not (Is_Finite (Frequency_Hz) and then Frequency_Hz > 0.0) then
         Fail ("frequency_hz", "must be finite and above 0");
      end if;
      if not (Is_Finite (Duty) and then Duty > 0.5 and then Duty < 1.0) then
         Fail ("duty", "must be above 1/2 and below 1");
      end if;
      if not (Is_Finite (C) and then C > 0.0) then
         Fail ("c", "must be finite and above 0");
      end if;
      Unit := 1.0 / (Ln_2 * Frequency_Hz * C);
      begin
         Ra := Nearest_E_Series ((2.0 * Duty - 1.0) * Unit, Kind);
      exception
         when Circuits_Error =>
            Fail ("frequency_hz", "gives a resistor outside 1e-12 to 1e15");
      end;
      begin
         Rb := Nearest_E_Series ((1.0 - Duty) * Unit, Kind);
      exception
         when Circuits_Error =>
            Fail ("duty", "gives a resistor outside 1e-12 to 1e15");
      end;
      return [Ra, Rb];
   end Timer_555_Parts;

   --  Colour codes
   function Resistor_From_Colors (Bands : Color_Array) return Resistor_Colors is
      N_Digits : Natural;
      Offset   : constant Integer := Bands'First - 1;
      N        : Natural := 0;
      Result   : Resistor_Colors := (0.0, 20.0, False, 0.0);

      function Pos (I : Positive) return Natural is (Color'Pos (Bands (Offset + I)));
   begin
      case Bands'Length is
         when 3 | 4 => N_Digits := 2;
         when 5 | 6 => N_Digits := 3;
         when others => Fail ("bands", "must have 3, 4, 5 or 6 colours");
      end case;
      for I in 1 .. N_Digits loop
         if Ricemath_Tables.Color_Digit (Pos (I)) < 0 then
            Fail ("bands", "has a digit band that is not black to white");
         end if;
         N := N * 10 + Ricemath_Tables.Color_Digit (Pos (I));
      end loop;
      if Ricemath_Tables.Color_Mult_Exp (Pos (N_Digits + 1)) = 99 then
         Fail ("bands", "has a multiplier band that is not a digit colour, gold or silver");
      end if;
      if Bands'Length > N_Digits + 1 then
         Result.Tolerance_Percent := Ricemath_Tables.Color_Tol (Pos (N_Digits + 2));
         if Result.Tolerance_Percent < 0.0 then
            Fail ("bands", "has a tolerance band that is not a tolerance colour");
         end if;
      end if;
      if Bands'Length > N_Digits + 2 then
         declare
            Band : constant Color := Bands (Offset + N_Digits + 3);
            Temp : constant Real := Ricemath_Tables.Color_Temp_Coeff (Color'Pos (Band));
         begin
            if Temp < 0.0 then
               if Band in Black | Green | Blue | Violet | Grey then
                  raise Circuits_Error with
                    "no value: `bands` has no value: no free source gives it";
               end if;
               Fail ("bands", "has a temperature band that is not a temperature colour");
            end if;
            Result.Has_Temp_Coeff := True;
            Result.Temp_Coeff_Ppm := Temp;
         end;
      end if;
      Result.Value := Scaled (N, Ricemath_Tables.Color_Mult_Exp (Pos (N_Digits + 1)));
      return Result;
   end Resistor_From_Colors;

   pragma Annotate (Gnatcheck, Exempt_On, "Metrics_Cyclomatic_Complexity", "table-driven colour search kept as one function");
   function Resistor_Color_Code
     (Value, Tolerance_Percent : Long_Float; Bands : Positive) return Color_Array
   is
      Tol_Colors : constant Color_Array := [Gold, Silver, No_Band, Brown, Red, Green, Blue, Violet];
      N_Digits   : Natural;
      Tol        : Color := No_Band;
      Tol_Found  : Boolean := False;
      Result     : Color_Array (1 .. Bands) := [others => Black];
   begin
      case Bands is
         when 3 | 4 => N_Digits := 2;
         when 5 => N_Digits := 3;
         when others => Fail ("bands", "must be 3, 4 or 5");
      end case;
      if not Is_Finite (Value) then
         Fail ("value", "must be finite");
      end if;
      if Value < 0.1 or else Value > 1.0e12 then
         Fail ("value", "must be from 0.1 to 1e12");
      end if;
      for C of Tol_Colors loop
         if not Tol_Found and then Ricemath_Tables.Color_Tol (Color'Pos (C)) = Tolerance_Percent
         then
            Tol := C;
            Tol_Found := True;
         end if;
      end loop;
      if not Tol_Found then
         Fail ("tolerance_percent", "must be 0.1, 0.25, 0.5, 1, 2, 5, 10 or 20");
      end if;
      if Bands = 3 and then Tol /= No_Band then
         Fail ("tolerance_percent", "must be 20 for 3 bands");
      end if;
      declare
         Low  : constant Natural := 10 ** (N_Digits - 1);
         High : constant Natural := Low * 10;
      begin
         for Exp in -2 .. 9 loop
            declare
               D : constant Real :=
                 Real'Rounding (if Exp >= 0 then Value / Pow10 (Exp) else Value * Pow10 (-Exp));
            begin
               if D >= Real (Low) and then D < Real (High)
                 and then Scaled (Natural (D), Exp) = Value
               then
                  declare
                     Rest : Natural := Natural (D);
                  begin
                     for K in reverse 1 .. N_Digits loop
                        Result (K) := Color'Val (Rest mod 10);
                        Rest := Rest / 10;
                     end loop;
                  end;
                  Result (N_Digits + 1) :=
                    (case Exp is
                        when -1 => Gold,
                        when -2 => Silver,
                        when others => Color'Val (Exp));
                  if Bands > 3 then
                     Result (N_Digits + 2) := Tol;
                  end if;
                  return Result;
               end if;
            end;
         end loop;
      end;
      Fail ("value", "is not exactly digits times a multiplier for this number of bands");
   end Resistor_Color_Code;
   pragma Annotate (Gnatcheck, Exempt_Off, "Metrics_Cyclomatic_Complexity");

   --  Marks
   function Parse_Mark (Text : String; Capacitor : Boolean) return Real is
      Min_Len : constant Natural := (if Capacitor then 1 else 3);
      Len     : constant Natural := Text'Length;
      Letter_At  : Natural := 0;
      Letter_Exp : Integer := 0;

      function Letter_Value (C : Character; Found : out Boolean) return Integer is
      begin
         Found := True;
         if Capacitor then
            case C is
               when 'p' | 'R' => return 0;
               when 'n' => return 3;
               when 'u' => return 6;
               when others => null;
            end case;
         else
            case C is
               when 'R' => return 0;
               when 'K' => return 3;
               when 'M' => return 6;
               when others => null;
            end case;
         end if;
         Found := False;
         return 0;
      end Letter_Value;

      function Digits_Number (First, Last : Natural; Skip : Natural) return Natural is
         N : Natural := 0;
      begin
         for I in First .. Last loop
            if I /= Skip then
               N := N * 10 + (Character'Pos (Text (Text'First + I - 1)) - Character'Pos ('0'));
            end if;
         end loop;
         return N;
      end Digits_Number;
   begin
      if Len < Min_Len or else Len > 4 then
         Fail ("text", "has a wrong number of characters");
      end if;
      for I in 1 .. Len loop
         declare
            C     : constant Character := Text (Text'First + I - 1);
            Found : Boolean;
         begin
            if C not in '0' .. '9' then
               declare
                  M : constant Integer := Letter_Value (C, Found);
               begin
                  if not Found then
                     Fail ("text", "has a character that is not a digit or a mark letter");
                  end if;
                  if Letter_At /= 0 then
                     Fail ("text", "has more than one mark letter");
                  end if;
                  Letter_At := I;
                  Letter_Exp := M;
               end;
            end if;
         end;
      end loop;
      if Letter_At /= 0 then
         if Len = 1 then
            Fail ("text", "has no digit");
         end if;
         return Scaled (Digits_Number (1, Len, Letter_At), Letter_Exp - (Len - Letter_At));
      elsif Len >= 3 then
         return Scaled (Digits_Number (1, Len - 1, 0),
                        Character'Pos (Text (Text'Last)) - Character'Pos ('0'));
      else
         return Scaled (Digits_Number (1, Len, 0), 0);
      end if;
   end Parse_Mark;

   function Resistor_From_Mark (Text : String) return Long_Float is
     (Parse_Mark (Text, Capacitor => False));

   function Capacitor_From_Mark (Text : String) return Long_Float is
     (Parse_Mark (Text, Capacitor => True));

   --  Exact parallel value: numerator and denominator of 1 / sum (1 / x), in lowest terms.
   function Parallel_Exact (Values : Count_Array) return Fraction is
      subtype Wide is Interfaces.Unsigned_128;
      use type Interfaces.Unsigned_128;
      use type Interfaces.Unsigned_64;
      N : Wide := 0;
      D : Wide := 1;

      procedure Too_Big is
      begin
         Fail ("values", "give a fraction that does not fit in u64");
      end Too_Big;

      function Gcd (A0, B0 : Wide) return Wide is
         A : Wide := A0;
         B : Wide := B0;
         T : Wide;
      begin
         while B /= 0 loop
            T := A mod B;
            A := B;
            B := T;
         end loop;
         return A;
      end Gcd;
   begin
      if Values'Length = 0 then
         Fail ("values", "must not be empty");
      end if;
      for V of Values loop
         if V = 0 then
            Fail ("values", "must be above 0");
         end if;
         declare
            X : constant Wide := Wide (V);
         begin
            if N > Wide'Last / X then
               Too_Big;
            end if;
            if N * X > Wide'Last - D or else D > Wide'Last / X then
               Too_Big;
            end if;
            declare
               Num : constant Wide := N * X + D;
               Den : constant Wide := D * X;
               G   : constant Wide := Gcd (Num, Den);
            begin
               N := Num / G;
               D := Den / G;
            end;
         end;
      end loop;
      if D > Wide (Interfaces.Unsigned_64'Last) or else N > Wide (Interfaces.Unsigned_64'Last)
      then
         Too_Big;
      end if;
      return (Numerator => Interfaces.Unsigned_64 (D), Denominator => Interfaces.Unsigned_64 (N));
   end Parallel_Exact;

   --  Measured numbers (spec/uncertainty.md)
   procedure Check_Std_Dev (Name : String; Std_Dev : Real) is
   begin
      if not Is_Finite (Std_Dev) or else Std_Dev < 0.0 then
         Fail (Name, "standard deviation must not be negative, infinite or NaN");
      end if;
   end Check_Std_Dev;

   function Measure (Value, Std_Dev : Long_Float) return Measured is
   begin
      Check_Std_Dev ("std_dev", Std_Dev);
      return (Value, Std_Dev);
   end Measure;

   function Exact (Value : Long_Float) return Measured is ((Value, 0.0));

   function Tolerance (Value, Percent : Long_Float) return Measured is
      Std_Dev : Real;
   begin
      if not Is_Finite (Value) then
         Fail ("value", "must be finite");
      end if;
      if not Is_Finite (Percent) or else Percent < 0.0 then
         Fail ("percent", "must be finite and not negative");
      end if;
      Std_Dev := Percent / 100.0 * abs (Value) / Fn.Sqrt (3.0);
      if not Is_Finite (Std_Dev) then
         Fail ("value", "gives a standard deviation that is not finite");
      end if;
      return (Value, Std_Dev);
   end Tolerance;

   --  The E series functions are step functions: the result has no standard deviation, and a step
   --  within 2 standard deviations of the value is a warning (small step) or an error (large step).
   type Step_Function is (Below, Above, Nearest);

   function Step (Which : Step_Function; Value : Real; Kind : Series_Kind) return Real is
     (case Which is
         when Below => E_Series_Below (Value, Kind),
         when Above => E_Series_Above (Value, Kind),
         when Nearest => Nearest_E_Series (Value, Kind));

   function Step_Propagate
     (Which : Step_Function; Values, Std_Devs : Real_Array; Kind : Series_Kind)
      return Propagated
   is
      Result : Uncertain;
   begin
      if Values'Length /= 1 or else Std_Devs'Length /= 1 then
         Fail ("values", "must have one value and one standard deviation");
      end if;
      declare
         Value : constant Real := Values (Values'First);
         Sd    : constant Real := Std_Devs (Std_Devs'First);
      begin
         Check_Std_Dev ("value", Sd);
         Result := (Step (Which, Value, Kind), 0.0, No_Warning);
         if Sd > 0.0 then
            declare
               Lo   : constant Real := Value - 2.0 * Sd;
               Hi   : constant Real := Value + 2.0 * Sd;
               F_Lo : constant Real := Step (Which, Real'Max (Lo, Min_Value), Kind);
               F_Hi : constant Real := Step (Which, Real'Min (Hi, Max_Value), Kind);
            begin
               if Lo < Min_Value or else Hi > Max_Value then
                  Result.Warning := Near_Limit;
               end if;
               if F_Lo /= F_Hi then
                  if abs (F_Hi - F_Lo) <= Sd / 100.0 then
                     Result.Warning := Near_Limit;
                  else
                     raise Circuits_Error with
                       "unavailable: value is within 2 standard deviations of a step of the result";
                  end if;
               end if;
            end;
         end if;
      end;
      return (Count => 1, Output => Result, Gradient => [0.0]);
   end Step_Propagate;

   function Step_U
     (Which : Step_Function; Value : Measured; Kind : Series_Kind) return Uncertain is
     (Step_Propagate (Which, [Value.Value], [Value.Std_Dev], Kind).Output);

   function E_Series_Below_U (Value : Measured; Kind : Series_Kind) return Uncertain is
     (Step_U (Below, Value, Kind));
   function E_Series_Above_U (Value : Measured; Kind : Series_Kind) return Uncertain is
     (Step_U (Above, Value, Kind));
   function Nearest_E_Series_U (Value : Measured; Kind : Series_Kind) return Uncertain is
     (Step_U (Nearest, Value, Kind));
   function E_Series_Below_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated is
     (Step_Propagate (Below, Values, Std_Devs, Kind));
   function E_Series_Above_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated is
     (Step_Propagate (Above, Values, Std_Devs, Kind));
   function Nearest_E_Series_Propagate
     (Values, Std_Devs : Real_Array; Kind : Series_Kind) return Propagated is
     (Step_Propagate (Nearest, Values, Std_Devs, Kind));

   --  The colours are a step function of the value: no standard deviation is given, and a change of
   --  the colours within 2 standard deviations of the value is an error.
   function Resistor_Color_Code_Propagate
     (Values, Std_Devs : Real_Array; Tolerance_Percent : Long_Float; Bands : Positive)
      return Propagated
   is
      Color_Min : constant Real := 0.1;
      Color_Max : constant Real := 1.0e12;
      Result    : Uncertain;
   begin
      if Values'Length /= 1 or else Std_Devs'Length /= 1 then
         Fail ("values", "must have one value and one standard deviation");
      end if;
      declare
         Value : constant Real := Values (Values'First);
         Sd    : constant Real := Std_Devs (Std_Devs'First);
         Plain : constant Color_Array := Resistor_Color_Code (Value, Tolerance_Percent, Bands);
      begin
         Check_Std_Dev ("value", Sd);
         Result := (Value, 0.0, No_Warning);
         if Sd > 0.0 then
            declare
               Lo : constant Real := Value - 2.0 * Sd;
               Hi : constant Real := Value + 2.0 * Sd;
            begin
               if Lo < Color_Min or else Hi > Color_Max then
                  Result.Warning := Near_Limit;
               end if;
               declare
                  Unavailable : Boolean;
               begin
                  begin
                     Unavailable :=
                       Plain'Length = 0
                       or else Resistor_Color_Code (Real'Max (Lo, Color_Min), Tolerance_Percent, Bands)
                               /= Resistor_Color_Code (Real'Min (Hi, Color_Max), Tolerance_Percent, Bands);
                  exception
                     when Circuits_Error =>
                        Unavailable := True;
                  end;
                  if Unavailable then
                     raise Circuits_Error with
                       "unavailable: value is within 2 standard deviations of a change of the colours";
                  end if;
               end;
            end;
         end if;
      end;
      return (Count => 1, Output => Result, Gradient => [0.0]);
   end Resistor_Color_Code_Propagate;

   function Resistor_Color_Code_U
     (Value : Measured; Tolerance_Percent : Long_Float; Bands : Positive) return Uncertain is
     (Resistor_Color_Code_Propagate
        ([Value.Value], [Value.Std_Dev], Tolerance_Percent, Bands).Output);

   function Identity (Value : Long_Float) return Long_Float is (Value);

   function Led_Resistor_From_E_Series
     (V_Supply, V_Forward, Current_A : Long_Float; Leds_In_Series : Natural;
      Kind : Series_Kind) return Led_Choice is
      Total, Ideal, R, Drop, Current : Real;
   begin
      if Leds_In_Series not in 1 .. 1000 then
         Fail ("leds_in_series", "must be from 1 to 1000");
      end if;
      Check ("v_supply", V_Supply, Free);
      Check ("v_forward", V_Forward, Not_Negative);
      Check ("current_a", Current_A, Positive_Only);
      Total := Real (Leds_In_Series) * V_Forward;
      if Total >= V_Supply then
         Fail ((if Leds_In_Series = 1 then "v_forward" else "leds_in_series"),
               "gives a forward voltage not below v_supply");
      end if;
      Ideal := Led_Resistor (V_Supply, Total, Current_A);
      R := E_Series_Above (Ideal * (1.0 - 1.0e-12), Kind);
      Drop := V_Supply - Total;
      Current := Ok (Drop / R);
      return (Ideal, R, Current, Ok (Drop * Current), Ok (Total * Current),
              Ok (V_Supply * Current), Ok (Total / V_Supply));
   end Led_Resistor_From_E_Series;

   function Divider_From_E_Series
     (V_In, V_Out : Long_Float; Kind : Series_Kind; Total_Min, Total_Max : Long_Float)
      return Divider_Choice is
   begin
      Check ("v_in", V_In, Positive_Only);
      Check ("v_out", V_Out, Positive_Only);
      if V_Out >= V_In then
         Fail ("v_out", "must be below v_in");
      end if;
      declare
         P : constant Real_Pair := Divider_Best_Pair (V_Out / V_In, Kind, Total_Min, Total_Max);
         V : constant Real := Voltage_Divider (V_In, P (1), P (2));
         I : constant Real := Ok (V_In / (P (1) + P (2)));
      begin
         return (P (1), P (2), V, Ok (100.0 * (V / V_Out - 1.0)), I,
                 Power_From_Current (I, P (1)), Power_From_Current (I, P (2)),
                 Parallel (Real_Array (P)));
      end;
   end Divider_From_E_Series;

   function Wire_Voltage_Drop
     (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply : Long_Float;
      Circuit : Wire_Circuit) return Wire_Drop is
      K : constant Real := (if Circuit = Two_Wire then 2.0 else Fn.Sqrt (3.0));
      Loss : constant Real := (if Circuit = Two_Wire then 2.0 else 3.0);
      R, Drop : Real;
   begin
      Check ("current_a", Current_A, Not_Negative);
      Check ("length_m", Length_M, Not_Negative);
      Check ("area_mm2", Area_Mm2, Positive_Only);
      Check ("resistivity_ohm_m", Resistivity_Ohm_M, Positive_Only);
      Check ("v_supply", V_Supply, Positive_Only);
      R := Wire_Resistance (Length_M, Area_Mm2 * 1.0e-6, Resistivity_Ohm_M);
      Drop := K * Current_A * R;
      if not Is_Finite (Drop) or else Drop >= V_Supply then
         Fail ("length_m", "gives a voltage drop not below v_supply");
      end if;
      return [R, Drop, Ok (100.0 * Drop / V_Supply), Ok (V_Supply - Drop),
              Ok (Loss * Current_A * Current_A * R)];
   end Wire_Voltage_Drop;

   function Wire_Voltage_Drop_U
     (Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply : Measured;
      Circuit : Wire_Circuit) return Wire_Uncertain is
      type Inputs is array (1 .. 5) of Measured;
      M : constant Inputs := [Current_A, Length_M, Area_Mm2, Resistivity_Ohm_M, V_Supply];
      V, S : Wire_Drop;
      type Jacobian is array (1 .. 5) of Wire_Drop;
      J : Jacobian := [others => [others => 0.0]];
      K : constant Real := (if Circuit = Two_Wire then 2.0 else Fn.Sqrt (3.0));
      Loss : constant Real := (if Circuit = Two_Wire then 2.0 else 3.0);
      Area, R, Variance : Real;
      W : Warning_Kind := No_Warning;
      Output : Wire_Uncertain;
   begin
      for I in M'Range loop
         Check ("std_dev", M (I).Std_Dev, Not_Negative);
         V (I) := M (I).Value;
         S (I) := M (I).Std_Dev;
      end loop;
      declare
         Nominal : constant Wire_Drop :=
           Wire_Voltage_Drop (V (1), V (2), V (3), V (4), V (5), Circuit);
      begin
         Area := V (3) * 1.0e-6;
         R := Nominal (1);
         J (1) := [0.0, V (4) / Area, -R / V (3), V (2) / Area, 0.0];
         for I in 2 .. 4 loop
            J (2) (I) := K * V (1) * J (1) (I);
            J (5) (I) := Loss * V (1) * V (1) * J (1) (I);
         end loop;
         J (2) (1) := K * R;
         J (5) (1) := 2.0 * Loss * V (1) * R;
         for I in 1 .. 4 loop
            J (3) (I) := 100.0 * J (2) (I) / V (5);
            J (4) (I) := -J (2) (I);
         end loop;
         J (3) (5) := -100.0 * Nominal (2) / (V (5) * V (5));
         J (4) (5) := 1.0;
         for I in V'Range loop
            if S (I) > 0.0 and then
              (if I <= 2 then V (I) - 2.0 * S (I) < 0.0
               else V (I) - 2.0 * S (I) <= 0.0)
            then
               W := Near_Limit;
            end if;
         end loop;
         for Row in J'Range loop
            Variance := 0.0;
            for Col in V'Range loop
               Variance := Variance + (Ok (J (Row) (Col)) * S (Col)) ** 2;
            end loop;
            Output (Row) := (Nominal (Row), Ok (Fn.Sqrt (Variance)), W);
         end loop;
      end;
      return Output;
   end Wire_Voltage_Drop_U;

end Ricemath_Circuits;
