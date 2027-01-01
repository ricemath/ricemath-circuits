--  Replays the fixtures of tests/data against the Ada library.
--  Usage: circuits_replay [--perturb] fixture.tsv ...
--  Each result must agree with the fixture (the Rust result) at a relative 1e-13.
--  Each fixture function must also refuse a non-finite first input with an error
--  that has the kind "invalid:" and the argument name. With --perturb the first
--  expected value is changed on purpose, so the run must fail and name the fixture.
--  Exit 0: all agree. Exit 1: a line "MISMATCH <file>:<line> <name> ..." is printed.
with Ada.Characters.Handling;
with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Ada.Unchecked_Conversion;
with Interfaces;
with Replay_Table;
with Ricemath_Circuits;

procedure Circuits_Replay is
   use Ricemath_Circuits;

   Value_Tolerance : constant Long_Float := 1.0e-13;
   Max_Values      : constant := 32;
   type Values is array (1 .. Max_Values) of Long_Float;

   function To_Real is new Ada.Unchecked_Conversion (Interfaces.Unsigned_64, Long_Float);
   Not_A_Number : constant Long_Float := To_Real (16#7FF8_0000_0000_0000#);

   Replay_Error : exception;

   Failures : Natural := 0;
   Checked  : Natural := 0;
   Perturb  : Boolean := False;
   Where    : String (1 .. 400);
   Where_Last : Natural := 0;

   procedure Mismatch (Text : String) is
   begin
      Ada.Text_IO.Put_Line ("MISMATCH " & Where (1 .. Where_Last) & " " & Text);
      Failures := Failures + 1;
   end Mismatch;

   --  Field N (from 1) of a tab separated line; empty when there is none.
   function Field (Line : String; N : Positive) return String is
      First : Positive := Line'First;
      Count : Positive := 1;
   begin
      for I in Line'Range loop
         if Line (I) = ASCII.HT then
            if Count = N then
               return Line (First .. I - 1);
            end if;
            Count := Count + 1;
            First := I + 1;
         end if;
      end loop;
      return (if Count = N then Line (First .. Line'Last) else "");
   end Field;

   --  Ada needs a point in a real literal: "1e-08" becomes "1.0e-08".
   function Number (Text : String) return Long_Float is
      E : constant Natural := Ada.Strings.Fixed.Index (Text, "e");
   begin
      if E > 0 and then Ada.Strings.Fixed.Index (Text, ".") = 0 then
         return Long_Float'Value (Text (Text'First .. E - 1) & ".0" & Text (E .. Text'Last));
      elsif Ada.Strings.Fixed.Index (Text, ".") = 0 then
         return Long_Float'Value (Text & ".0");
      end if;
      return Long_Float'Value (Text);
   end Number;

   --  The numbers of a space separated field.
   procedure Split (Text : String; V : out Values; Count : out Natural) is
      First : Positive := Text'First;
   begin
      V := [others => 0.0];
      Count := 0;
      for I in Text'First .. Text'Last + 1 loop
         if I > Text'Last or else Text (I) = ' ' then
            if I > First then
               Count := Count + 1;
               V (Count) := Number (Text (First .. I - 1));
            end if;
            First := I + 1;
         end if;
      end loop;
   end Split;

   --  Calls a function of the library by its Rust name; the results go to Out_V.
   pragma Annotate (Gnatcheck, Exempt_On, "Metrics_Cyclomatic_Complexity", "one branch for each function name");
   procedure Call (Name : String; V : Values; Out_V : out Values; Count : out Natural) is
      procedure One (X : Long_Float) is
      begin
         Out_V (1) := X;
         Count := 1;
      end One;
      procedure Z (I : Impedance) is
      begin
         Out_V (1 .. 4) := [I.Real, I.Imag, I.Magnitude, I.Phase_Rad];
         Count := 4;
      end Z;
      procedure T (X : Triple) is
      begin
         Out_V (1 .. 3) := [X (1), X (2), X (3)];
         Count := 3;
      end T;
   begin
      Out_V := [others => 0.0];
      if Name = "ohms_law_voltage" then One (Ohms_Law_Voltage (V (1), V (2)));
      elsif Name = "ohms_law_current" then One (Ohms_Law_Current (V (1), V (2)));
      elsif Name = "ohms_law_resistance" then One (Ohms_Law_Resistance (V (1), V (2)));
      elsif Name = "power_from_voltage" then One (Power_From_Voltage (V (1), V (2)));
      elsif Name = "power_from_current" then One (Power_From_Current (V (1), V (2)));
      elsif Name = "voltage_divider" then One (Voltage_Divider (V (1), V (2), V (3)));
      elsif Name = "current_divider" then One (Current_Divider (V (1), V (2), V (3)));
      elsif Name = "voltage_divider_loaded" then
         One (Voltage_Divider_Loaded (V (1), V (2), V (3), V (4)));
      elsif Name = "wheatstone_voltage" then
         One (Wheatstone_Voltage (V (1), V (2), V (3), V (4), V (5)));
      elsif Name = "wheatstone_unknown" then One (Wheatstone_Unknown (V (1), V (2), V (3)));
      elsif Name = "delta_to_wye" then T (Delta_To_Wye (V (1), V (2), V (3)));
      elsif Name = "wye_to_delta" then T (Wye_To_Delta (V (1), V (2), V (3)));
      elsif Name = "reactance_capacitor" then One (Reactance_Capacitor (V (1), V (2)));
      elsif Name = "reactance_inductor" then One (Reactance_Inductor (V (1), V (2)));
      elsif Name = "impedance_rlc_series" then
         Z (Impedance_Rlc_Series (V (1), V (2), V (3), V (4)));
      elsif Name = "impedance_rlc_parallel" then
         Z (Impedance_Rlc_Parallel (V (1), V (2), V (3), V (4)));
      elsif Name = "rc_time_constant" then One (Rc_Time_Constant (V (1), V (2)));
      elsif Name = "rl_time_constant" then One (Rl_Time_Constant (V (1), V (2)));
      elsif Name = "rc_charge_voltage" then One (Rc_Charge_Voltage (V (1), V (2), V (3), V (4)));
      elsif Name = "rc_discharge_voltage" then
         One (Rc_Discharge_Voltage (V (1), V (2), V (3), V (4)));
      elsif Name = "rc_time_to_voltage" then
         One (Rc_Time_To_Voltage (V (1), V (2), V (3), V (4)));
      elsif Name = "rc_cutoff_hz" then One (Rc_Cutoff_Hz (V (1), V (2)));
      elsif Name = "rl_cutoff_hz" then One (Rl_Cutoff_Hz (V (1), V (2)));
      elsif Name = "rc_lowpass_gain" then One (Rc_Lowpass_Gain (V (1), V (2), V (3)));
      elsif Name = "rc_highpass_gain" then One (Rc_Highpass_Gain (V (1), V (2), V (3)));
      elsif Name = "rc_lowpass_phase_rad" then One (Rc_Lowpass_Phase_Rad (V (1), V (2), V (3)));
      elsif Name = "rc_highpass_phase_rad" then One (Rc_Highpass_Phase_Rad (V (1), V (2), V (3)));
      elsif Name = "lc_resonance_hz" then One (Lc_Resonance_Hz (V (1), V (2)));
      elsif Name = "quality_factor_series" then One (Quality_Factor_Series (V (1), V (2), V (3)));
      elsif Name = "quality_factor_parallel" then
         One (Quality_Factor_Parallel (V (1), V (2), V (3)));
      elsif Name = "bandwidth_hz" then One (Bandwidth_Hz (V (1), V (2)));
      elsif Name = "capacitor_energy_j" then One (Capacitor_Energy_J (V (1), V (2)));
      elsif Name = "inductor_energy_j" then One (Inductor_Energy_J (V (1), V (2)));
      elsif Name = "led_resistor" then One (Led_Resistor (V (1), V (2), V (3)));
      elsif Name = "led_resistor_power_w" then One (Led_Resistor_Power_W (V (1), V (2), V (3)));
      elsif Name = "timer_555_astable" then
         declare
            R : constant Astable_555 := Timer_555_Astable (V (1), V (2), V (3));
         begin
            Out_V (1 .. 5) := [R.Time_High_S, R.Time_Low_S, R.Period_S, R.Frequency_Hz, R.Duty];
            Count := 5;
         end;
      elsif Name = "timer_555_monostable" then One (Timer_555_Monostable (V (1), V (2)));
      elsif Name = "opamp_gain_inverting" then One (Opamp_Gain_Inverting (V (1), V (2)));
      elsif Name = "opamp_gain_noninverting" then One (Opamp_Gain_Noninverting (V (1), V (2)));
      elsif Name = "opamp_output_difference" then
         One (Opamp_Output_Difference (V (1), V (2), V (3)));
      elsif Name = "opamp_bandwidth_hz" then One (Opamp_Bandwidth_Hz (V (1), V (2)));
      elsif Name = "db_from_power_ratio" then One (Db_From_Power_Ratio (V (1)));
      elsif Name = "db_from_amplitude_ratio" then One (Db_From_Amplitude_Ratio (V (1)));
      elsif Name = "power_ratio_from_db" then One (Power_Ratio_From_Db (V (1)));
      elsif Name = "amplitude_ratio_from_db" then One (Amplitude_Ratio_From_Db (V (1)));
      elsif Name = "dbm_from_watt" then One (Dbm_From_Watt (V (1)));
      elsif Name = "watt_from_dbm" then One (Watt_From_Dbm (V (1)));
      elsif Name = "battery_life_h" then One (Battery_Life_H (V (1), V (2)));
      elsif Name = "awg" then
         Out_V (1) := Awg_Diameter_Mm (Integer (V (1)));
         Out_V (2) := Awg_Area_Mm2 (Integer (V (1)));
         Count := 2;
      elsif Name = "awgfrom" then One (Awg_From_Diameter_Mm (V (1)));
      elsif Name = "res" then One (Wire_Resistance (V (1), V (2), V (3)));
      elsif Name = "slice" then raise Replay_Error with "slice goes through Call_Slice";
      else
         raise Replay_Error with "no Ada call for " & Name;
      end if;
   end Call;
   pragma Annotate (Gnatcheck, Exempt_Off, "Metrics_Cyclomatic_Complexity");

   function Call_Slice (Name : String; V : Values; N : Natural) return Long_Float is
      A : constant Real_Array := Real_Array (V (1 .. N));
   begin
      if Name = "series" then return Series (A);
      elsif Name = "parallel" then return Parallel (A);
      elsif Name = "capacitors_series" then return Capacitors_Series (A);
      elsif Name = "capacitors_parallel" then return Capacitors_Parallel (A);
      end if;
      raise Replay_Error with "no Ada call for " & Name;
   end Call_Slice;

   procedure Compare (Label : String; Got : Values; Want : Values; Count : Natural) is
   begin
      for I in 1 .. Count loop
         declare
            Expect : constant Long_Float :=
              (if Perturb and then Checked = 0 and then I = 1 then Want (I) * 1.001 + 1.0
               else Want (I));
            Scale  : constant Long_Float := Long_Float'Max (abs Expect, Long_Float'Model_Epsilon);
         begin
            if not (abs (Got (I) - Expect) <= Value_Tolerance * Scale) then
               Mismatch (Label & " output" & I'Image & " got" & Got (I)'Image
                         & " want" & Expect'Image);
            end if;
         end;
      end loop;
      Checked := Checked + 1;
   end Compare;

   function To_Series (Text : String) return Series_Kind is (Series_Kind'Value (Text));

   function To_Color (Text : String) return Color is
   begin
      if Text = "none" then
         return No_Band;
      end if;
      for C in Color loop
         if Ada.Characters.Handling.To_Lower (C'Image) = Text then
            return C;
         end if;
      end loop;
      raise Replay_Error with "unknown colour " & Text;
   end To_Color;

   --  The colours of a comma separated field.
   function Colors_Of (Text : String) return Color_Array is
      Result : Color_Array (1 .. 8);
      Count  : Natural := 0;
      First  : Positive := Text'First;
   begin
      for I in Text'First .. Text'Last + 1 loop
         if I > Text'Last or else Text (I) = ',' then
            Count := Count + 1;
            Result (Count) := To_Color (Text (First .. I - 1));
            First := I + 1;
         end if;
      end loop;
      return Result (1 .. Count);
   end Colors_Of;

   procedure Expect_Equal (Label : String; Got, Want : Long_Float) is
      G : constant Values := [1 => Got, others => 0.0];
      W : constant Values := [1 => Want, others => 0.0];
   begin
      Compare (Label, G, W, 1);
   end Expect_Equal;

   --  Replays the rows of the series, pair, colour, mark and fraction kinds. Returns False for another kind.
   pragma Annotate (Gnatcheck, Exempt_On, "Metrics_Cyclomatic_Complexity", "one branch for each kind of fixture row");
   function Replay_Series (Line : String; Kind : String) return Boolean is
      Want : Values;
      M    : Natural;
   begin
      if Kind = "table" then
         declare
            Digits_Of_Series : constant Real_Array := E_Series_Values (To_Series (Field (Line, 2)));
            Index            : constant Positive := Positive'Value (Field (Line, 3)) + 1;
         begin
            Expect_Equal ("e_series_values", Digits_Of_Series (Index), Number (Field (Line, 4)));
         end;
      elsif Kind = "case" then
         declare
            S     : constant Series_Kind := To_Series (Field (Line, 2));
            Value : constant Long_Float := Number (Field (Line, 3));
         begin
            Expect_Equal ("e_series_below", E_Series_Below (Value, S), Number (Field (Line, 4)));
            Expect_Equal ("e_series_above", E_Series_Above (Value, S), Number (Field (Line, 5)));
            Expect_Equal ("nearest_e_series", Nearest_E_Series (Value, S), Number (Field (Line, 6)));
            Expect_Equal ("is_e_series", (if Is_E_Series (Value, S) then 1.0 else 0.0),
                          Number (Field (Line, 7)));
            Expect_Equal ("is_e_series below",
                          (if Is_E_Series (E_Series_Below (Value, S), S) then 1.0 else 0.0), 1.0);
            Expect_Equal ("nearest_e_series_u", Nearest_E_Series_U (Exact (Value), S).Value,
                          Number (Field (Line, 6)));
         end;
      elsif Kind = "tol" then
         Expect_Equal ("tolerance", Tolerance (Number (Field (Line, 2)), Number (Field (Line, 3))).Std_Dev,
                       Number (Field (Line, 4)));
      elsif Kind = "rmark" then
         Expect_Equal ("resistor_from_mark", Resistor_From_Mark (Field (Line, 2)), Number (Field (Line, 3)));
      elsif Kind = "cmark" then
         Expect_Equal ("capacitor_from_mark", Capacitor_From_Mark (Field (Line, 2)),
                       Number (Field (Line, 3)));
      elsif Kind = "color" then
         declare
            Bands : constant Color_Array := Colors_Of (Field (Line, 2));
            R     : constant Resistor_Colors := Resistor_From_Colors (Bands);
         begin
            Expect_Equal ("resistor_from_colors", R.Value, Number (Field (Line, 3)));
            Expect_Equal ("resistor_from_colors tolerance", R.Tolerance_Percent, Number (Field (Line, 4)));
            if Field (Line, 5) /= "-" then
               Expect_Equal ("resistor_from_colors tempco", R.Temp_Coeff_Ppm, Number (Field (Line, 5)));
            end if;
            if Bands'Length <= 5 and then Bands (Bands'First) /= Black and then (Bands'Length > 3 or else R.Tolerance_Percent = 20.0) then
               Expect_Equal ("resistor_color_code round trip",
                             Resistor_From_Colors
                               (Resistor_Color_Code (R.Value, R.Tolerance_Percent, Bands'Length)).Value,
                             R.Value);
            end if;
         end;
      elsif Kind = "divider" then
         declare
            P : constant Real_Pair :=
              Divider_Best_Pair (Number (Field (Line, 3)), To_Series (Field (Line, 2)),
                                 Number (Field (Line, 4)), Number (Field (Line, 5)));
         begin
            Expect_Equal ("divider_best_pair top", P (1), Number (Field (Line, 6)));
            Expect_Equal ("divider_best_pair bottom", P (2), Number (Field (Line, 7)));
         end;
      elsif Kind = "pair" and then Field (Line, 4) in "single" | "series" | "parallel" then
         declare
            P : constant Resistor_Pair :=
              Resistor_Best_Pair (Number (Field (Line, 3)), To_Series (Field (Line, 2)));
            Name : constant String := Field (Line, 4);
         begin
            Expect_Equal ("resistor_best_pair kind",
                          Long_Float (Pair_Kind'Pos (P.Kind)),
                          (if Name = "single" then 0.0 elsif Name = "series" then 1.0 else 2.0));
            Expect_Equal ("resistor_best_pair first", P.First, Number (Field (Line, 5)));
            Expect_Equal ("resistor_best_pair second", P.Second, Number (Field (Line, 6)));
            Expect_Equal ("resistor_best_pair value", P.Value, Number (Field (Line, 7)));
         end;
      elsif Kind = "pair" then
         declare
            P : constant Real_Pair :=
              Rc_Pair_For_Cutoff (Number (Field (Line, 3)), To_Series (Field (Line, 2)),
                                  Number (Field (Line, 4)), Number (Field (Line, 5)));
         begin
            Expect_Equal ("rc_pair_for_cutoff r", P (1), Number (Field (Line, 6)));
            Expect_Equal ("rc_pair_for_cutoff c", P (2), Number (Field (Line, 7)));
         end;
      elsif Kind = "parts" then
         declare
            P : constant Real_Pair :=
              Timer_555_Parts (Number (Field (Line, 3)), Number (Field (Line, 4)),
                               To_Series (Field (Line, 2)), Number (Field (Line, 5)));
         begin
            Expect_Equal ("timer_555_parts ra", P (1), Number (Field (Line, 6)));
            Expect_Equal ("timer_555_parts rb", P (2), Number (Field (Line, 7)));
         end;
      elsif Kind = "exact" then
         Split (Field (Line, 2), Want, M);
         declare
            Parts : Count_Array (1 .. M);
         begin
            for I in Parts'Range loop
               Parts (I) := Interfaces.Unsigned_64 (Want (I));
            end loop;
            declare
               F : constant Fraction := Parallel_Exact (Parts);
            begin
               Expect_Equal ("parallel_exact numerator", Long_Float (F.Numerator), Number (Field (Line, 3)));
               Expect_Equal ("parallel_exact denominator", Long_Float (F.Denominator), Number (Field (Line, 4)));
            end;
         end;
      elsif Kind = "exact_overflow" then
         declare
            A : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64'Value (Field (Line, 2) (Field (Line, 2)'First .. Ada.Strings.Fixed.Index (Field (Line, 2), " ") - 1));
            B : constant Interfaces.Unsigned_64 := Interfaces.Unsigned_64'Value (Field (Line, 2) (Ada.Strings.Fixed.Index (Field (Line, 2), " ") + 1 .. Field (Line, 2)'Last));
            F : Fraction;
         begin
            F := Parallel_Exact ([A, B]);
            Mismatch ("parallel_exact accepted an overflow" & F.Numerator'Image);
         exception
            when Circuits_Error => Checked := Checked + 1;
         end;
      else
         return False;
      end if;
      return True;
   end Replay_Series;
   pragma Annotate (Gnatcheck, Exempt_Off, "Metrics_Cyclomatic_Complexity");

   --  A fixture function must refuse a non-finite first input and name the argument.
   procedure Check_Error (Name : String; V : Values) is
      Arg  : constant String := Replay_Table.First_Arg (Name);
      Bad  : Values := V;
      Out_V : Values;
      Count : Natural;
   begin
      if Arg = "" then
         return;
      end if;
      Bad (1) := Not_A_Number;
      Call (Name, Bad, Out_V, Count);
      Mismatch (Name & " accepted a non-finite input");
   exception
      when E : Circuits_Error =>
         declare
            Text : constant String := Ada.Exceptions.Exception_Message (E);
            Want : constant String := "invalid: `" & Arg & "`";
         begin
            if Text'Length < Want'Length
              or else Text (Text'First .. Text'First + Want'Length - 1) /= Want
            then
               Mismatch (Name & " error [" & Text & "] want it to start [" & Want & "]");
            end if;
         end;
   end Check_Error;

   --  Generated wire inputs exercise exact zero, closed limits and bad deviations.
   procedure Check_Wire_Edges (V : Values; Circuit : Wire_Circuit) is
      P : Wire_Drop;
      U : Wire_Uncertain;
   begin
      P := Wire_Voltage_Drop (0.0, V (2), V (3), V (4), V (5), Circuit);
      Expect_Equal ("wire zero drop", P (2), 0.0);
      Expect_Equal ("wire zero loss", P (5), 0.0);
      U := Wire_Voltage_Drop_U
        (Measure (V (1), V (1) / 2.0), Exact (V (2)), Exact (V (3)),
         Exact (V (4)), Exact (V (5)), Circuit);
      if U (1).Warning /= No_Warning then
         Mismatch ("closed current limit must allow equality");
      end if;
      U := Wire_Voltage_Drop_U
        (Exact (V (1)), Exact (V (2)), Exact (V (3)), Exact (V (4)),
         Measure (V (5), V (5) / 2.0), Circuit);
      if U (1).Warning /= Near_Limit then
         Mismatch ("open supply limit must warn at equality");
      end if;
      begin
         U := Wire_Voltage_Drop_U
           ((V (1), -1.0), Exact (V (2)), Exact (V (3)), Exact (V (4)),
            Exact (V (5)), Circuit);
         Mismatch ("negative deviation accepted");
      exception
         when Circuits_Error => null;
      end;
      begin
         P := Wire_Voltage_Drop (V (1), V (2), 0.0, V (4), V (5), Circuit);
         Mismatch ("zero wire area accepted");
      exception
         when Circuits_Error => null;
      end;
      begin
         P := Wire_Voltage_Drop (V (1), V (2), V (3), V (4), 0.0, Circuit);
         Mismatch ("zero supply accepted");
      exception
         when Circuits_Error => null;
      end;
   end Check_Wire_Edges;

   --  Given oracle whole-task rows, replay every output and each wire derivative.
   procedure Replay_Whole (Line, Kind : String) is
      V, Want, Got, Jac : Values := [others => 0.0];
      N, M : Natural;
      Code : constant Natural := Natural'Value (Field (Line, 3));
      procedure Whole_Equal (Label : String; Actual, Expected : Long_Float) is
      begin
         if abs (Actual - Expected) > 1.0e-9 * Long_Float'Max (abs Expected, 1.0e-12) then
            Mismatch (Label);
         end if;
         Checked := Checked + 1;
      end Whole_Equal;
   begin
      Split (Field (Line, 2), V, N);
      Split (Field (Line, 4), Want, M);
      for I in 1 .. N loop
         Expect_Equal ("identity", Identity (V (I)), V (I));
      end loop;
      if Kind = "led" then
         declare
            C : constant Led_Choice := Led_Resistor_From_E_Series
              (V (1), V (2), V (3), Natural (V (4)), Series_Kind'Val (Code));
         begin
            begin
               declare
                  Bad : constant Led_Choice := Led_Resistor_From_E_Series
                    (V (1), V (2), V (3), 0, Series_Kind'Val (Code));
               begin
                  Expect_Equal ("invalid LED count", Bad.Resistor_Ohm, C.Resistor_Ohm);
                  Mismatch ("zero LED count accepted");
               end;
            exception
               when Circuits_Error => null;
            end;
            Got (1 .. 7) := [C.Exact_Ohm, C.Resistor_Ohm, C.Real_Current_A,
                            C.Resistor_Power_W, C.Led_Power_W, C.Supply_Power_W, C.Efficiency];
         end;
      elsif Kind = "divider_e" then
         declare
            C : constant Divider_Choice := Divider_From_E_Series
              (V (1), V (2), Series_Kind'Val (Code), V (3), V (4));
         begin
            begin
               declare
                  Bad : constant Divider_Choice := Divider_From_E_Series
                    (V (1), V (1), Series_Kind'Val (Code), V (3), V (4));
               begin
                  Expect_Equal ("invalid output", Bad.R_Top, C.R_Top);
                  Mismatch ("output at supply accepted");
               end;
            exception
               when Circuits_Error => null;
            end;
            Got (1 .. 8) := [C.R_Top, C.R_Bottom, C.Real_V_Out, C.Error_Percent,
                            C.Current_A, C.Power_Top_W, C.Power_Bottom_W, C.Source_Resistance_Ohm];
         end;
      else
         declare
            Circuit : constant Wire_Circuit := Wire_Circuit'Val (Code);
            Plain : constant Wire_Drop := Wire_Voltage_Drop
              (V (1), V (2), V (3), V (4), V (5), Circuit);
            type Input_Array is array (1 .. 5) of Measured;
            Inputs : Input_Array;
            U : Wire_Uncertain;
         begin
            Check_Wire_Edges (V, Circuit);
            for I in Plain'Range loop
               Got (I) := Plain (I);
               Inputs (I) := Exact (V (I));
            end loop;
            U := Wire_Voltage_Drop_U
              (Inputs (1), Inputs (2), Inputs (3), Inputs (4), Inputs (5), Circuit);
            for Row in U'Range loop
               Whole_Equal ("wire exact", U (Row).Value, Plain (Row));
               Expect_Equal ("wire exact deviation", U (Row).Std_Dev, 0.0);
            end loop;
            Split (Field (Line, 5), Jac, N);
            for Col in Inputs'Range loop
               Inputs (Col).Std_Dev := 1.0;
               U := Wire_Voltage_Drop_U
                 (Inputs (1), Inputs (2), Inputs (3), Inputs (4), Inputs (5), Circuit);
               for Row in U'Range loop
                  Whole_Equal ("wire derivative", U (Row).Std_Dev, abs Jac ((Row - 1) * 5 + Col));
               end loop;
               Inputs (Col).Std_Dev := 0.0;
            end loop;
         end;
      end if;
      for I in 1 .. M loop
         Whole_Equal (Kind, Got (I), Want (I));
      end loop;
   end Replay_Whole;

   procedure Replay (Path : String) is
      File    : Ada.Text_IO.File_Type;
      Line_No : Natural := 0;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Path);
      while not Ada.Text_IO.End_Of_File (File) loop
         declare
            Line : constant String := Ada.Text_IO.Get_Line (File);
            Kind : constant String := Field (Line, 1);
            Name : constant String := Field (Line, 2);
            Inp, Want, Got : Values;
            N, M, K : Natural;
            Label : constant String := Path & ":" & Ada.Strings.Fixed.Trim (Natural'Image (Line_No + 1), Ada.Strings.Both);
         begin
            Line_No := Line_No + 1;
            Where_Last := Label'Length + 1 + Name'Length;
            Where (1 .. Where_Last) := Label & " " & Name;
            if Kind = "fn" then
               Split (Field (Line, 3), Inp, N);
               Split (Field (Line, 4), Want, M);
               Call (Name, Inp, Got, K);
               Compare (Name, Got, Want, M);
               Check_Error (Name, Inp);
            elsif Kind = "slice" then
               Split (Field (Line, 3), Inp, N);
               Got (1) := Call_Slice (Name, Inp, N);
               Split (Field (Line, 4), Want, M);
               Compare (Name, Got, Want, 1);
            elsif Kind in "led" | "divider_e" | "wire" then
               Replay_Whole (Line, Kind);
            elsif Replay_Series (Line, Kind) then
               null;
            elsif Kind = "adc" then
               Split (Field (Line, 2) & " " & Field (Line, 3) & " " & Field (Line, 4)
                      & " " & Field (Line, 5) & " " & Field (Line, 6), Want, M);
               Got := [others => 0.0];
               Got (1) := Long_Float (Adc_Code (Want (1), Want (2), Natural (Want (3))));
               Got (2) := Adc_Voltage (Natural (Want (4)), Want (2), Natural (Want (3)));
               Want (1) := Want (4);
               Want (2) := Want (5);
               Compare ("adc", Got, Want, 2);
            elsif Kind = "awg" then
               Split (Field (Line, 2) & " " & Field (Line, 3) & " " & Field (Line, 4), Want, M);
               Call ("awg", Want, Got, K);
               Want (1) := Want (2);
               Want (2) := Want (3);
               Compare ("awg", Got, Want, 2);
            elsif Kind = "awgfrom" then
               Split (Field (Line, 2) & " " & Field (Line, 3), Want, M);
               Call ("awgfrom", Want, Got, K);
               Want (1) := Want (2);
               Compare ("awgfrom", Got, Want, 1);
            elsif Kind = "res" then
               Split (Field (Line, 2) & " " & Field (Line, 3) & " " & Field (Line, 4)
                      & " " & Field (Line, 5), Want, M);
               Call ("res", Want, Got, K);
               Want (1) := Want (4);
               Compare ("res", Got, Want, 1);
            end if;
         end;
      end loop;
      Ada.Text_IO.Close (File);
   end Replay;
begin
   for I in 1 .. Ada.Command_Line.Argument_Count loop
      if Ada.Command_Line.Argument (I) = "--perturb" then
         Perturb := True;
      else
         Replay (Ada.Command_Line.Argument (I));
      end if;
   end loop;
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (1);
   else
      Ada.Text_IO.Put_Line ("REPLAY OK" & Checked'Image & " rows");
   end if;
end Circuits_Replay;
