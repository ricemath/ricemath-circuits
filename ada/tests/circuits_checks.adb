--  Small checks of the library: invalid inputs and edge values.
--  Exits 0 when all pass; each failure prints one line and the exit code is 1.
with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Text_IO;
with Ricemath_Circuits;

procedure Circuits_Checks is
   use Ricemath_Circuits;

   Failed : Boolean := False;

   procedure Fail (Text : String) is
   begin
      Ada.Text_IO.Put_Line ("FAIL " & Text);
      Failed := True;
   end Fail;

   procedure Near (Name : String; Got, Want : Long_Float) is
   begin
      if abs (Got - Want) > 1.0e-12 * Long_Float'Max (1.0, abs Want) then
         Fail (Name & " got" & Got'Image & " want" & Want'Image);
      end if;
   end Near;

   procedure Expect_Error (Name : String; Text : String; Quoted : String) is
   begin
      Fail (Name & " raised nothing");
   exception
      when E : Circuits_Error =>
         declare
            M : constant String := Ada.Exceptions.Exception_Message (E);
            Has : Boolean := False;
         begin
            for I in M'First .. M'Last - Quoted'Length + 1 loop
               if M (I .. I + Quoted'Length - 1) = Quoted then
                  Has := True;
               end if;
            end loop;
            if M'Length < 8 or else M (M'First .. M'First + 7) /= "invalid:" or else not Has then
               Fail (Name & " message " & M & " " & Text);
            end if;
         end;
   end Expect_Error;

   X : Long_Float;
begin
   --  Invalid input: one exception, kind and argument name in the message.
   begin
      X := Ohms_Law_Current (1.0, 0.0);
      Expect_Error ("ohms_law_current", "", "`resistance`");
   exception
      when Circuits_Error => null;
   end;
   declare
      Ok : Boolean := False;
   begin
      begin
         X := Rc_Cutoff_Hz (-1.0, 1.0);
      exception
         when E : Circuits_Error =>
            Ok := Ada.Exceptions.Exception_Message (E) = "invalid: `r` must be above 0";
      end;
      if not Ok then
         Fail ("rc_cutoff_hz message");
      end if;
      Ok := False;
      begin
         X := Led_Resistor (1.0, 2.0, 0.02);
      exception
         when E : Circuits_Error =>
            Ok := Ada.Exceptions.Exception_Message (E) = "invalid: `v_supply` must be above v_forward";
      end;
      if not Ok then
         Fail ("led_resistor message");
      end if;
      Ok := False;
      begin
         X := Series ([1.0, Long_Float'Last / 0.5 * 0.0 + Long_Float'Last, Long_Float'Last]);
      exception
         when Circuits_Error => Ok := True;
      end;
      if not Ok then
         Fail ("series overflow");
      end if;
   end;

   --  Edge values: zero, the smallest positive value, the largest finite value.
   Near ("ohms_law_voltage zero", Ohms_Law_Voltage (0.0, 5.0), 0.0);
   Near ("series zero", Series ([0.0, 0.0]), 0.0);
   Near ("series last", Series ([Long_Float'Last]), Long_Float'Last);
   Near ("parallel tiny", Parallel ([Long_Float'Last, Long_Float'Last]), Long_Float'Last / 2.0);
   Near ("voltage_divider zero", Voltage_Divider (0.0, 1.0, 1.0), 0.0);
   Near ("reactance_inductor zero", Reactance_Inductor (0.0, 1.0), 0.0);
   Near ("rc_charge zero time", Rc_Charge_Voltage (5.0, 1000.0, 1.0e-6, 0.0), 0.0);
   Near ("rc_discharge zero time", Rc_Discharge_Voltage (5.0, 1000.0, 1.0e-6, 0.0), 5.0);
   Near ("rc_lowpass zero freq", Rc_Lowpass_Gain (0.0, 1.0, 1.0), 1.0);
   Near ("rc_highpass zero freq", Rc_Highpass_Gain (0.0, 1.0, 1.0), 0.0);
   Near ("capacitor_energy zero", Capacitor_Energy_J (0.0, 3.0), 0.0);
   Near ("opamp inverting zero", Opamp_Gain_Inverting (0.0, 1.0), 0.0);
   Near ("db unit ratio", Db_From_Power_Ratio (1.0), 0.0);
   Near ("db round trip", Db_From_Amplitude_Ratio (Amplitude_Ratio_From_Db (6.0)), 6.0);
   Near ("dbm one milliwatt", Dbm_From_Watt (1.0e-3), 0.0);
   Near ("tiny resistor",
         Ohms_Law_Resistance (Long_Float'Model_Epsilon, 1.0), Long_Float'Model_Epsilon);
   Near ("awg 36", Awg_Diameter_Mm (36), 0.127);
   Near ("awg round trip", Awg_From_Diameter_Mm (Awg_Diameter_Mm (10)), 10.0);
   Near ("wire zero length", Wire_Resistance (0.0, 1.0, 1.7e-8), 0.0);
   Near ("delta wye", Delta_To_Wye (30.0, 30.0, 30.0) (1), 10.0);
   Near ("wye delta", Wye_To_Delta (10.0, 10.0, 10.0) (2), 30.0);
   Near ("impedance resonance zero reactance",
         Impedance_Rlc_Series (1.0 / (2.0 * 3.141592653589793 * 1.0e-3), 5.0, 1.0, 1.0e-6).Imag,
         0.0);
   Near ("adc zero", Long_Float (Adc_Code (0.0, 5.0, 10)), 0.0);
   Near ("adc full scale", Long_Float (Adc_Code (5.0, 5.0, 10)), 1023.0);
   Near ("adc voltage zero", Adc_Voltage (0, 5.0, 10), 0.0);
   Near ("555 duty", Timer_555_Astable (1000.0, 1000.0, 1.0e-6).Duty, 2.0 / 3.0);

   if Failed then
      Ada.Command_Line.Set_Exit_Status (1);
   else
      Ada.Text_IO.Put_Line ("ADA CHECKS OK");
   end if;
end Circuits_Checks;
