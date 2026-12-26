! ricemath_circuits.f90: Fortran interface of ricemath-circuits.
! Written by tools/gen_fortran.py from capi/include/ricemath_circuits.h. Do not edit by hand.
module ricemath_circuits
  use, intrinsic :: iso_c_binding
  implicit none
  private

  public :: CIRCUITS_OK, CIRCUITS_INVALID, CIRCUITS_LENGTH, CIRCUITS_OVERFLOW, CIRCUITS_NULL, CIRCUITS_INTERNAL
  public :: circuits_detail_t, circuits_measured_t, circuits_uncertain_t, circuits_astable555_t
  public :: circuits_led_resistor_choice_t, circuits_wire_voltage_drop_t, circuits_divider_choice_t
  public :: circuits_impedance_t, circuits_pair_t, circuits_resistor_colors_t

  integer(c_int32_t), parameter :: CIRCUITS_OK = 0, CIRCUITS_INVALID = 1, CIRCUITS_LENGTH = 2, &
    CIRCUITS_OVERFLOW = 3, CIRCUITS_NULL = 4, CIRCUITS_INTERNAL = 5

  type, bind(C) :: circuits_detail_t
    integer(c_int32_t) :: kind
    character(kind=c_char) :: argument(32)
    character(kind=c_char) :: reason(96)
  end type
  type, bind(C) :: circuits_measured_t
    real(c_double) :: value, std_dev
  end type
  type, bind(C) :: circuits_uncertain_t
    real(c_double) :: value, std_dev
    integer(c_int32_t) :: warning
  end type
  type, bind(C) :: circuits_astable555_t
    real(c_double) :: time_high_s, time_low_s, period_s, frequency_hz, duty
  end type
  type, bind(C) :: circuits_led_resistor_choice_t
    real(c_double) :: exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency
  end type
  type, bind(C) :: circuits_divider_choice_t
    real(c_double) :: r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm
  end type
  type, bind(C) :: circuits_wire_voltage_drop_t
    real(c_double) :: resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w
  end type
  type, bind(C) :: circuits_impedance_t
    real(c_double) :: real_part, imag, magnitude, phase_rad
  end type
  type, bind(C) :: circuits_pair_t
    integer(c_int32_t) :: kind
    real(c_double) :: first, second, value
  end type
  type, bind(C) :: circuits_resistor_colors_t
    real(c_double) :: value, tolerance_percent
    integer(c_int32_t) :: has_temp_coeff
    real(c_double) :: temp_coeff_ppm
  end type

  interface
    function rm_circuits_adc_code(v_in, v_ref, bits, out, &
      detail) &
      bind(C, name="rm_circuits_adc_code") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: v_ref
      integer(c_int32_t), value :: bits
      integer(c_int32_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_adc_voltage(code, v_ref, bits, out, &
      detail) &
      bind(C, name="rm_circuits_adc_voltage") result(status)
      import
      integer(c_int32_t), value :: code
      real(c_double), value :: v_ref
      integer(c_int32_t), value :: bits
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_adc_voltage_propagate(code, bits, values, std_devs, &
      correlation, out, gradient, detail) &
      bind(C, name="rm_circuits_adc_voltage_propagate") result(status)
      import
      integer(c_int32_t), value :: code
      integer(c_int32_t), value :: bits
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_adc_voltage_u(code, v_ref, bits, out, &
      detail) &
      bind(C, name="rm_circuits_adc_voltage_u") result(status)
      import
      integer(c_int32_t), value :: code
      type(circuits_measured_t), value :: v_ref
      integer(c_int32_t), value :: bits
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_amplitude_ratio_from_db(db, out, detail) &
      bind(C, name="rm_circuits_amplitude_ratio_from_db") result(status)
      import
      real(c_double), value :: db
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_amplitude_ratio_from_db_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_amplitude_ratio_from_db_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_amplitude_ratio_from_db_u(db, out, detail) &
      bind(C, name="rm_circuits_amplitude_ratio_from_db_u") result(status)
      import
      type(circuits_measured_t), value :: db
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_awg_area_mm2(gauge, out, detail) &
      bind(C, name="rm_circuits_awg_area_mm2") result(status)
      import
      integer(c_int32_t), value :: gauge
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_awg_diameter_mm(gauge, out, detail) &
      bind(C, name="rm_circuits_awg_diameter_mm") result(status)
      import
      integer(c_int32_t), value :: gauge
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_awg_from_diameter_mm(diameter_mm, out, detail) &
      bind(C, name="rm_circuits_awg_from_diameter_mm") result(status)
      import
      real(c_double), value :: diameter_mm
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_awg_from_diameter_mm_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_awg_from_diameter_mm_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_awg_from_diameter_mm_u(diameter_mm, out, detail) &
      bind(C, name="rm_circuits_awg_from_diameter_mm_u") result(status)
      import
      type(circuits_measured_t), value :: diameter_mm
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_bandwidth_hz(center_hz, q, out, detail) &
      bind(C, name="rm_circuits_bandwidth_hz") result(status)
      import
      real(c_double), value :: center_hz
      real(c_double), value :: q
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_bandwidth_hz_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_bandwidth_hz_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_bandwidth_hz_u(center_hz, q, out, detail) &
      bind(C, name="rm_circuits_bandwidth_hz_u") result(status)
      import
      type(circuits_measured_t), value :: center_hz
      type(circuits_measured_t), value :: q
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_battery_life_h(capacity_ah, current_a, out, detail) &
      bind(C, name="rm_circuits_battery_life_h") result(status)
      import
      real(c_double), value :: capacity_ah
      real(c_double), value :: current_a
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_battery_life_h_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_battery_life_h_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_battery_life_h_u(capacity_ah, current_a, out, detail) &
      bind(C, name="rm_circuits_battery_life_h_u") result(status)
      import
      type(circuits_measured_t), value :: capacity_ah
      type(circuits_measured_t), value :: current_a
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitor_energy_j(capacitance_f, voltage, out, detail) &
      bind(C, name="rm_circuits_capacitor_energy_j") result(status)
      import
      real(c_double), value :: capacitance_f
      real(c_double), value :: voltage
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitor_energy_j_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_capacitor_energy_j_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitor_energy_j_u(capacitance_f, voltage, out, detail) &
      bind(C, name="rm_circuits_capacitor_energy_j_u") result(status)
      import
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_measured_t), value :: voltage
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitor_from_mark(text_ptr, len, out, detail) &
      bind(C, name="rm_circuits_capacitor_from_mark") result(status)
      import
      character(kind=c_char), intent(in) :: text_ptr(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitors_parallel(values, len, out, detail) &
      bind(C, name="rm_circuits_capacitors_parallel") result(status)
      import
      real(c_double), intent(in) :: values(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitors_parallel_u(values, len, out, detail) &
      bind(C, name="rm_circuits_capacitors_parallel_u") result(status)
      import
      type(circuits_measured_t), intent(in) :: values(*)
      integer(c_size_t), value :: len
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitors_series(values, len, out, detail) &
      bind(C, name="rm_circuits_capacitors_series") result(status)
      import
      real(c_double), intent(in) :: values(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_capacitors_series_u(values, len, out, detail) &
      bind(C, name="rm_circuits_capacitors_series_u") result(status)
      import
      type(circuits_measured_t), intent(in) :: values(*)
      integer(c_size_t), value :: len
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_current_divider(i_in, r_branch, r_other, out, &
      detail) &
      bind(C, name="rm_circuits_current_divider") result(status)
      import
      real(c_double), value :: i_in
      real(c_double), value :: r_branch
      real(c_double), value :: r_other
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_current_divider_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_current_divider_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_current_divider_u(i_in, r_branch, r_other, out, &
      detail) &
      bind(C, name="rm_circuits_current_divider_u") result(status)
      import
      type(circuits_measured_t), value :: i_in
      type(circuits_measured_t), value :: r_branch
      type(circuits_measured_t), value :: r_other
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_amplitude_ratio(ratio, out, detail) &
      bind(C, name="rm_circuits_db_from_amplitude_ratio") result(status)
      import
      real(c_double), value :: ratio
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_amplitude_ratio_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_db_from_amplitude_ratio_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_amplitude_ratio_u(ratio, out, detail) &
      bind(C, name="rm_circuits_db_from_amplitude_ratio_u") result(status)
      import
      type(circuits_measured_t), value :: ratio
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_power_ratio(ratio, out, detail) &
      bind(C, name="rm_circuits_db_from_power_ratio") result(status)
      import
      real(c_double), value :: ratio
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_power_ratio_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_db_from_power_ratio_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_db_from_power_ratio_u(ratio, out, detail) &
      bind(C, name="rm_circuits_db_from_power_ratio_u") result(status)
      import
      type(circuits_measured_t), value :: ratio
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_dbm_from_watt(watt, out, detail) &
      bind(C, name="rm_circuits_dbm_from_watt") result(status)
      import
      real(c_double), value :: watt
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_dbm_from_watt_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_dbm_from_watt_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_dbm_from_watt_u(watt, out, detail) &
      bind(C, name="rm_circuits_dbm_from_watt_u") result(status)
      import
      type(circuits_measured_t), value :: watt
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_delta_to_wye(r_ab, r_bc, r_ca, out, &
      detail) &
      bind(C, name="rm_circuits_delta_to_wye") result(status)
      import
      real(c_double), value :: r_ab
      real(c_double), value :: r_bc
      real(c_double), value :: r_ca
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_delta_to_wye_propagate(values, std_devs, correlation, out, &
      jacobian, detail) &
      bind(C, name="rm_circuits_delta_to_wye_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: jacobian
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_delta_to_wye_u(r_ab, r_bc, r_ca, out, &
      detail) &
      bind(C, name="rm_circuits_delta_to_wye_u") result(status)
      import
      type(circuits_measured_t), value :: r_ab
      type(circuits_measured_t), value :: r_bc
      type(circuits_measured_t), value :: r_ca
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_divider_best_pair(ratio, series, total_min, total_max, &
      top, bottom, detail) &
      bind(C, name="rm_circuits_divider_best_pair") result(status)
      import
      real(c_double), value :: ratio
      integer(c_int32_t), value :: series
      real(c_double), value :: total_min
      real(c_double), value :: total_max
      real(c_double), intent(out) :: top
      real(c_double), intent(out) :: bottom
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_divider_from_e_series(v_in, v_out, series, total_min, &
      total_max, out, detail) &
      bind(C, name="rm_circuits_divider_from_e_series") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: v_out
      integer(c_int32_t), value :: series
      real(c_double), value :: total_min
      real(c_double), value :: total_max
      type(circuits_divider_choice_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_above(value, series, out, detail) &
      bind(C, name="rm_circuits_e_series_above") result(status)
      import
      real(c_double), value :: value
      integer(c_int32_t), value :: series
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_above_propagate(values, std_devs, correlation, series, &
      out, gradient, detail) &
      bind(C, name="rm_circuits_e_series_above_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_above_u(value, series, out, detail) &
      bind(C, name="rm_circuits_e_series_above_u") result(status)
      import
      type(circuits_measured_t), value :: value
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_below(value, series, out, detail) &
      bind(C, name="rm_circuits_e_series_below") result(status)
      import
      real(c_double), value :: value
      integer(c_int32_t), value :: series
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_below_propagate(values, std_devs, correlation, series, &
      out, gradient, detail) &
      bind(C, name="rm_circuits_e_series_below_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_below_u(value, series, out, detail) &
      bind(C, name="rm_circuits_e_series_below_u") result(status)
      import
      type(circuits_measured_t), value :: value
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_e_series_values(series, out, capacity, needed, &
      detail) &
      bind(C, name="rm_circuits_e_series_values") result(status)
      import
      integer(c_int32_t), value :: series
      integer(c_int16_t), intent(out) :: out(*)
      integer(c_size_t), value :: capacity
      integer(c_size_t), intent(out) :: needed
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_identity(value, out, detail) &
      bind(C, name="rm_circuits_identity") result(status)
      import
      real(c_double), value :: value
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_parallel(frequency_hz, r, inductance_h, capacitance_f, &
      out, detail) &
      bind(C, name="rm_circuits_impedance_rlc_parallel") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: inductance_h
      real(c_double), value :: capacitance_f
      type(circuits_impedance_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_parallel_propagate(values, std_devs, correlation, out, &
      jacobian, detail) &
      bind(C, name="rm_circuits_impedance_rlc_parallel_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: jacobian
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_parallel_u(frequency_hz, r, inductance_h, capacitance_f, &
      out, detail) &
      bind(C, name="rm_circuits_impedance_rlc_parallel_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f, &
      out, detail) &
      bind(C, name="rm_circuits_impedance_rlc_series") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: inductance_h
      real(c_double), value :: capacitance_f
      type(circuits_impedance_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_series_propagate(values, std_devs, correlation, out, &
      jacobian, detail) &
      bind(C, name="rm_circuits_impedance_rlc_series_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: jacobian
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_impedance_rlc_series_u(frequency_hz, r, inductance_h, capacitance_f, &
      out, detail) &
      bind(C, name="rm_circuits_impedance_rlc_series_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_inductor_energy_j(inductance_h, current, out, detail) &
      bind(C, name="rm_circuits_inductor_energy_j") result(status)
      import
      real(c_double), value :: inductance_h
      real(c_double), value :: current
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_inductor_energy_j_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_inductor_energy_j_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_inductor_energy_j_u(inductance_h, current, out, detail) &
      bind(C, name="rm_circuits_inductor_energy_j_u") result(status)
      import
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: current
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_is_e_series(value, series, out, detail) &
      bind(C, name="rm_circuits_is_e_series") result(status)
      import
      real(c_double), value :: value
      integer(c_int32_t), value :: series
      integer(c_int32_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_lc_resonance_hz(inductance_h, capacitance_f, out, detail) &
      bind(C, name="rm_circuits_lc_resonance_hz") result(status)
      import
      real(c_double), value :: inductance_h
      real(c_double), value :: capacitance_f
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_lc_resonance_hz_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_lc_resonance_hz_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_lc_resonance_hz_u(inductance_h, capacitance_f, out, detail) &
      bind(C, name="rm_circuits_lc_resonance_hz_u") result(status)
      import
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor(v_supply, v_forward, current_a, out, &
      detail) &
      bind(C, name="rm_circuits_led_resistor") result(status)
      import
      real(c_double), value :: v_supply
      real(c_double), value :: v_forward
      real(c_double), value :: current_a
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_from_e_series(v_supply, v_forward, current_a, leds_in_series, &
      series, out, detail) &
      bind(C, name="rm_circuits_led_resistor_from_e_series") result(status)
      import
      real(c_double), value :: v_supply
      real(c_double), value :: v_forward
      real(c_double), value :: current_a
      integer(c_int32_t), value :: leds_in_series
      integer(c_int32_t), value :: series
      type(circuits_led_resistor_choice_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_power_w(v_supply, v_forward, current_a, out, &
      detail) &
      bind(C, name="rm_circuits_led_resistor_power_w") result(status)
      import
      real(c_double), value :: v_supply
      real(c_double), value :: v_forward
      real(c_double), value :: current_a
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_power_w_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_led_resistor_power_w_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_power_w_u(v_supply, v_forward, current_a, out, &
      detail) &
      bind(C, name="rm_circuits_led_resistor_power_w_u") result(status)
      import
      type(circuits_measured_t), value :: v_supply
      type(circuits_measured_t), value :: v_forward
      type(circuits_measured_t), value :: current_a
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_led_resistor_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_led_resistor_u(v_supply, v_forward, current_a, out, &
      detail) &
      bind(C, name="rm_circuits_led_resistor_u") result(status)
      import
      type(circuits_measured_t), value :: v_supply
      type(circuits_measured_t), value :: v_forward
      type(circuits_measured_t), value :: current_a
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_nearest_e_series(value, series, out, detail) &
      bind(C, name="rm_circuits_nearest_e_series") result(status)
      import
      real(c_double), value :: value
      integer(c_int32_t), value :: series
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_nearest_e_series_propagate(values, std_devs, correlation, series, &
      out, gradient, detail) &
      bind(C, name="rm_circuits_nearest_e_series_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_nearest_e_series_u(value, series, out, detail) &
      bind(C, name="rm_circuits_nearest_e_series_u") result(status)
      import
      type(circuits_measured_t), value :: value
      integer(c_int32_t), value :: series
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_current(voltage, resistance, out, detail) &
      bind(C, name="rm_circuits_ohms_law_current") result(status)
      import
      real(c_double), value :: voltage
      real(c_double), value :: resistance
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_current_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_ohms_law_current_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_current_u(voltage, resistance, out, detail) &
      bind(C, name="rm_circuits_ohms_law_current_u") result(status)
      import
      type(circuits_measured_t), value :: voltage
      type(circuits_measured_t), value :: resistance
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_resistance(voltage, current, out, detail) &
      bind(C, name="rm_circuits_ohms_law_resistance") result(status)
      import
      real(c_double), value :: voltage
      real(c_double), value :: current
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_resistance_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_ohms_law_resistance_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_resistance_u(voltage, current, out, detail) &
      bind(C, name="rm_circuits_ohms_law_resistance_u") result(status)
      import
      type(circuits_measured_t), value :: voltage
      type(circuits_measured_t), value :: current
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_voltage(current, resistance, out, detail) &
      bind(C, name="rm_circuits_ohms_law_voltage") result(status)
      import
      real(c_double), value :: current
      real(c_double), value :: resistance
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_ohms_law_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_ohms_law_voltage_u(current, resistance, out, detail) &
      bind(C, name="rm_circuits_ohms_law_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: current
      type(circuits_measured_t), value :: resistance
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain, out, detail) &
      bind(C, name="rm_circuits_opamp_bandwidth_hz") result(status)
      import
      real(c_double), value :: gain_bandwidth_hz
      real(c_double), value :: noise_gain
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_bandwidth_hz_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_opamp_bandwidth_hz_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_bandwidth_hz_u(gain_bandwidth_hz, noise_gain, out, detail) &
      bind(C, name="rm_circuits_opamp_bandwidth_hz_u") result(status)
      import
      type(circuits_measured_t), value :: gain_bandwidth_hz
      type(circuits_measured_t), value :: noise_gain
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_inverting(r_f, r_in, out, detail) &
      bind(C, name="rm_circuits_opamp_gain_inverting") result(status)
      import
      real(c_double), value :: r_f
      real(c_double), value :: r_in
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_inverting_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_opamp_gain_inverting_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_inverting_u(r_f, r_in, out, detail) &
      bind(C, name="rm_circuits_opamp_gain_inverting_u") result(status)
      import
      type(circuits_measured_t), value :: r_f
      type(circuits_measured_t), value :: r_in
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_noninverting(r_f, r_g, out, detail) &
      bind(C, name="rm_circuits_opamp_gain_noninverting") result(status)
      import
      real(c_double), value :: r_f
      real(c_double), value :: r_g
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_noninverting_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_opamp_gain_noninverting_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_gain_noninverting_u(r_f, r_g, out, detail) &
      bind(C, name="rm_circuits_opamp_gain_noninverting_u") result(status)
      import
      type(circuits_measured_t), value :: r_f
      type(circuits_measured_t), value :: r_g
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_output_difference(gain, v_plus, v_minus, out, &
      detail) &
      bind(C, name="rm_circuits_opamp_output_difference") result(status)
      import
      real(c_double), value :: gain
      real(c_double), value :: v_plus
      real(c_double), value :: v_minus
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_output_difference_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_opamp_output_difference_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_opamp_output_difference_u(gain, v_plus, v_minus, out, &
      detail) &
      bind(C, name="rm_circuits_opamp_output_difference_u") result(status)
      import
      type(circuits_measured_t), value :: gain
      type(circuits_measured_t), value :: v_plus
      type(circuits_measured_t), value :: v_minus
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_parallel(values, len, out, detail) &
      bind(C, name="rm_circuits_parallel") result(status)
      import
      real(c_double), intent(in) :: values(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_parallel_exact(values, len, numerator, denominator, &
      detail) &
      bind(C, name="rm_circuits_parallel_exact") result(status)
      import
      integer(c_int64_t), intent(in) :: values(*)
      integer(c_size_t), value :: len
      integer(c_int64_t), intent(out) :: numerator
      integer(c_int64_t), intent(out) :: denominator
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_parallel_u(values, len, out, detail) &
      bind(C, name="rm_circuits_parallel_u") result(status)
      import
      type(circuits_measured_t), intent(in) :: values(*)
      integer(c_size_t), value :: len
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_current(current, resistance, out, detail) &
      bind(C, name="rm_circuits_power_from_current") result(status)
      import
      real(c_double), value :: current
      real(c_double), value :: resistance
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_current_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_power_from_current_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_current_u(current, resistance, out, detail) &
      bind(C, name="rm_circuits_power_from_current_u") result(status)
      import
      type(circuits_measured_t), value :: current
      type(circuits_measured_t), value :: resistance
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_voltage(voltage, resistance, out, detail) &
      bind(C, name="rm_circuits_power_from_voltage") result(status)
      import
      real(c_double), value :: voltage
      real(c_double), value :: resistance
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_power_from_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_from_voltage_u(voltage, resistance, out, detail) &
      bind(C, name="rm_circuits_power_from_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: voltage
      type(circuits_measured_t), value :: resistance
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_ratio_from_db(db, out, detail) &
      bind(C, name="rm_circuits_power_ratio_from_db") result(status)
      import
      real(c_double), value :: db
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_ratio_from_db_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_power_ratio_from_db_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_power_ratio_from_db_u(db, out, detail) &
      bind(C, name="rm_circuits_power_ratio_from_db_u") result(status)
      import
      type(circuits_measured_t), value :: db
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_parallel(r, inductance_h, capacitance_f, out, &
      detail) &
      bind(C, name="rm_circuits_quality_factor_parallel") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: inductance_h
      real(c_double), value :: capacitance_f
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_parallel_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_quality_factor_parallel_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_parallel_u(r, inductance_h, capacitance_f, out, &
      detail) &
      bind(C, name="rm_circuits_quality_factor_parallel_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_series(r, inductance_h, capacitance_f, out, &
      detail) &
      bind(C, name="rm_circuits_quality_factor_series") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: inductance_h
      real(c_double), value :: capacitance_f
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_series_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_quality_factor_series_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_quality_factor_series_u(r, inductance_h, capacitance_f, out, &
      detail) &
      bind(C, name="rm_circuits_quality_factor_series_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_charge_voltage(v_in, r, c, time_s, &
      out, detail) &
      bind(C, name="rm_circuits_rc_charge_voltage") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), value :: time_s
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_charge_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_charge_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_charge_voltage_u(v_in, r, c, time_s, &
      out, detail) &
      bind(C, name="rm_circuits_rc_charge_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: v_in
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_measured_t), value :: time_s
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_cutoff_hz(r, c, out, detail) &
      bind(C, name="rm_circuits_rc_cutoff_hz") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_cutoff_hz_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_cutoff_hz_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_cutoff_hz_u(r, c, out, detail) &
      bind(C, name="rm_circuits_rc_cutoff_hz_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_discharge_voltage(v_start, r, c, time_s, &
      out, detail) &
      bind(C, name="rm_circuits_rc_discharge_voltage") result(status)
      import
      real(c_double), value :: v_start
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), value :: time_s
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_discharge_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_discharge_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_discharge_voltage_u(v_start, r, c, time_s, &
      out, detail) &
      bind(C, name="rm_circuits_rc_discharge_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: v_start
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_measured_t), value :: time_s
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_gain(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_highpass_gain") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_gain_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_highpass_gain_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_gain_u(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_highpass_gain_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_phase_rad(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_highpass_phase_rad") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_phase_rad_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_highpass_phase_rad_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_highpass_phase_rad_u(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_highpass_phase_rad_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_gain(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_lowpass_gain") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_gain_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_lowpass_gain_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_gain_u(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_lowpass_gain_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_phase_rad(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_lowpass_phase_rad") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_phase_rad_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_lowpass_phase_rad_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_lowpass_phase_rad_u(frequency_hz, r, c, out, &
      detail) &
      bind(C, name="rm_circuits_rc_lowpass_phase_rad_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f, &
      r, c, detail) &
      bind(C, name="rm_circuits_rc_pair_for_cutoff") result(status)
      import
      real(c_double), value :: frequency_hz
      integer(c_int32_t), value :: series
      real(c_double), value :: c_min_f
      real(c_double), value :: c_max_f
      real(c_double), intent(out) :: r
      real(c_double), intent(out) :: c
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_constant(r, c, out, detail) &
      bind(C, name="rm_circuits_rc_time_constant") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_constant_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_time_constant_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_constant_u(r, c, out, detail) &
      bind(C, name="rm_circuits_rc_time_constant_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_to_voltage(v_in, r, c, v_target, &
      out, detail) &
      bind(C, name="rm_circuits_rc_time_to_voltage") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), value :: v_target
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_to_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rc_time_to_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rc_time_to_voltage_u(v_in, r, c, v_target, &
      out, detail) &
      bind(C, name="rm_circuits_rc_time_to_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: v_in
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_measured_t), value :: v_target
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_capacitor(frequency_hz, capacitance_f, out, detail) &
      bind(C, name="rm_circuits_reactance_capacitor") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: capacitance_f
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_capacitor_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_reactance_capacitor_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_capacitor_u(frequency_hz, capacitance_f, out, detail) &
      bind(C, name="rm_circuits_reactance_capacitor_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: capacitance_f
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_inductor(frequency_hz, inductance_h, out, detail) &
      bind(C, name="rm_circuits_reactance_inductor") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: inductance_h
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_inductor_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_reactance_inductor_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_reactance_inductor_u(frequency_hz, inductance_h, out, detail) &
      bind(C, name="rm_circuits_reactance_inductor_u") result(status)
      import
      type(circuits_measured_t), value :: frequency_hz
      type(circuits_measured_t), value :: inductance_h
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_best_pair(value, series, out, detail) &
      bind(C, name="rm_circuits_resistor_best_pair") result(status)
      import
      real(c_double), value :: value
      integer(c_int32_t), value :: series
      type(circuits_pair_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_color_code(value, tolerance_percent, bands, out, &
      detail) &
      bind(C, name="rm_circuits_resistor_color_code") result(status)
      import
      real(c_double), value :: value
      real(c_double), value :: tolerance_percent
      integer(c_size_t), value :: bands
      integer(c_int32_t), intent(out) :: out(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_color_code_propagate(values, std_devs, correlation, tolerance_percent, &
      bands, colors, out, gradient, &
      detail) &
      bind(C, name="rm_circuits_resistor_color_code_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      real(c_double), value :: tolerance_percent
      integer(c_size_t), value :: bands
      integer(c_int32_t), intent(out) :: colors(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_color_code_u(value, tolerance_percent, bands, colors, &
      out, detail) &
      bind(C, name="rm_circuits_resistor_color_code_u") result(status)
      import
      type(circuits_measured_t), value :: value
      real(c_double), value :: tolerance_percent
      integer(c_size_t), value :: bands
      integer(c_int32_t), intent(out) :: colors(*)
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_from_colors(bands, len, out, detail) &
      bind(C, name="rm_circuits_resistor_from_colors") result(status)
      import
      integer(c_int32_t), intent(in) :: bands(*)
      integer(c_size_t), value :: len
      type(circuits_resistor_colors_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_resistor_from_mark(text_ptr, len, out, detail) &
      bind(C, name="rm_circuits_resistor_from_mark") result(status)
      import
      character(kind=c_char), intent(in) :: text_ptr(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_cutoff_hz(r, inductance_h, out, detail) &
      bind(C, name="rm_circuits_rl_cutoff_hz") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: inductance_h
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_cutoff_hz_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rl_cutoff_hz_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_cutoff_hz_u(r, inductance_h, out, detail) &
      bind(C, name="rm_circuits_rl_cutoff_hz_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: inductance_h
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_time_constant(inductance_h, r, out, detail) &
      bind(C, name="rm_circuits_rl_time_constant") result(status)
      import
      real(c_double), value :: inductance_h
      real(c_double), value :: r
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_time_constant_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_rl_time_constant_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_rl_time_constant_u(inductance_h, r, out, detail) &
      bind(C, name="rm_circuits_rl_time_constant_u") result(status)
      import
      type(circuits_measured_t), value :: inductance_h
      type(circuits_measured_t), value :: r
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_series(values, len, out, detail) &
      bind(C, name="rm_circuits_series") result(status)
      import
      real(c_double), intent(in) :: values(*)
      integer(c_size_t), value :: len
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_series_tolerance_percent(series, out, detail) &
      bind(C, name="rm_circuits_series_tolerance_percent") result(status)
      import
      integer(c_int32_t), value :: series
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_series_u(values, len, out, detail) &
      bind(C, name="rm_circuits_series_u") result(status)
      import
      type(circuits_measured_t), intent(in) :: values(*)
      integer(c_size_t), value :: len
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_astable(ra, rb, c, out, &
      detail) &
      bind(C, name="rm_circuits_timer_555_astable") result(status)
      import
      real(c_double), value :: ra
      real(c_double), value :: rb
      real(c_double), value :: c
      type(circuits_astable555_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_astable_propagate(values, std_devs, correlation, out, &
      jacobian, detail) &
      bind(C, name="rm_circuits_timer_555_astable_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: jacobian
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_astable_u(ra, rb, c, out, &
      detail) &
      bind(C, name="rm_circuits_timer_555_astable_u") result(status)
      import
      type(circuits_measured_t), value :: ra
      type(circuits_measured_t), value :: rb
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_monostable(r, c, out, detail) &
      bind(C, name="rm_circuits_timer_555_monostable") result(status)
      import
      real(c_double), value :: r
      real(c_double), value :: c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_monostable_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_timer_555_monostable_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_monostable_u(r, c, out, detail) &
      bind(C, name="rm_circuits_timer_555_monostable_u") result(status)
      import
      type(circuits_measured_t), value :: r
      type(circuits_measured_t), value :: c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_timer_555_parts(frequency_hz, duty, series, c, &
      ra, rb, detail) &
      bind(C, name="rm_circuits_timer_555_parts") result(status)
      import
      real(c_double), value :: frequency_hz
      real(c_double), value :: duty
      integer(c_int32_t), value :: series
      real(c_double), value :: c
      real(c_double), intent(out) :: ra
      real(c_double), intent(out) :: rb
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_tolerance(value, percent, out, detail) &
      bind(C, name="rm_circuits_tolerance") result(status)
      import
      real(c_double), value :: value
      real(c_double), value :: percent
      type(circuits_measured_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider(v_in, r_top, r_bottom, out, &
      detail) &
      bind(C, name="rm_circuits_voltage_divider") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: r_top
      real(c_double), value :: r_bottom
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider_loaded(v_in, r_top, r_bottom, r_load, &
      out, detail) &
      bind(C, name="rm_circuits_voltage_divider_loaded") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: r_top
      real(c_double), value :: r_bottom
      real(c_double), value :: r_load
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider_loaded_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_voltage_divider_loaded_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider_loaded_u(v_in, r_top, r_bottom, r_load, &
      out, detail) &
      bind(C, name="rm_circuits_voltage_divider_loaded_u") result(status)
      import
      type(circuits_measured_t), value :: v_in
      type(circuits_measured_t), value :: r_top
      type(circuits_measured_t), value :: r_bottom
      type(circuits_measured_t), value :: r_load
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_voltage_divider_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_voltage_divider_u(v_in, r_top, r_bottom, out, &
      detail) &
      bind(C, name="rm_circuits_voltage_divider_u") result(status)
      import
      type(circuits_measured_t), value :: v_in
      type(circuits_measured_t), value :: r_top
      type(circuits_measured_t), value :: r_bottom
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_watt_from_dbm(dbm, out, detail) &
      bind(C, name="rm_circuits_watt_from_dbm") result(status)
      import
      real(c_double), value :: dbm
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_watt_from_dbm_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_watt_from_dbm_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_watt_from_dbm_u(dbm, out, detail) &
      bind(C, name="rm_circuits_watt_from_dbm_u") result(status)
      import
      type(circuits_measured_t), value :: dbm
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_unknown(r1, r2, r3, out, &
      detail) &
      bind(C, name="rm_circuits_wheatstone_unknown") result(status)
      import
      real(c_double), value :: r1
      real(c_double), value :: r2
      real(c_double), value :: r3
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_unknown_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_wheatstone_unknown_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_unknown_u(r1, r2, r3, out, &
      detail) &
      bind(C, name="rm_circuits_wheatstone_unknown_u") result(status)
      import
      type(circuits_measured_t), value :: r1
      type(circuits_measured_t), value :: r2
      type(circuits_measured_t), value :: r3
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_voltage(v_in, r1, r2, r3, &
      r4, out, detail) &
      bind(C, name="rm_circuits_wheatstone_voltage") result(status)
      import
      real(c_double), value :: v_in
      real(c_double), value :: r1
      real(c_double), value :: r2
      real(c_double), value :: r3
      real(c_double), value :: r4
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_voltage_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_wheatstone_voltage_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wheatstone_voltage_u(v_in, r1, r2, r3, &
      r4, out, detail) &
      bind(C, name="rm_circuits_wheatstone_voltage_u") result(status)
      import
      type(circuits_measured_t), value :: v_in
      type(circuits_measured_t), value :: r1
      type(circuits_measured_t), value :: r2
      type(circuits_measured_t), value :: r3
      type(circuits_measured_t), value :: r4
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wire_resistance(length_m, area_m2, resistivity_ohm_m, out, &
      detail) &
      bind(C, name="rm_circuits_wire_resistance") result(status)
      import
      real(c_double), value :: length_m
      real(c_double), value :: area_m2
      real(c_double), value :: resistivity_ohm_m
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wire_resistance_propagate(values, std_devs, correlation, out, &
      gradient, detail) &
      bind(C, name="rm_circuits_wire_resistance_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: gradient(*)
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wire_resistance_u(length_m, area_m2, resistivity_ohm_m, out, &
      detail) &
      bind(C, name="rm_circuits_wire_resistance_u") result(status)
      import
      type(circuits_measured_t), value :: length_m
      type(circuits_measured_t), value :: area_m2
      type(circuits_measured_t), value :: resistivity_ohm_m
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wire_voltage_drop(current_a, length_m, area_mm2, resistivity_ohm_m, &
      v_supply, circuit, out, detail) &
      bind(C, name="rm_circuits_wire_voltage_drop") result(status)
      import
      real(c_double), value :: current_a
      real(c_double), value :: length_m
      real(c_double), value :: area_mm2
      real(c_double), value :: resistivity_ohm_m
      real(c_double), value :: v_supply
      integer(c_int32_t), value :: circuit
      type(circuits_wire_voltage_drop_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wire_voltage_drop_u(current_a, length_m, area_mm2, resistivity_ohm_m, &
      v_supply, circuit, out, detail) &
      bind(C, name="rm_circuits_wire_voltage_drop_u") result(status)
      import
      type(circuits_measured_t), value :: current_a
      type(circuits_measured_t), value :: length_m
      type(circuits_measured_t), value :: area_mm2
      type(circuits_measured_t), value :: resistivity_ohm_m
      type(circuits_measured_t), value :: v_supply
      integer(c_int32_t), value :: circuit
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wye_to_delta(r_a, r_b, r_c, out, &
      detail) &
      bind(C, name="rm_circuits_wye_to_delta") result(status)
      import
      real(c_double), value :: r_a
      real(c_double), value :: r_b
      real(c_double), value :: r_c
      real(c_double), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wye_to_delta_propagate(values, std_devs, correlation, out, &
      jacobian, detail) &
      bind(C, name="rm_circuits_wye_to_delta_propagate") result(status)
      import
      real(c_double), intent(in) :: values(*)
      real(c_double), intent(in) :: std_devs(*)
      real(c_double), intent(in) :: correlation(*)
      type(circuits_uncertain_t), intent(out) :: out
      real(c_double), intent(out) :: jacobian
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
    function rm_circuits_wye_to_delta_u(r_a, r_b, r_c, out, &
      detail) &
      bind(C, name="rm_circuits_wye_to_delta_u") result(status)
      import
      type(circuits_measured_t), value :: r_a
      type(circuits_measured_t), value :: r_b
      type(circuits_measured_t), value :: r_c
      type(circuits_uncertain_t), intent(out) :: out
      type(c_ptr), value :: detail
      integer(c_int32_t) :: status
    end function
  end interface
  public :: rm_circuits_adc_code, rm_circuits_adc_voltage
  public :: rm_circuits_adc_voltage_propagate, rm_circuits_adc_voltage_u
  public :: rm_circuits_amplitude_ratio_from_db, rm_circuits_amplitude_ratio_from_db_propagate
  public :: rm_circuits_amplitude_ratio_from_db_u, rm_circuits_awg_area_mm2
  public :: rm_circuits_awg_diameter_mm, rm_circuits_awg_from_diameter_mm
  public :: rm_circuits_awg_from_diameter_mm_propagate, rm_circuits_awg_from_diameter_mm_u
  public :: rm_circuits_bandwidth_hz, rm_circuits_bandwidth_hz_propagate
  public :: rm_circuits_bandwidth_hz_u, rm_circuits_battery_life_h
  public :: rm_circuits_battery_life_h_propagate, rm_circuits_battery_life_h_u
  public :: rm_circuits_capacitor_energy_j, rm_circuits_capacitor_energy_j_propagate
  public :: rm_circuits_capacitor_energy_j_u, rm_circuits_capacitor_from_mark
  public :: rm_circuits_capacitors_parallel, rm_circuits_capacitors_parallel_u
  public :: rm_circuits_capacitors_series, rm_circuits_capacitors_series_u
  public :: rm_circuits_current_divider, rm_circuits_current_divider_propagate
  public :: rm_circuits_current_divider_u, rm_circuits_db_from_amplitude_ratio
  public :: rm_circuits_db_from_amplitude_ratio_propagate, rm_circuits_db_from_amplitude_ratio_u
  public :: rm_circuits_db_from_power_ratio, rm_circuits_db_from_power_ratio_propagate
  public :: rm_circuits_db_from_power_ratio_u, rm_circuits_dbm_from_watt
  public :: rm_circuits_dbm_from_watt_propagate, rm_circuits_dbm_from_watt_u
  public :: rm_circuits_delta_to_wye, rm_circuits_delta_to_wye_propagate
  public :: rm_circuits_delta_to_wye_u, rm_circuits_divider_best_pair
  public :: rm_circuits_divider_from_e_series, rm_circuits_e_series_above
  public :: rm_circuits_e_series_above_propagate, rm_circuits_e_series_above_u
  public :: rm_circuits_e_series_below, rm_circuits_e_series_below_propagate
  public :: rm_circuits_e_series_below_u, rm_circuits_e_series_values
  public :: rm_circuits_identity, rm_circuits_impedance_rlc_parallel
  public :: rm_circuits_impedance_rlc_parallel_propagate, rm_circuits_impedance_rlc_parallel_u
  public :: rm_circuits_impedance_rlc_series, rm_circuits_impedance_rlc_series_propagate
  public :: rm_circuits_impedance_rlc_series_u, rm_circuits_inductor_energy_j
  public :: rm_circuits_inductor_energy_j_propagate, rm_circuits_inductor_energy_j_u
  public :: rm_circuits_is_e_series, rm_circuits_lc_resonance_hz
  public :: rm_circuits_lc_resonance_hz_propagate, rm_circuits_lc_resonance_hz_u
  public :: rm_circuits_led_resistor, rm_circuits_led_resistor_from_e_series
  public :: rm_circuits_led_resistor_power_w, rm_circuits_led_resistor_power_w_propagate
  public :: rm_circuits_led_resistor_power_w_u, rm_circuits_led_resistor_propagate
  public :: rm_circuits_led_resistor_u, rm_circuits_nearest_e_series
  public :: rm_circuits_nearest_e_series_propagate, rm_circuits_nearest_e_series_u
  public :: rm_circuits_ohms_law_current, rm_circuits_ohms_law_current_propagate
  public :: rm_circuits_ohms_law_current_u, rm_circuits_ohms_law_resistance
  public :: rm_circuits_ohms_law_resistance_propagate, rm_circuits_ohms_law_resistance_u
  public :: rm_circuits_ohms_law_voltage, rm_circuits_ohms_law_voltage_propagate
  public :: rm_circuits_ohms_law_voltage_u, rm_circuits_opamp_bandwidth_hz
  public :: rm_circuits_opamp_bandwidth_hz_propagate, rm_circuits_opamp_bandwidth_hz_u
  public :: rm_circuits_opamp_gain_inverting, rm_circuits_opamp_gain_inverting_propagate
  public :: rm_circuits_opamp_gain_inverting_u, rm_circuits_opamp_gain_noninverting
  public :: rm_circuits_opamp_gain_noninverting_propagate, rm_circuits_opamp_gain_noninverting_u
  public :: rm_circuits_opamp_output_difference, rm_circuits_opamp_output_difference_propagate
  public :: rm_circuits_opamp_output_difference_u, rm_circuits_parallel
  public :: rm_circuits_parallel_exact, rm_circuits_parallel_u
  public :: rm_circuits_power_from_current, rm_circuits_power_from_current_propagate
  public :: rm_circuits_power_from_current_u, rm_circuits_power_from_voltage
  public :: rm_circuits_power_from_voltage_propagate, rm_circuits_power_from_voltage_u
  public :: rm_circuits_power_ratio_from_db, rm_circuits_power_ratio_from_db_propagate
  public :: rm_circuits_power_ratio_from_db_u, rm_circuits_quality_factor_parallel
  public :: rm_circuits_quality_factor_parallel_propagate, rm_circuits_quality_factor_parallel_u
  public :: rm_circuits_quality_factor_series, rm_circuits_quality_factor_series_propagate
  public :: rm_circuits_quality_factor_series_u, rm_circuits_rc_charge_voltage
  public :: rm_circuits_rc_charge_voltage_propagate, rm_circuits_rc_charge_voltage_u
  public :: rm_circuits_rc_cutoff_hz, rm_circuits_rc_cutoff_hz_propagate
  public :: rm_circuits_rc_cutoff_hz_u, rm_circuits_rc_discharge_voltage
  public :: rm_circuits_rc_discharge_voltage_propagate, rm_circuits_rc_discharge_voltage_u
  public :: rm_circuits_rc_highpass_gain, rm_circuits_rc_highpass_gain_propagate
  public :: rm_circuits_rc_highpass_gain_u, rm_circuits_rc_highpass_phase_rad
  public :: rm_circuits_rc_highpass_phase_rad_propagate, rm_circuits_rc_highpass_phase_rad_u
  public :: rm_circuits_rc_lowpass_gain, rm_circuits_rc_lowpass_gain_propagate
  public :: rm_circuits_rc_lowpass_gain_u, rm_circuits_rc_lowpass_phase_rad
  public :: rm_circuits_rc_lowpass_phase_rad_propagate, rm_circuits_rc_lowpass_phase_rad_u
  public :: rm_circuits_rc_pair_for_cutoff, rm_circuits_rc_time_constant
  public :: rm_circuits_rc_time_constant_propagate, rm_circuits_rc_time_constant_u
  public :: rm_circuits_rc_time_to_voltage, rm_circuits_rc_time_to_voltage_propagate
  public :: rm_circuits_rc_time_to_voltage_u, rm_circuits_reactance_capacitor
  public :: rm_circuits_reactance_capacitor_propagate, rm_circuits_reactance_capacitor_u
  public :: rm_circuits_reactance_inductor, rm_circuits_reactance_inductor_propagate
  public :: rm_circuits_reactance_inductor_u, rm_circuits_resistor_best_pair
  public :: rm_circuits_resistor_color_code, rm_circuits_resistor_color_code_propagate
  public :: rm_circuits_resistor_color_code_u, rm_circuits_resistor_from_colors
  public :: rm_circuits_resistor_from_mark, rm_circuits_rl_cutoff_hz
  public :: rm_circuits_rl_cutoff_hz_propagate, rm_circuits_rl_cutoff_hz_u
  public :: rm_circuits_rl_time_constant, rm_circuits_rl_time_constant_propagate
  public :: rm_circuits_rl_time_constant_u, rm_circuits_series
  public :: rm_circuits_series_tolerance_percent, rm_circuits_series_u
  public :: rm_circuits_timer_555_astable, rm_circuits_timer_555_astable_propagate
  public :: rm_circuits_timer_555_astable_u, rm_circuits_timer_555_monostable
  public :: rm_circuits_timer_555_monostable_propagate, rm_circuits_timer_555_monostable_u
  public :: rm_circuits_timer_555_parts, rm_circuits_tolerance
  public :: rm_circuits_voltage_divider, rm_circuits_voltage_divider_loaded
  public :: rm_circuits_voltage_divider_loaded_propagate, rm_circuits_voltage_divider_loaded_u
  public :: rm_circuits_voltage_divider_propagate, rm_circuits_voltage_divider_u
  public :: rm_circuits_watt_from_dbm, rm_circuits_watt_from_dbm_propagate
  public :: rm_circuits_watt_from_dbm_u, rm_circuits_wheatstone_unknown
  public :: rm_circuits_wheatstone_unknown_propagate, rm_circuits_wheatstone_unknown_u
  public :: rm_circuits_wheatstone_voltage, rm_circuits_wheatstone_voltage_propagate
  public :: rm_circuits_wheatstone_voltage_u, rm_circuits_wire_resistance
  public :: rm_circuits_wire_resistance_propagate, rm_circuits_wire_resistance_u
  public :: rm_circuits_wire_voltage_drop, rm_circuits_wire_voltage_drop_u
  public :: rm_circuits_wye_to_delta, rm_circuits_wye_to_delta_propagate
  public :: rm_circuits_wye_to_delta_u, circuits_amplitude_ratio_from_db
  public :: circuits_awg_from_diameter_mm, circuits_bandwidth_hz
  public :: circuits_battery_life_h, circuits_capacitor_energy_j
  public :: circuits_current_divider, circuits_db_from_amplitude_ratio
  public :: circuits_db_from_power_ratio, circuits_dbm_from_watt
  public :: circuits_delta_to_wye, circuits_identity
  public :: circuits_inductor_energy_j, circuits_lc_resonance_hz
  public :: circuits_led_resistor, circuits_led_resistor_power_w
  public :: circuits_ohms_law_current, circuits_ohms_law_resistance
  public :: circuits_ohms_law_voltage, circuits_opamp_bandwidth_hz
  public :: circuits_opamp_gain_inverting, circuits_opamp_gain_noninverting
  public :: circuits_opamp_output_difference, circuits_power_from_current
  public :: circuits_power_from_voltage, circuits_power_ratio_from_db
  public :: circuits_quality_factor_parallel, circuits_quality_factor_series
  public :: circuits_rc_charge_voltage, circuits_rc_cutoff_hz
  public :: circuits_rc_discharge_voltage, circuits_rc_highpass_gain
  public :: circuits_rc_highpass_phase_rad, circuits_rc_lowpass_gain
  public :: circuits_rc_lowpass_phase_rad, circuits_rc_time_constant
  public :: circuits_rc_time_to_voltage, circuits_reactance_capacitor
  public :: circuits_reactance_inductor, circuits_rl_cutoff_hz
  public :: circuits_rl_time_constant, circuits_timer_555_monostable
  public :: circuits_voltage_divider, circuits_voltage_divider_loaded
  public :: circuits_watt_from_dbm, circuits_wheatstone_unknown
  public :: circuits_wheatstone_voltage, circuits_wire_resistance
  public :: circuits_wye_to_delta

contains

  subroutine circuits_amplitude_ratio_from_db(db, out, status)
    !! Plain call of rm_circuits_amplitude_ratio_from_db. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: db
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_amplitude_ratio_from_db(db, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_awg_from_diameter_mm(diameter_mm, out, status)
    !! Plain call of rm_circuits_awg_from_diameter_mm. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: diameter_mm
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_awg_from_diameter_mm(diameter_mm, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_bandwidth_hz(center_hz, q, out, status)
    !! Plain call of rm_circuits_bandwidth_hz. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: center_hz
    real(c_double), intent(in) :: q
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_bandwidth_hz(center_hz, q, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_battery_life_h(capacity_ah, current_a, out, status)
    !! Plain call of rm_circuits_battery_life_h. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: capacity_ah
    real(c_double), intent(in) :: current_a
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_battery_life_h(capacity_ah, current_a, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_capacitor_energy_j(capacitance_f, voltage, out, status)
    !! Plain call of rm_circuits_capacitor_energy_j. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: capacitance_f
    real(c_double), intent(in) :: voltage
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_capacitor_energy_j(capacitance_f, voltage, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_current_divider(i_in, r_branch, r_other, out, status)
    !! Plain call of rm_circuits_current_divider. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: i_in
    real(c_double), intent(in) :: r_branch
    real(c_double), intent(in) :: r_other
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_current_divider(i_in, r_branch, r_other, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_db_from_amplitude_ratio(ratio, out, status)
    !! Plain call of rm_circuits_db_from_amplitude_ratio. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: ratio
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_db_from_amplitude_ratio(ratio, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_db_from_power_ratio(ratio, out, status)
    !! Plain call of rm_circuits_db_from_power_ratio. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: ratio
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_db_from_power_ratio(ratio, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_dbm_from_watt(watt, out, status)
    !! Plain call of rm_circuits_dbm_from_watt. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: watt
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_dbm_from_watt(watt, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_delta_to_wye(r_ab, r_bc, r_ca, out, status)
    !! Plain call of rm_circuits_delta_to_wye. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r_ab
    real(c_double), intent(in) :: r_bc
    real(c_double), intent(in) :: r_ca
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_delta_to_wye(r_ab, r_bc, r_ca, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_identity(value, out, status)
    !! Plain call of rm_circuits_identity. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: value
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_identity(value, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_inductor_energy_j(inductance_h, current, out, status)
    !! Plain call of rm_circuits_inductor_energy_j. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(in) :: current
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_inductor_energy_j(inductance_h, current, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_lc_resonance_hz(inductance_h, capacitance_f, out, status)
    !! Plain call of rm_circuits_lc_resonance_hz. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(in) :: capacitance_f
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_lc_resonance_hz(inductance_h, capacitance_f, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_led_resistor(v_supply, v_forward, current_a, out, status)
    !! Plain call of rm_circuits_led_resistor. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_supply
    real(c_double), intent(in) :: v_forward
    real(c_double), intent(in) :: current_a
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_led_resistor(v_supply, v_forward, current_a, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_led_resistor_power_w(v_supply, v_forward, current_a, out, status)
    !! Plain call of rm_circuits_led_resistor_power_w. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_supply
    real(c_double), intent(in) :: v_forward
    real(c_double), intent(in) :: current_a
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_led_resistor_power_w(v_supply, v_forward, current_a, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_ohms_law_current(voltage, resistance, out, status)
    !! Plain call of rm_circuits_ohms_law_current. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: voltage
    real(c_double), intent(in) :: resistance
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_ohms_law_current(voltage, resistance, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_ohms_law_resistance(voltage, current, out, status)
    !! Plain call of rm_circuits_ohms_law_resistance. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: voltage
    real(c_double), intent(in) :: current
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_ohms_law_resistance(voltage, current, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_ohms_law_voltage(current, resistance, out, status)
    !! Plain call of rm_circuits_ohms_law_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: current
    real(c_double), intent(in) :: resistance
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_ohms_law_voltage(current, resistance, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain, out, status)
    !! Plain call of rm_circuits_opamp_bandwidth_hz. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: gain_bandwidth_hz
    real(c_double), intent(in) :: noise_gain
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_opamp_gain_inverting(r_f, r_in, out, status)
    !! Plain call of rm_circuits_opamp_gain_inverting. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r_f
    real(c_double), intent(in) :: r_in
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_opamp_gain_inverting(r_f, r_in, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_opamp_gain_noninverting(r_f, r_g, out, status)
    !! Plain call of rm_circuits_opamp_gain_noninverting. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r_f
    real(c_double), intent(in) :: r_g
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_opamp_gain_noninverting(r_f, r_g, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_opamp_output_difference(gain, v_plus, v_minus, out, status)
    !! Plain call of rm_circuits_opamp_output_difference. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: gain
    real(c_double), intent(in) :: v_plus
    real(c_double), intent(in) :: v_minus
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_opamp_output_difference(gain, v_plus, v_minus, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_power_from_current(current, resistance, out, status)
    !! Plain call of rm_circuits_power_from_current. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: current
    real(c_double), intent(in) :: resistance
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_power_from_current(current, resistance, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_power_from_voltage(voltage, resistance, out, status)
    !! Plain call of rm_circuits_power_from_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: voltage
    real(c_double), intent(in) :: resistance
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_power_from_voltage(voltage, resistance, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_power_ratio_from_db(db, out, status)
    !! Plain call of rm_circuits_power_ratio_from_db. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: db
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_power_ratio_from_db(db, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_quality_factor_parallel(r, inductance_h, capacitance_f, out, status)
    !! Plain call of rm_circuits_quality_factor_parallel. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(in) :: capacitance_f
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_quality_factor_parallel(r, inductance_h, capacitance_f, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_quality_factor_series(r, inductance_h, capacitance_f, out, status)
    !! Plain call of rm_circuits_quality_factor_series. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(in) :: capacitance_f
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_quality_factor_series(r, inductance_h, capacitance_f, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_charge_voltage(v_in, r, c, time_s, out, status)
    !! Plain call of rm_circuits_rc_charge_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_in
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(in) :: time_s
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_charge_voltage(v_in, r, c, time_s, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_cutoff_hz(r, c, out, status)
    !! Plain call of rm_circuits_rc_cutoff_hz. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_cutoff_hz(r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_discharge_voltage(v_start, r, c, time_s, out, status)
    !! Plain call of rm_circuits_rc_discharge_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_start
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(in) :: time_s
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_discharge_voltage(v_start, r, c, time_s, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_highpass_gain(frequency_hz, r, c, out, status)
    !! Plain call of rm_circuits_rc_highpass_gain. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_highpass_gain(frequency_hz, r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_highpass_phase_rad(frequency_hz, r, c, out, status)
    !! Plain call of rm_circuits_rc_highpass_phase_rad. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_highpass_phase_rad(frequency_hz, r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_lowpass_gain(frequency_hz, r, c, out, status)
    !! Plain call of rm_circuits_rc_lowpass_gain. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_lowpass_gain(frequency_hz, r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_lowpass_phase_rad(frequency_hz, r, c, out, status)
    !! Plain call of rm_circuits_rc_lowpass_phase_rad. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_lowpass_phase_rad(frequency_hz, r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_time_constant(r, c, out, status)
    !! Plain call of rm_circuits_rc_time_constant. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_time_constant(r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rc_time_to_voltage(v_in, r, c, v_target, out, status)
    !! Plain call of rm_circuits_rc_time_to_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_in
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(in) :: v_target
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rc_time_to_voltage(v_in, r, c, v_target, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_reactance_capacitor(frequency_hz, capacitance_f, out, status)
    !! Plain call of rm_circuits_reactance_capacitor. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: capacitance_f
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_reactance_capacitor(frequency_hz, capacitance_f, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_reactance_inductor(frequency_hz, inductance_h, out, status)
    !! Plain call of rm_circuits_reactance_inductor. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: frequency_hz
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_reactance_inductor(frequency_hz, inductance_h, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rl_cutoff_hz(r, inductance_h, out, status)
    !! Plain call of rm_circuits_rl_cutoff_hz. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rl_cutoff_hz(r, inductance_h, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_rl_time_constant(inductance_h, r, out, status)
    !! Plain call of rm_circuits_rl_time_constant. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: inductance_h
    real(c_double), intent(in) :: r
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_rl_time_constant(inductance_h, r, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_timer_555_monostable(r, c, out, status)
    !! Plain call of rm_circuits_timer_555_monostable. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r
    real(c_double), intent(in) :: c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_timer_555_monostable(r, c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_voltage_divider(v_in, r_top, r_bottom, out, status)
    !! Plain call of rm_circuits_voltage_divider. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_in
    real(c_double), intent(in) :: r_top
    real(c_double), intent(in) :: r_bottom
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_voltage_divider(v_in, r_top, r_bottom, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_voltage_divider_loaded(v_in, r_top, r_bottom, r_load, out, status)
    !! Plain call of rm_circuits_voltage_divider_loaded. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_in
    real(c_double), intent(in) :: r_top
    real(c_double), intent(in) :: r_bottom
    real(c_double), intent(in) :: r_load
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_voltage_divider_loaded(v_in, r_top, r_bottom, r_load, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_watt_from_dbm(dbm, out, status)
    !! Plain call of rm_circuits_watt_from_dbm. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: dbm
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_watt_from_dbm(dbm, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_wheatstone_unknown(r1, r2, r3, out, status)
    !! Plain call of rm_circuits_wheatstone_unknown. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r1
    real(c_double), intent(in) :: r2
    real(c_double), intent(in) :: r3
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_wheatstone_unknown(r1, r2, r3, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_wheatstone_voltage(v_in, r1, r2, r3, r4, out, status)
    !! Plain call of rm_circuits_wheatstone_voltage. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: v_in
    real(c_double), intent(in) :: r1
    real(c_double), intent(in) :: r2
    real(c_double), intent(in) :: r3
    real(c_double), intent(in) :: r4
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_wheatstone_voltage(v_in, r1, r2, r3, r4, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_wire_resistance(length_m, area_m2, resistivity_ohm_m, out, status)
    !! Plain call of rm_circuits_wire_resistance. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: length_m
    real(c_double), intent(in) :: area_m2
    real(c_double), intent(in) :: resistivity_ohm_m
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_wire_resistance(length_m, area_m2, resistivity_ohm_m, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

  subroutine circuits_wye_to_delta(r_a, r_b, r_c, out, status)
    !! Plain call of rm_circuits_wye_to_delta. On an error `out` is unchanged and `status` is not 0.
    real(c_double), intent(in) :: r_a
    real(c_double), intent(in) :: r_b
    real(c_double), intent(in) :: r_c
    real(c_double), intent(inout) :: out
    integer(c_int32_t), intent(out) :: status
    real(c_double) :: result
    result = out
    status = rm_circuits_wye_to_delta(r_a, r_b, r_c, result, c_null_ptr)
    if (status == CIRCUITS_OK) out = result
  end subroutine

end module ricemath_circuits
