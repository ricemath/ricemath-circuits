! fixture_calls.f90: calls a plain function by name. Written by tools/gen_fortran.py. Do not edit by hand.
module fixture_calls
  use, intrinsic :: iso_c_binding
  use ricemath_circuits
  implicit none
contains
  subroutine call_plain(name, x, n, out, status, found)
    character(len=*), intent(in) :: name
    real(c_double), intent(in) :: x(:)
    integer, intent(in) :: n
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    logical, intent(out) :: found
    found = .true.
    status = 0
    select case (name)
    case ("amplitude_ratio_from_db")
      if (n /= 1) then
        found = .false.
      else
        call circuits_amplitude_ratio_from_db(x(1), out, status)
      end if
    case ("awg_from_diameter_mm")
      if (n /= 1) then
        found = .false.
      else
        call circuits_awg_from_diameter_mm(x(1), out, status)
      end if
    case ("bandwidth_hz")
      if (n /= 2) then
        found = .false.
      else
        call circuits_bandwidth_hz(x(1), x(2), out, status)
      end if
    case ("battery_life_h")
      if (n /= 2) then
        found = .false.
      else
        call circuits_battery_life_h(x(1), x(2), out, status)
      end if
    case ("capacitor_energy_j")
      if (n /= 2) then
        found = .false.
      else
        call circuits_capacitor_energy_j(x(1), x(2), out, status)
      end if
    case ("current_divider")
      if (n /= 3) then
        found = .false.
      else
        call circuits_current_divider(x(1), x(2), x(3), out, status)
      end if
    case ("db_from_amplitude_ratio")
      if (n /= 1) then
        found = .false.
      else
        call circuits_db_from_amplitude_ratio(x(1), out, status)
      end if
    case ("db_from_power_ratio")
      if (n /= 1) then
        found = .false.
      else
        call circuits_db_from_power_ratio(x(1), out, status)
      end if
    case ("dbm_from_watt")
      if (n /= 1) then
        found = .false.
      else
        call circuits_dbm_from_watt(x(1), out, status)
      end if
    case ("delta_to_wye")
      if (n /= 3) then
        found = .false.
      else
        call circuits_delta_to_wye(x(1), x(2), x(3), out, status)
      end if
    case ("identity")
      if (n /= 1) then
        found = .false.
      else
        call circuits_identity(x(1), out, status)
      end if
    case ("inductor_energy_j")
      if (n /= 2) then
        found = .false.
      else
        call circuits_inductor_energy_j(x(1), x(2), out, status)
      end if
    case ("lc_resonance_hz")
      if (n /= 2) then
        found = .false.
      else
        call circuits_lc_resonance_hz(x(1), x(2), out, status)
      end if
    case ("led_resistor")
      if (n /= 3) then
        found = .false.
      else
        call circuits_led_resistor(x(1), x(2), x(3), out, status)
      end if
    case ("led_resistor_power_w")
      if (n /= 3) then
        found = .false.
      else
        call circuits_led_resistor_power_w(x(1), x(2), x(3), out, status)
      end if
    case ("ohms_law_current")
      if (n /= 2) then
        found = .false.
      else
        call circuits_ohms_law_current(x(1), x(2), out, status)
      end if
    case ("ohms_law_resistance")
      if (n /= 2) then
        found = .false.
      else
        call circuits_ohms_law_resistance(x(1), x(2), out, status)
      end if
    case ("ohms_law_voltage")
      if (n /= 2) then
        found = .false.
      else
        call circuits_ohms_law_voltage(x(1), x(2), out, status)
      end if
    case ("opamp_bandwidth_hz")
      if (n /= 2) then
        found = .false.
      else
        call circuits_opamp_bandwidth_hz(x(1), x(2), out, status)
      end if
    case ("opamp_gain_inverting")
      if (n /= 2) then
        found = .false.
      else
        call circuits_opamp_gain_inverting(x(1), x(2), out, status)
      end if
    case ("opamp_gain_noninverting")
      if (n /= 2) then
        found = .false.
      else
        call circuits_opamp_gain_noninverting(x(1), x(2), out, status)
      end if
    case ("opamp_output_difference")
      if (n /= 3) then
        found = .false.
      else
        call circuits_opamp_output_difference(x(1), x(2), x(3), out, status)
      end if
    case ("power_from_current")
      if (n /= 2) then
        found = .false.
      else
        call circuits_power_from_current(x(1), x(2), out, status)
      end if
    case ("power_from_voltage")
      if (n /= 2) then
        found = .false.
      else
        call circuits_power_from_voltage(x(1), x(2), out, status)
      end if
    case ("power_ratio_from_db")
      if (n /= 1) then
        found = .false.
      else
        call circuits_power_ratio_from_db(x(1), out, status)
      end if
    case ("quality_factor_parallel")
      if (n /= 3) then
        found = .false.
      else
        call circuits_quality_factor_parallel(x(1), x(2), x(3), out, status)
      end if
    case ("quality_factor_series")
      if (n /= 3) then
        found = .false.
      else
        call circuits_quality_factor_series(x(1), x(2), x(3), out, status)
      end if
    case ("rc_charge_voltage")
      if (n /= 4) then
        found = .false.
      else
        call circuits_rc_charge_voltage(x(1), x(2), x(3), x(4), out, status)
      end if
    case ("rc_cutoff_hz")
      if (n /= 2) then
        found = .false.
      else
        call circuits_rc_cutoff_hz(x(1), x(2), out, status)
      end if
    case ("rc_discharge_voltage")
      if (n /= 4) then
        found = .false.
      else
        call circuits_rc_discharge_voltage(x(1), x(2), x(3), x(4), out, status)
      end if
    case ("rc_highpass_gain")
      if (n /= 3) then
        found = .false.
      else
        call circuits_rc_highpass_gain(x(1), x(2), x(3), out, status)
      end if
    case ("rc_highpass_phase_rad")
      if (n /= 3) then
        found = .false.
      else
        call circuits_rc_highpass_phase_rad(x(1), x(2), x(3), out, status)
      end if
    case ("rc_lowpass_gain")
      if (n /= 3) then
        found = .false.
      else
        call circuits_rc_lowpass_gain(x(1), x(2), x(3), out, status)
      end if
    case ("rc_lowpass_phase_rad")
      if (n /= 3) then
        found = .false.
      else
        call circuits_rc_lowpass_phase_rad(x(1), x(2), x(3), out, status)
      end if
    case ("rc_time_constant")
      if (n /= 2) then
        found = .false.
      else
        call circuits_rc_time_constant(x(1), x(2), out, status)
      end if
    case ("rc_time_to_voltage")
      if (n /= 4) then
        found = .false.
      else
        call circuits_rc_time_to_voltage(x(1), x(2), x(3), x(4), out, status)
      end if
    case ("reactance_capacitor")
      if (n /= 2) then
        found = .false.
      else
        call circuits_reactance_capacitor(x(1), x(2), out, status)
      end if
    case ("reactance_inductor")
      if (n /= 2) then
        found = .false.
      else
        call circuits_reactance_inductor(x(1), x(2), out, status)
      end if
    case ("rl_cutoff_hz")
      if (n /= 2) then
        found = .false.
      else
        call circuits_rl_cutoff_hz(x(1), x(2), out, status)
      end if
    case ("rl_time_constant")
      if (n /= 2) then
        found = .false.
      else
        call circuits_rl_time_constant(x(1), x(2), out, status)
      end if
    case ("timer_555_monostable")
      if (n /= 2) then
        found = .false.
      else
        call circuits_timer_555_monostable(x(1), x(2), out, status)
      end if
    case ("voltage_divider")
      if (n /= 3) then
        found = .false.
      else
        call circuits_voltage_divider(x(1), x(2), x(3), out, status)
      end if
    case ("voltage_divider_loaded")
      if (n /= 4) then
        found = .false.
      else
        call circuits_voltage_divider_loaded(x(1), x(2), x(3), x(4), out, status)
      end if
    case ("watt_from_dbm")
      if (n /= 1) then
        found = .false.
      else
        call circuits_watt_from_dbm(x(1), out, status)
      end if
    case ("wheatstone_unknown")
      if (n /= 3) then
        found = .false.
      else
        call circuits_wheatstone_unknown(x(1), x(2), x(3), out, status)
      end if
    case ("wheatstone_voltage")
      if (n /= 5) then
        found = .false.
      else
        call circuits_wheatstone_voltage(x(1), x(2), x(3), x(4), x(5), out, status)
      end if
    case ("wire_resistance")
      if (n /= 3) then
        found = .false.
      else
        call circuits_wire_resistance(x(1), x(2), x(3), out, status)
      end if
    case ("wye_to_delta")
      if (n /= 3) then
        found = .false.
      else
        call circuits_wye_to_delta(x(1), x(2), x(3), out, status)
      end if
    case default
      found = .false.
    end select
  end subroutine
end module fixture_calls
