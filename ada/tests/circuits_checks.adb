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

   --  Run one call that must raise Circuits_Error with exactly this message.
   procedure Want_Message (Name : String; Got : String; Want : String) is
   begin
      if Got /= Want then
         Fail (Name & " message [" & Got & "] want [" & Want & "]");
      end if;
   end Want_Message;

   function Message_Of (Kind : Natural) return String is
      X : Long_Float := 0.0;
   begin
      case Kind is
         when 1 => X := Ohms_Law_Current (1.0, 0.0);
         when 2 => X := Rc_Cutoff_Hz (-1.0, 1.0);
         when 3 => X := Led_Resistor (1.0, 2.0, 0.02);
         when 4 => X := Series ([Long_Float'Last, Long_Float'Last]);
         when 5 => X := Long_Float (Adc_Code (1.0, 5.0, 25));
         when others => null;
      end case;
      return "no error" & Long_Float'Image (X);
   exception
      when E : Circuits_Error => return Ada.Exceptions.Exception_Message (E);
   end Message_Of;

begin
   --  Invalid input: one exception, kind and argument name in the message.
   Want_Message ("ohms_law_current", Message_Of (1), "invalid: `resistance` must be above 0");
   Want_Message ("rc_cutoff_hz", Message_Of (2), "invalid: `r` must be above 0");
   Want_Message ("led_resistor", Message_Of (3), "invalid: `v_supply` must be above v_forward");
   Want_Message ("series overflow", Message_Of (4), "invalid: `result` is not finite for these inputs");
   Want_Message ("adc_code", Message_Of (5), "invalid: `bits` must be from 1 to 24");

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
