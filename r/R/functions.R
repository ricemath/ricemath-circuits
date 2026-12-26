# One R function for each C function. Written by tools/gen_r.py. Do not edit by hand.

#' Calls `rm_circuits_adc_code` of the C library.
#'
#' Units: V, V, none -> code.
#' Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.
#' @return a whole number.
#' @export
adc_code <- function(v_in, v_ref, bits) {
  .Call(C_rm_adc_code, v_in, v_ref, bits)
}

#' Calls `rm_circuits_adc_voltage` of the C library.
#'
#' Units: code, V, none -> V.
#' Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
#' @return a number.
#' @export
adc_voltage <- function(code, v_ref, bits) {
  .Call(C_rm_adc_voltage, code, v_ref, bits)
}

#' Calls `rm_circuits_adc_voltage_propagate` of the C library.
#'
#' Units: code, V, none -> V.
#' Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
adc_voltage_propagate <- function(code, bits, values, std_devs, correlation = NULL) {
  .Call(C_rm_adc_voltage_propagate, code, bits, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_adc_voltage_u` of the C library.
#'
#' Units: code, V, none -> V.
#' Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
adc_voltage_u <- function(code, v_ref, bits) {
  .Call(C_rm_adc_voltage_u, code, v_ref, bits)
}

#' Calls `rm_circuits_amplitude_ratio_from_db` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return a number.
#' @export
amplitude_ratio_from_db <- function(db) {
  .Call(C_rm_amplitude_ratio_from_db, db)
}

#' Calls `rm_circuits_amplitude_ratio_from_db_propagate` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
amplitude_ratio_from_db_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_amplitude_ratio_from_db_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_amplitude_ratio_from_db_u` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
amplitude_ratio_from_db_u <- function(db) {
  .Call(C_rm_amplitude_ratio_from_db_u, db)
}

#' Calls `rm_circuits_awg_area_mm2` of the C library.
#'
#' Units: mm^2.
#' Valid input: gauge from -3 (4/0) to 60.
#' @return a number.
#' @export
awg_area_mm2 <- function(gauge) {
  .Call(C_rm_awg_area_mm2, gauge)
}

#' Calls `rm_circuits_awg_diameter_mm` of the C library.
#'
#' Units: mm.
#' Valid input: gauge from -3 (4/0) to 60.
#' @return a number.
#' @export
awg_diameter_mm <- function(gauge) {
  .Call(C_rm_awg_diameter_mm, gauge)
}

#' Calls `rm_circuits_awg_from_diameter_mm` of the C library.
#'
#' Units: mm in, gauge number out.
#' Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
#' @return a number.
#' @export
awg_from_diameter_mm <- function(diameter_mm) {
  .Call(C_rm_awg_from_diameter_mm, diameter_mm)
}

#' Calls `rm_circuits_awg_from_diameter_mm_propagate` of the C library.
#'
#' Units: mm in, gauge number out.
#' Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
awg_from_diameter_mm_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_awg_from_diameter_mm_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_awg_from_diameter_mm_u` of the C library.
#'
#' Units: mm in, gauge number out.
#' Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
awg_from_diameter_mm_u <- function(diameter_mm) {
  .Call(C_rm_awg_from_diameter_mm_u, diameter_mm)
}

#' Calls `rm_circuits_bandwidth_hz` of the C library.
#'
#' Units: Hz, number -> Hz.
#' Valid input: both finite and above 0.
#' @return a number.
#' @export
bandwidth_hz <- function(center_hz, q) {
  .Call(C_rm_bandwidth_hz, center_hz, q)
}

#' Calls `rm_circuits_bandwidth_hz_propagate` of the C library.
#'
#' Units: Hz, number -> Hz.
#' Valid input: both finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
bandwidth_hz_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_bandwidth_hz_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_bandwidth_hz_u` of the C library.
#'
#' Units: Hz, number -> Hz.
#' Valid input: both finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
bandwidth_hz_u <- function(center_hz, q) {
  .Call(C_rm_bandwidth_hz_u, center_hz, q)
}

#' Calls `rm_circuits_battery_life_h` of the C library.
#'
#' Units: Ah, A -> h.
#' Valid input: both above 0.
#' @return a number.
#' @export
battery_life_h <- function(capacity_ah, current_a) {
  .Call(C_rm_battery_life_h, capacity_ah, current_a)
}

#' Calls `rm_circuits_battery_life_h_propagate` of the C library.
#'
#' Units: Ah, A -> h.
#' Valid input: both above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
battery_life_h_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_battery_life_h_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_battery_life_h_u` of the C library.
#'
#' Units: Ah, A -> h.
#' Valid input: both above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
battery_life_h_u <- function(capacity_ah, current_a) {
  .Call(C_rm_battery_life_h_u, capacity_ah, current_a)
}

#' Calls `rm_circuits_capacitor_energy_j` of the C library.
#'
#' Units: F, V -> J.
#' Valid input: capacitance finite and not negative; voltage finite.
#' @return a number.
#' @export
capacitor_energy_j <- function(capacitance_f, voltage) {
  .Call(C_rm_capacitor_energy_j, capacitance_f, voltage)
}

#' Calls `rm_circuits_capacitor_energy_j_propagate` of the C library.
#'
#' Units: F, V -> J.
#' Valid input: capacitance finite and not negative; voltage finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
capacitor_energy_j_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_capacitor_energy_j_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_capacitor_energy_j_u` of the C library.
#'
#' Units: F, V -> J.
#' Valid input: capacitance finite and not negative; voltage finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
capacitor_energy_j_u <- function(capacitance_f, voltage) {
  .Call(C_rm_capacitor_energy_j_u, capacitance_f, voltage)
}

#' Calls `rm_circuits_capacitor_from_mark` of the C library.
#'
#' Units: picofarad.
#' Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.
#' @return a number.
#' @export
capacitor_from_mark <- function(text) {
  .Call(C_rm_capacitor_from_mark, text)
}

#' Calls `rm_circuits_capacitors_parallel` of the C library.
#'
#' Units: farad.
#' Valid input: at least one value; each finite and not negative.
#' @return a number.
#' @export
capacitors_parallel <- function(values) {
  .Call(C_rm_capacitors_parallel, values)
}

#' Calls `rm_circuits_capacitors_parallel_u` of the C library.
#'
#' Units: farad.
#' Valid input: at least one value; each finite and not negative.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
capacitors_parallel_u <- function(values) {
  .Call(C_rm_capacitors_parallel_u, values)
}

#' Calls `rm_circuits_capacitors_series` of the C library.
#'
#' Units: farad.
#' Valid input: at least one value; each finite and above 0.
#' @return a number.
#' @export
capacitors_series <- function(values) {
  .Call(C_rm_capacitors_series, values)
}

#' Calls `rm_circuits_capacitors_series_u` of the C library.
#'
#' Units: farad.
#' Valid input: at least one value; each finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
capacitors_series_u <- function(values) {
  .Call(C_rm_capacitors_series_u, values)
}

#' Calls `rm_circuits_current_divider` of the C library.
#'
#' Units: A, ohm, ohm -> A.
#' Valid input: i_in finite; resistances finite, not negative, not both 0.
#' @return a number.
#' @export
current_divider <- function(i_in, r_branch, r_other) {
  .Call(C_rm_current_divider, i_in, r_branch, r_other)
}

#' Calls `rm_circuits_current_divider_propagate` of the C library.
#'
#' Units: A, ohm, ohm -> A.
#' Valid input: i_in finite; resistances finite, not negative, not both 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
current_divider_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_current_divider_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_current_divider_u` of the C library.
#'
#' Units: A, ohm, ohm -> A.
#' Valid input: i_in finite; resistances finite, not negative, not both 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
current_divider_u <- function(i_in, r_branch, r_other) {
  .Call(C_rm_current_divider_u, i_in, r_branch, r_other)
}

#' Calls `rm_circuits_db_from_amplitude_ratio` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return a number.
#' @export
db_from_amplitude_ratio <- function(ratio) {
  .Call(C_rm_db_from_amplitude_ratio, ratio)
}

#' Calls `rm_circuits_db_from_amplitude_ratio_propagate` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
db_from_amplitude_ratio_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_db_from_amplitude_ratio_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_db_from_amplitude_ratio_u` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
db_from_amplitude_ratio_u <- function(ratio) {
  .Call(C_rm_db_from_amplitude_ratio_u, ratio)
}

#' Calls `rm_circuits_db_from_power_ratio` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return a number.
#' @export
db_from_power_ratio <- function(ratio) {
  .Call(C_rm_db_from_power_ratio, ratio)
}

#' Calls `rm_circuits_db_from_power_ratio_propagate` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
db_from_power_ratio_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_db_from_power_ratio_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_db_from_power_ratio_u` of the C library.
#'
#' Units: none -> dB.
#' Valid input: ratio above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
db_from_power_ratio_u <- function(ratio) {
  .Call(C_rm_db_from_power_ratio_u, ratio)
}

#' Calls `rm_circuits_dbm_from_watt` of the C library.
#'
#' Units: W -> dBm.
#' Valid input: watt above 0.
#' @return a number.
#' @export
dbm_from_watt <- function(watt) {
  .Call(C_rm_dbm_from_watt, watt)
}

#' Calls `rm_circuits_dbm_from_watt_propagate` of the C library.
#'
#' Units: W -> dBm.
#' Valid input: watt above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
dbm_from_watt_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_dbm_from_watt_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_dbm_from_watt_u` of the C library.
#'
#' Units: W -> dBm.
#' Valid input: watt above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
dbm_from_watt_u <- function(watt) {
  .Call(C_rm_dbm_from_watt_u, watt)
}

#' Calls `rm_circuits_delta_to_wye` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a numeric vector.
#' @export
delta_to_wye <- function(r_ab, r_bc, r_ca) {
  .Call(C_rm_delta_to_wye, r_ab, r_bc, r_ca)
}

#' Calls `rm_circuits_delta_to_wye_propagate` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector.
#' @export
delta_to_wye_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_delta_to_wye_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_delta_to_wye_u` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a list of list(value, std_dev, warning).
#' @export
delta_to_wye_u <- function(r_ab, r_bc, r_ca) {
  .Call(C_rm_delta_to_wye_u, r_ab, r_bc, r_ca)
}

#' Calls `rm_circuits_divider_best_pair` of the C library.
#'
#' Units: ohm.
#' Valid input: ratio above 0 and below 1; 0 < total_min <= total_max <= 1e15.
#' @return a named list: top: a number; bottom: a number.
#' @export
divider_best_pair <- function(ratio, series, total_min, total_max) {
  .Call(C_rm_divider_best_pair, ratio, series, total_min, total_max)
}

#' Calls `rm_circuits_divider_from_e_series` of the C library.
#'
#' Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source).
#' Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 < total_min <= total_max <= 1e15.
#' @return c(r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm).
#' @export
divider_from_e_series <- function(v_in, v_out, series, total_min, total_max) {
  .Call(C_rm_divider_from_e_series, v_in, v_out, series, total_min, total_max)
}

#' Calls `rm_circuits_e_series_above` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a number.
#' @export
e_series_above <- function(value, series) {
  .Call(C_rm_e_series_above, value, series)
}

#' Calls `rm_circuits_e_series_above_propagate` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
e_series_above_propagate <- function(series, values, std_devs, correlation = NULL) {
  .Call(C_rm_e_series_above_propagate, series, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_e_series_above_u` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
e_series_above_u <- function(value, series) {
  .Call(C_rm_e_series_above_u, value, series)
}

#' Calls `rm_circuits_e_series_below` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a number.
#' @export
e_series_below <- function(value, series) {
  .Call(C_rm_e_series_below, value, series)
}

#' Calls `rm_circuits_e_series_below_propagate` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
e_series_below_propagate <- function(series, values, std_devs, correlation = NULL) {
  .Call(C_rm_e_series_below_propagate, series, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_e_series_below_u` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
e_series_below_u <- function(value, series) {
  .Call(C_rm_e_series_below_u, value, series)
}

#' Calls `rm_circuits_e_series_values` of the C library.
#'
#' Units: mantissa times 100 (no unit).
#' Valid input: every Series.
#' @return an integer vector.
#' @export
e_series_values <- function(series) {
  .Call(C_rm_e_series_values, series)
}

#' Calls `rm_circuits_identity` of the C library.
#'
#' @return a number.
#' @export
circuits_identity <- function(value) {
  .Call(C_rm_identity, value)
}

#' Calls `rm_circuits_impedance_rlc_parallel` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: all four above 0.
#' @return a complex number (real, imag).
#' @export
impedance_rlc_parallel <- function(frequency_hz, r, inductance_h, capacitance_f) {
  .Call(C_rm_impedance_rlc_parallel, frequency_hz, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_impedance_rlc_parallel_propagate` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: all four above 0.
#' @return a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector.
#' @export
impedance_rlc_parallel_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_impedance_rlc_parallel_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_impedance_rlc_parallel_u` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: all four above 0.
#' @return a list of list(value, std_dev, warning).
#' @export
impedance_rlc_parallel_u <- function(frequency_hz, r, inductance_h, capacitance_f) {
  .Call(C_rm_impedance_rlc_parallel_u, frequency_hz, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_impedance_rlc_series` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: frequency and capacitance above 0; r and inductance not negative.
#' @return a complex number (real, imag).
#' @export
impedance_rlc_series <- function(frequency_hz, r, inductance_h, capacitance_f) {
  .Call(C_rm_impedance_rlc_series, frequency_hz, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_impedance_rlc_series_propagate` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: frequency and capacitance above 0; r and inductance not negative.
#' @return a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector.
#' @export
impedance_rlc_series_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_impedance_rlc_series_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_impedance_rlc_series_u` of the C library.
#'
#' Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
#' Valid input: frequency and capacitance above 0; r and inductance not negative.
#' @return a list of list(value, std_dev, warning).
#' @export
impedance_rlc_series_u <- function(frequency_hz, r, inductance_h, capacitance_f) {
  .Call(C_rm_impedance_rlc_series_u, frequency_hz, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_inductor_energy_j` of the C library.
#'
#' Units: H, A -> J.
#' Valid input: inductance finite and not negative; current finite.
#' @return a number.
#' @export
inductor_energy_j <- function(inductance_h, current) {
  .Call(C_rm_inductor_energy_j, inductance_h, current)
}

#' Calls `rm_circuits_inductor_energy_j_propagate` of the C library.
#'
#' Units: H, A -> J.
#' Valid input: inductance finite and not negative; current finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
inductor_energy_j_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_inductor_energy_j_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_inductor_energy_j_u` of the C library.
#'
#' Units: H, A -> J.
#' Valid input: inductance finite and not negative; current finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
inductor_energy_j_u <- function(inductance_h, current) {
  .Call(C_rm_inductor_energy_j_u, inductance_h, current)
}

#' Calls `rm_circuits_is_e_series` of the C library.
#'
#' Units: any unit.
#' Valid input: any f64; false outside 1e-12 to 1e15.
#' @return TRUE or FALSE.
#' @export
is_e_series <- function(value, series) {
  .Call(C_rm_is_e_series, value, series)
}

#' Calls `rm_circuits_lc_resonance_hz` of the C library.
#'
#' Units: H, F -> Hz.
#' Valid input: both finite and above 0.
#' @return a number.
#' @export
lc_resonance_hz <- function(inductance_h, capacitance_f) {
  .Call(C_rm_lc_resonance_hz, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_lc_resonance_hz_propagate` of the C library.
#'
#' Units: H, F -> Hz.
#' Valid input: both finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
lc_resonance_hz_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_lc_resonance_hz_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_lc_resonance_hz_u` of the C library.
#'
#' Units: H, F -> Hz.
#' Valid input: both finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
lc_resonance_hz_u <- function(inductance_h, capacitance_f) {
  .Call(C_rm_lc_resonance_hz_u, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_led_resistor` of the C library.
#'
#' Units: V, V, A -> ohm.
#' Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
#' @return a number.
#' @export
led_resistor <- function(v_supply, v_forward, current_a) {
  .Call(C_rm_led_resistor, v_supply, v_forward, current_a)
}

#' Calls `rm_circuits_led_resistor_from_e_series` of the C library.
#'
#' Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio.
#' Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply.
#' @return c(exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency).
#' @export
led_resistor_from_e_series <- function(v_supply, v_forward, current_a, leds_in_series, series) {
  .Call(C_rm_led_resistor_from_e_series, v_supply, v_forward, current_a, leds_in_series, series)
}

#' Calls `rm_circuits_led_resistor_power_w` of the C library.
#'
#' Units: V, V, A -> W.
#' Valid input: as led_resistor.
#' @return a number.
#' @export
led_resistor_power_w <- function(v_supply, v_forward, current_a) {
  .Call(C_rm_led_resistor_power_w, v_supply, v_forward, current_a)
}

#' Calls `rm_circuits_led_resistor_power_w_propagate` of the C library.
#'
#' Units: V, V, A -> W.
#' Valid input: as led_resistor.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
led_resistor_power_w_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_led_resistor_power_w_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_led_resistor_power_w_u` of the C library.
#'
#' Units: V, V, A -> W.
#' Valid input: as led_resistor.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
led_resistor_power_w_u <- function(v_supply, v_forward, current_a) {
  .Call(C_rm_led_resistor_power_w_u, v_supply, v_forward, current_a)
}

#' Calls `rm_circuits_led_resistor_propagate` of the C library.
#'
#' Units: V, V, A -> ohm.
#' Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
led_resistor_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_led_resistor_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_led_resistor_u` of the C library.
#'
#' Units: V, V, A -> ohm.
#' Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
led_resistor_u <- function(v_supply, v_forward, current_a) {
  .Call(C_rm_led_resistor_u, v_supply, v_forward, current_a)
}

#' Calls `rm_circuits_nearest_e_series` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a number.
#' @export
nearest_e_series <- function(value, series) {
  .Call(C_rm_nearest_e_series, value, series)
}

#' Calls `rm_circuits_nearest_e_series_propagate` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
nearest_e_series_propagate <- function(series, values, std_devs, correlation = NULL) {
  .Call(C_rm_nearest_e_series_propagate, series, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_nearest_e_series_u` of the C library.
#'
#' Units: any unit of the part (ohm, farad, ...).
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
nearest_e_series_u <- function(value, series) {
  .Call(C_rm_nearest_e_series_u, value, series)
}

#' Calls `rm_circuits_ohms_law_current` of the C library.
#'
#' Units: V, ohm -> A.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return a number.
#' @export
ohms_law_current <- function(voltage, resistance) {
  .Call(C_rm_ohms_law_current, voltage, resistance)
}

#' Calls `rm_circuits_ohms_law_current_propagate` of the C library.
#'
#' Units: V, ohm -> A.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
ohms_law_current_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_ohms_law_current_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_ohms_law_current_u` of the C library.
#'
#' Units: V, ohm -> A.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
ohms_law_current_u <- function(voltage, resistance) {
  .Call(C_rm_ohms_law_current_u, voltage, resistance)
}

#' Calls `rm_circuits_ohms_law_resistance` of the C library.
#'
#' Units: V, A -> ohm.
#' Valid input: voltage finite; current finite and above 0.
#' @return a number.
#' @export
ohms_law_resistance <- function(voltage, current) {
  .Call(C_rm_ohms_law_resistance, voltage, current)
}

#' Calls `rm_circuits_ohms_law_resistance_propagate` of the C library.
#'
#' Units: V, A -> ohm.
#' Valid input: voltage finite; current finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
ohms_law_resistance_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_ohms_law_resistance_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_ohms_law_resistance_u` of the C library.
#'
#' Units: V, A -> ohm.
#' Valid input: voltage finite; current finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
ohms_law_resistance_u <- function(voltage, current) {
  .Call(C_rm_ohms_law_resistance_u, voltage, current)
}

#' Calls `rm_circuits_ohms_law_voltage` of the C library.
#'
#' Units: A, ohm -> V.
#' Valid input: current finite; resistance finite and not negative; result finite.
#' @return a number.
#' @export
ohms_law_voltage <- function(current, resistance) {
  .Call(C_rm_ohms_law_voltage, current, resistance)
}

#' Calls `rm_circuits_ohms_law_voltage_propagate` of the C library.
#'
#' Units: A, ohm -> V.
#' Valid input: current finite; resistance finite and not negative; result finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
ohms_law_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_ohms_law_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_ohms_law_voltage_u` of the C library.
#'
#' Units: A, ohm -> V.
#' Valid input: current finite; resistance finite and not negative; result finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
ohms_law_voltage_u <- function(current, resistance) {
  .Call(C_rm_ohms_law_voltage_u, current, resistance)
}

#' Calls `rm_circuits_opamp_bandwidth_hz` of the C library.
#'
#' Units: Hz, none -> Hz.
#' Valid input: both above 0.
#' @return a number.
#' @export
opamp_bandwidth_hz <- function(gain_bandwidth_hz, noise_gain) {
  .Call(C_rm_opamp_bandwidth_hz, gain_bandwidth_hz, noise_gain)
}

#' Calls `rm_circuits_opamp_bandwidth_hz_propagate` of the C library.
#'
#' Units: Hz, none -> Hz.
#' Valid input: both above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
opamp_bandwidth_hz_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_opamp_bandwidth_hz_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_opamp_bandwidth_hz_u` of the C library.
#'
#' Units: Hz, none -> Hz.
#' Valid input: both above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
opamp_bandwidth_hz_u <- function(gain_bandwidth_hz, noise_gain) {
  .Call(C_rm_opamp_bandwidth_hz_u, gain_bandwidth_hz, noise_gain)
}

#' Calls `rm_circuits_opamp_gain_inverting` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_in above 0.
#' @return a number.
#' @export
opamp_gain_inverting <- function(r_f, r_in) {
  .Call(C_rm_opamp_gain_inverting, r_f, r_in)
}

#' Calls `rm_circuits_opamp_gain_inverting_propagate` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_in above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
opamp_gain_inverting_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_opamp_gain_inverting_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_opamp_gain_inverting_u` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_in above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
opamp_gain_inverting_u <- function(r_f, r_in) {
  .Call(C_rm_opamp_gain_inverting_u, r_f, r_in)
}

#' Calls `rm_circuits_opamp_gain_noninverting` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_g above 0.
#' @return a number.
#' @export
opamp_gain_noninverting <- function(r_f, r_g) {
  .Call(C_rm_opamp_gain_noninverting, r_f, r_g)
}

#' Calls `rm_circuits_opamp_gain_noninverting_propagate` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_g above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
opamp_gain_noninverting_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_opamp_gain_noninverting_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_opamp_gain_noninverting_u` of the C library.
#'
#' Units: ohm, ohm -> none.
#' Valid input: r_f not negative; r_g above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
opamp_gain_noninverting_u <- function(r_f, r_g) {
  .Call(C_rm_opamp_gain_noninverting_u, r_f, r_g)
}

#' Calls `rm_circuits_opamp_output_difference` of the C library.
#'
#' Units: none, V, V -> V.
#' Valid input: all finite; result finite.
#' @return a number.
#' @export
opamp_output_difference <- function(gain, v_plus, v_minus) {
  .Call(C_rm_opamp_output_difference, gain, v_plus, v_minus)
}

#' Calls `rm_circuits_opamp_output_difference_propagate` of the C library.
#'
#' Units: none, V, V -> V.
#' Valid input: all finite; result finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
opamp_output_difference_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_opamp_output_difference_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_opamp_output_difference_u` of the C library.
#'
#' Units: none, V, V -> V.
#' Valid input: all finite; result finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
opamp_output_difference_u <- function(gain, v_plus, v_minus) {
  .Call(C_rm_opamp_output_difference_u, gain, v_plus, v_minus)
}

#' Calls `rm_circuits_parallel` of the C library.
#'
#' Units: ohm.
#' Valid input: at least one value; each finite and above 0.
#' @return a number.
#' @export
parallel <- function(values) {
  .Call(C_rm_parallel, values)
}

#' Calls `rm_circuits_parallel_exact` of the C library.
#'
#' Units: any unit of the integers -> (numerator, denominator).
#' Valid input: at least one value; each above 0; the fraction fits in u64.
#' @return list(numerator, denominator), the exact value as a fraction.
#' @export
parallel_exact <- function(values) {
  .Call(C_rm_parallel_exact, values)
}

#' Calls `rm_circuits_parallel_u` of the C library.
#'
#' Units: ohm.
#' Valid input: at least one value; each finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
parallel_u <- function(values) {
  .Call(C_rm_parallel_u, values)
}

#' Calls `rm_circuits_power_from_current` of the C library.
#'
#' Units: A, ohm -> W.
#' Valid input: current finite; resistance finite and not negative.
#' @return a number.
#' @export
power_from_current <- function(current, resistance) {
  .Call(C_rm_power_from_current, current, resistance)
}

#' Calls `rm_circuits_power_from_current_propagate` of the C library.
#'
#' Units: A, ohm -> W.
#' Valid input: current finite; resistance finite and not negative.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
power_from_current_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_power_from_current_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_power_from_current_u` of the C library.
#'
#' Units: A, ohm -> W.
#' Valid input: current finite; resistance finite and not negative.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
power_from_current_u <- function(current, resistance) {
  .Call(C_rm_power_from_current_u, current, resistance)
}

#' Calls `rm_circuits_power_from_voltage` of the C library.
#'
#' Units: V, ohm -> W.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return a number.
#' @export
power_from_voltage <- function(voltage, resistance) {
  .Call(C_rm_power_from_voltage, voltage, resistance)
}

#' Calls `rm_circuits_power_from_voltage_propagate` of the C library.
#'
#' Units: V, ohm -> W.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
power_from_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_power_from_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_power_from_voltage_u` of the C library.
#'
#' Units: V, ohm -> W.
#' Valid input: voltage finite; resistance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
power_from_voltage_u <- function(voltage, resistance) {
  .Call(C_rm_power_from_voltage_u, voltage, resistance)
}

#' Calls `rm_circuits_power_ratio_from_db` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return a number.
#' @export
power_ratio_from_db <- function(db) {
  .Call(C_rm_power_ratio_from_db, db)
}

#' Calls `rm_circuits_power_ratio_from_db_propagate` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
power_ratio_from_db_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_power_ratio_from_db_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_power_ratio_from_db_u` of the C library.
#'
#' Units: dB -> none.
#' Valid input: db finite; result finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
power_ratio_from_db_u <- function(db) {
  .Call(C_rm_power_ratio_from_db_u, db)
}

#' Calls `rm_circuits_quality_factor_parallel` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return a number.
#' @export
quality_factor_parallel <- function(r, inductance_h, capacitance_f) {
  .Call(C_rm_quality_factor_parallel, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_quality_factor_parallel_propagate` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
quality_factor_parallel_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_quality_factor_parallel_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_quality_factor_parallel_u` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
quality_factor_parallel_u <- function(r, inductance_h, capacitance_f) {
  .Call(C_rm_quality_factor_parallel_u, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_quality_factor_series` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return a number.
#' @export
quality_factor_series <- function(r, inductance_h, capacitance_f) {
  .Call(C_rm_quality_factor_series, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_quality_factor_series_propagate` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
quality_factor_series_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_quality_factor_series_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_quality_factor_series_u` of the C library.
#'
#' Units: ohm, H, F -> number.
#' Valid input: all finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
quality_factor_series_u <- function(r, inductance_h, capacitance_f) {
  .Call(C_rm_quality_factor_series_u, r, inductance_h, capacitance_f)
}

#' Calls `rm_circuits_rc_charge_voltage` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_in finite; r and c above 0; time not negative.
#' @return a number.
#' @export
rc_charge_voltage <- function(v_in, r, c, time_s) {
  .Call(C_rm_rc_charge_voltage, v_in, r, c, time_s)
}

#' Calls `rm_circuits_rc_charge_voltage_propagate` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_in finite; r and c above 0; time not negative.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_charge_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_charge_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_charge_voltage_u` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_in finite; r and c above 0; time not negative.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_charge_voltage_u <- function(v_in, r, c, time_s) {
  .Call(C_rm_rc_charge_voltage_u, v_in, r, c, time_s)
}

#' Calls `rm_circuits_rc_cutoff_hz` of the C library.
#'
#' Units: ohm, F -> Hz.
#' Valid input: r and c finite and above 0.
#' @return a number.
#' @export
rc_cutoff_hz <- function(r, c) {
  .Call(C_rm_rc_cutoff_hz, r, c)
}

#' Calls `rm_circuits_rc_cutoff_hz_propagate` of the C library.
#'
#' Units: ohm, F -> Hz.
#' Valid input: r and c finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_cutoff_hz_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_cutoff_hz_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_cutoff_hz_u` of the C library.
#'
#' Units: ohm, F -> Hz.
#' Valid input: r and c finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_cutoff_hz_u <- function(r, c) {
  .Call(C_rm_rc_cutoff_hz_u, r, c)
}

#' Calls `rm_circuits_rc_discharge_voltage` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_start finite; r and c above 0; time not negative.
#' @return a number.
#' @export
rc_discharge_voltage <- function(v_start, r, c, time_s) {
  .Call(C_rm_rc_discharge_voltage, v_start, r, c, time_s)
}

#' Calls `rm_circuits_rc_discharge_voltage_propagate` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_start finite; r and c above 0; time not negative.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_discharge_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_discharge_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_discharge_voltage_u` of the C library.
#'
#' Units: V, ohm, F, s -> V.
#' Valid input: v_start finite; r and c above 0; time not negative.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_discharge_voltage_u <- function(v_start, r, c, time_s) {
  .Call(C_rm_rc_discharge_voltage_u, v_start, r, c, time_s)
}

#' Calls `rm_circuits_rc_highpass_gain` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a number.
#' @export
rc_highpass_gain <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_highpass_gain, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_highpass_gain_propagate` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_highpass_gain_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_highpass_gain_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_highpass_gain_u` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_highpass_gain_u <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_highpass_gain_u, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_highpass_phase_rad` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a number.
#' @export
rc_highpass_phase_rad <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_highpass_phase_rad, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_highpass_phase_rad_propagate` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_highpass_phase_rad_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_highpass_phase_rad_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_highpass_phase_rad_u` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_highpass_phase_rad_u <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_highpass_phase_rad_u, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_lowpass_gain` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a number.
#' @export
rc_lowpass_gain <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_lowpass_gain, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_lowpass_gain_propagate` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_lowpass_gain_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_lowpass_gain_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_lowpass_gain_u` of the C library.
#'
#' Units: Hz, ohm, F -> number.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_lowpass_gain_u <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_lowpass_gain_u, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_lowpass_phase_rad` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a number.
#' @export
rc_lowpass_phase_rad <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_lowpass_phase_rad, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_lowpass_phase_rad_propagate` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_lowpass_phase_rad_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_lowpass_phase_rad_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_lowpass_phase_rad_u` of the C library.
#'
#' Units: Hz, ohm, F -> rad.
#' Valid input: frequency finite and not negative; r and c above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_lowpass_phase_rad_u <- function(frequency_hz, r, c) {
  .Call(C_rm_rc_lowpass_phase_rad_u, frequency_hz, r, c)
}

#' Calls `rm_circuits_rc_pair_for_cutoff` of the C library.
#'
#' Units: Hz, series, F, F -> (ohm, F).
#' Valid input: frequency above 0; 0 < c_min_f <= c_max_f <= 1e15.
#' @return a named list: r: a number; c: a number.
#' @export
rc_pair_for_cutoff <- function(frequency_hz, series, c_min_f, c_max_f) {
  .Call(C_rm_rc_pair_for_cutoff, frequency_hz, series, c_min_f, c_max_f)
}

#' Calls `rm_circuits_rc_time_constant` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return a number.
#' @export
rc_time_constant <- function(r, c) {
  .Call(C_rm_rc_time_constant, r, c)
}

#' Calls `rm_circuits_rc_time_constant_propagate` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_time_constant_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_time_constant_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_time_constant_u` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_time_constant_u <- function(r, c) {
  .Call(C_rm_rc_time_constant_u, r, c)
}

#' Calls `rm_circuits_rc_time_to_voltage` of the C library.
#'
#' Units: V, ohm, F, V -> s.
#' Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
#' @return a number.
#' @export
rc_time_to_voltage <- function(v_in, r, c, v_target) {
  .Call(C_rm_rc_time_to_voltage, v_in, r, c, v_target)
}

#' Calls `rm_circuits_rc_time_to_voltage_propagate` of the C library.
#'
#' Units: V, ohm, F, V -> s.
#' Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rc_time_to_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rc_time_to_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rc_time_to_voltage_u` of the C library.
#'
#' Units: V, ohm, F, V -> s.
#' Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rc_time_to_voltage_u <- function(v_in, r, c, v_target) {
  .Call(C_rm_rc_time_to_voltage_u, v_in, r, c, v_target)
}

#' Calls `rm_circuits_reactance_capacitor` of the C library.
#'
#' Units: Hz, F -> ohm.
#' Valid input: frequency and capacitance finite and above 0.
#' @return a number.
#' @export
reactance_capacitor <- function(frequency_hz, capacitance_f) {
  .Call(C_rm_reactance_capacitor, frequency_hz, capacitance_f)
}

#' Calls `rm_circuits_reactance_capacitor_propagate` of the C library.
#'
#' Units: Hz, F -> ohm.
#' Valid input: frequency and capacitance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
reactance_capacitor_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_reactance_capacitor_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_reactance_capacitor_u` of the C library.
#'
#' Units: Hz, F -> ohm.
#' Valid input: frequency and capacitance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
reactance_capacitor_u <- function(frequency_hz, capacitance_f) {
  .Call(C_rm_reactance_capacitor_u, frequency_hz, capacitance_f)
}

#' Calls `rm_circuits_reactance_inductor` of the C library.
#'
#' Units: Hz, H -> ohm.
#' Valid input: frequency and inductance finite and not negative.
#' @return a number.
#' @export
reactance_inductor <- function(frequency_hz, inductance_h) {
  .Call(C_rm_reactance_inductor, frequency_hz, inductance_h)
}

#' Calls `rm_circuits_reactance_inductor_propagate` of the C library.
#'
#' Units: Hz, H -> ohm.
#' Valid input: frequency and inductance finite and not negative.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
reactance_inductor_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_reactance_inductor_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_reactance_inductor_u` of the C library.
#'
#' Units: Hz, H -> ohm.
#' Valid input: frequency and inductance finite and not negative.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
reactance_inductor_u <- function(frequency_hz, inductance_h) {
  .Call(C_rm_reactance_inductor_u, frequency_hz, inductance_h)
}

#' Calls `rm_circuits_resistor_best_pair` of the C library.
#'
#' Units: ohm.
#' Valid input: value finite, from 1e-12 to 1e15.
#' @return list(kind, first, second, value); kind is "single", "series" or "parallel".
#' @export
resistor_best_pair <- function(value, series) {
  .Call(C_rm_resistor_best_pair, value, series)
}

#' Calls `rm_circuits_resistor_color_code` of the C library.
#'
#' Units: ohm, percent.
#' Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
#' @return a character vector of colour names.
#' @export
resistor_color_code <- function(value, tolerance_percent, bands) {
  .Call(C_rm_resistor_color_code, value, tolerance_percent, bands)
}

#' Calls `rm_circuits_resistor_color_code_propagate` of the C library.
#'
#' Units: ohm, percent.
#' Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
#' @return a named list: colors: a character vector of colour names; result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
resistor_color_code_propagate <- function(tolerance_percent, bands, values, std_devs, correlation = NULL) {
  .Call(C_rm_resistor_color_code_propagate, tolerance_percent, bands, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_resistor_color_code_u` of the C library.
#'
#' Units: ohm, percent.
#' Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
#' @return a named list: colors: a character vector of colour names; result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
resistor_color_code_u <- function(value, tolerance_percent, bands) {
  .Call(C_rm_resistor_color_code_u, value, tolerance_percent, bands)
}

#' Calls `rm_circuits_resistor_from_colors` of the C library.
#'
#' Units: ohm, percent, ppm per kelvin.
#' Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow.
#' @return list(value, tolerance_percent, temp_coeff_ppm); temp_coeff_ppm is NA when there is none.
#' @export
resistor_from_colors <- function(bands) {
  .Call(C_rm_resistor_from_colors, bands)
}

#' Calls `rm_circuits_resistor_from_mark` of the C library.
#'
#' Units: ohm.
#' Valid input: 3 or 4 characters, digits and at most one of R, K, M.
#' @return a number.
#' @export
resistor_from_mark <- function(text) {
  .Call(C_rm_resistor_from_mark, text)
}

#' Calls `rm_circuits_rl_cutoff_hz` of the C library.
#'
#' Units: ohm, H -> Hz.
#' Valid input: r and inductance finite and above 0.
#' @return a number.
#' @export
rl_cutoff_hz <- function(r, inductance_h) {
  .Call(C_rm_rl_cutoff_hz, r, inductance_h)
}

#' Calls `rm_circuits_rl_cutoff_hz_propagate` of the C library.
#'
#' Units: ohm, H -> Hz.
#' Valid input: r and inductance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rl_cutoff_hz_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rl_cutoff_hz_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rl_cutoff_hz_u` of the C library.
#'
#' Units: ohm, H -> Hz.
#' Valid input: r and inductance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rl_cutoff_hz_u <- function(r, inductance_h) {
  .Call(C_rm_rl_cutoff_hz_u, r, inductance_h)
}

#' Calls `rm_circuits_rl_time_constant` of the C library.
#'
#' Units: H, ohm -> s.
#' Valid input: inductance and r finite and above 0.
#' @return a number.
#' @export
rl_time_constant <- function(inductance_h, r) {
  .Call(C_rm_rl_time_constant, inductance_h, r)
}

#' Calls `rm_circuits_rl_time_constant_propagate` of the C library.
#'
#' Units: H, ohm -> s.
#' Valid input: inductance and r finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
rl_time_constant_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_rl_time_constant_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_rl_time_constant_u` of the C library.
#'
#' Units: H, ohm -> s.
#' Valid input: inductance and r finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
rl_time_constant_u <- function(inductance_h, r) {
  .Call(C_rm_rl_time_constant_u, inductance_h, r)
}

#' Calls `rm_circuits_series` of the C library.
#'
#' Units: ohm.
#' Valid input: at least one value; each finite and not negative; sum finite.
#' @return a number.
#' @export
series <- function(values) {
  .Call(C_rm_series, values)
}

#' Calls `rm_circuits_series_tolerance_percent` of the C library.
#'
#' Units: percent.
#' Valid input: every Series but E3.
#' @return a number.
#' @export
series_tolerance_percent <- function(series) {
  .Call(C_rm_series_tolerance_percent, series)
}

#' Calls `rm_circuits_series_u` of the C library.
#'
#' Units: ohm.
#' Valid input: at least one value; each finite and not negative; sum finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
series_u <- function(values) {
  .Call(C_rm_series_u, values)
}

#' Calls `rm_circuits_timer_555_astable` of the C library.
#'
#' Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
#' Valid input: ra, rb and c finite and above 0.
#' @return c(time_high_s, time_low_s, period_s, frequency_hz, duty).
#' @export
timer_555_astable <- function(ra, rb, c) {
  .Call(C_rm_timer_555_astable, ra, rb, c)
}

#' Calls `rm_circuits_timer_555_astable_propagate` of the C library.
#'
#' Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
#' Valid input: ra, rb and c finite and above 0.
#' @return a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector.
#' @export
timer_555_astable_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_timer_555_astable_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_timer_555_astable_u` of the C library.
#'
#' Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
#' Valid input: ra, rb and c finite and above 0.
#' @return a list of list(value, std_dev, warning).
#' @export
timer_555_astable_u <- function(ra, rb, c) {
  .Call(C_rm_timer_555_astable_u, ra, rb, c)
}

#' Calls `rm_circuits_timer_555_monostable` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return a number.
#' @export
timer_555_monostable <- function(r, c) {
  .Call(C_rm_timer_555_monostable, r, c)
}

#' Calls `rm_circuits_timer_555_monostable_propagate` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
timer_555_monostable_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_timer_555_monostable_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_timer_555_monostable_u` of the C library.
#'
#' Units: ohm, F -> s.
#' Valid input: r and c finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
timer_555_monostable_u <- function(r, c) {
  .Call(C_rm_timer_555_monostable_u, r, c)
}

#' Calls `rm_circuits_timer_555_parts` of the C library.
#'
#' Units: Hz, none, series, F -> ohm, ohm.
#' Valid input: frequency_hz and c above 0; duty above 1/2 and below 1.
#' @return a named list: ra: a number; rb: a number.
#' @export
timer_555_parts <- function(frequency_hz, duty, series, c) {
  .Call(C_rm_timer_555_parts, frequency_hz, duty, series, c)
}

#' Calls `rm_circuits_tolerance` of the C library.
#'
#' Units: value in any unit; percent in percent.
#' Valid input: value finite; percent finite and not negative.
#' @return c(value, std_dev).
#' @export
tolerance <- function(value, percent) {
  .Call(C_rm_tolerance, value, percent)
}

#' Calls `rm_circuits_voltage_divider` of the C library.
#'
#' Units: V, ohm, ohm -> V.
#' Valid input: v_in finite; resistances finite, not negative, not both 0.
#' @return a number.
#' @export
voltage_divider <- function(v_in, r_top, r_bottom) {
  .Call(C_rm_voltage_divider, v_in, r_top, r_bottom)
}

#' Calls `rm_circuits_voltage_divider_loaded` of the C library.
#'
#' Units: V, ohm, ohm, ohm -> V.
#' Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
#' @return a number.
#' @export
voltage_divider_loaded <- function(v_in, r_top, r_bottom, r_load) {
  .Call(C_rm_voltage_divider_loaded, v_in, r_top, r_bottom, r_load)
}

#' Calls `rm_circuits_voltage_divider_loaded_propagate` of the C library.
#'
#' Units: V, ohm, ohm, ohm -> V.
#' Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
voltage_divider_loaded_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_voltage_divider_loaded_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_voltage_divider_loaded_u` of the C library.
#'
#' Units: V, ohm, ohm, ohm -> V.
#' Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
voltage_divider_loaded_u <- function(v_in, r_top, r_bottom, r_load) {
  .Call(C_rm_voltage_divider_loaded_u, v_in, r_top, r_bottom, r_load)
}

#' Calls `rm_circuits_voltage_divider_propagate` of the C library.
#'
#' Units: V, ohm, ohm -> V.
#' Valid input: v_in finite; resistances finite, not negative, not both 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
voltage_divider_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_voltage_divider_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_voltage_divider_u` of the C library.
#'
#' Units: V, ohm, ohm -> V.
#' Valid input: v_in finite; resistances finite, not negative, not both 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
voltage_divider_u <- function(v_in, r_top, r_bottom) {
  .Call(C_rm_voltage_divider_u, v_in, r_top, r_bottom)
}

#' Calls `rm_circuits_watt_from_dbm` of the C library.
#'
#' Units: dBm -> W.
#' Valid input: dbm finite; result finite.
#' @return a number.
#' @export
watt_from_dbm <- function(dbm) {
  .Call(C_rm_watt_from_dbm, dbm)
}

#' Calls `rm_circuits_watt_from_dbm_propagate` of the C library.
#'
#' Units: dBm -> W.
#' Valid input: dbm finite; result finite.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
watt_from_dbm_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_watt_from_dbm_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_watt_from_dbm_u` of the C library.
#'
#' Units: dBm -> W.
#' Valid input: dbm finite; result finite.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
watt_from_dbm_u <- function(dbm) {
  .Call(C_rm_watt_from_dbm_u, dbm)
}

#' Calls `rm_circuits_wheatstone_unknown` of the C library.
#'
#' Units: ohm x3 -> ohm.
#' Valid input: each resistance finite and above 0.
#' @return a number.
#' @export
wheatstone_unknown <- function(r1, r2, r3) {
  .Call(C_rm_wheatstone_unknown, r1, r2, r3)
}

#' Calls `rm_circuits_wheatstone_unknown_propagate` of the C library.
#'
#' Units: ohm x3 -> ohm.
#' Valid input: each resistance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
wheatstone_unknown_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_wheatstone_unknown_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_wheatstone_unknown_u` of the C library.
#'
#' Units: ohm x3 -> ohm.
#' Valid input: each resistance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
wheatstone_unknown_u <- function(r1, r2, r3) {
  .Call(C_rm_wheatstone_unknown_u, r1, r2, r3)
}

#' Calls `rm_circuits_wheatstone_voltage` of the C library.
#'
#' Units: V, ohm x4 -> V.
#' Valid input: v_in finite; each resistance finite and above 0.
#' @return a number.
#' @export
wheatstone_voltage <- function(v_in, r1, r2, r3, r4) {
  .Call(C_rm_wheatstone_voltage, v_in, r1, r2, r3, r4)
}

#' Calls `rm_circuits_wheatstone_voltage_propagate` of the C library.
#'
#' Units: V, ohm x4 -> V.
#' Valid input: v_in finite; each resistance finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
wheatstone_voltage_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_wheatstone_voltage_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_wheatstone_voltage_u` of the C library.
#'
#' Units: V, ohm x4 -> V.
#' Valid input: v_in finite; each resistance finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
wheatstone_voltage_u <- function(v_in, r1, r2, r3, r4) {
  .Call(C_rm_wheatstone_voltage_u, v_in, r1, r2, r3, r4)
}

#' Calls `rm_circuits_wire_resistance` of the C library.
#'
#' Units: m, m^2, ohm m -> ohm.
#' Valid input: length and resistivity finite and not negative; area finite and above 0.
#' @return a number.
#' @export
wire_resistance <- function(length_m, area_m2, resistivity_ohm_m) {
  .Call(C_rm_wire_resistance, length_m, area_m2, resistivity_ohm_m)
}

#' Calls `rm_circuits_wire_resistance_propagate` of the C library.
#'
#' Units: m, m^2, ohm m -> ohm.
#' Valid input: length and resistivity finite and not negative; area finite and above 0.
#' @return a named list: result: list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration"; gradient: a numeric vector.
#' @export
wire_resistance_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_wire_resistance_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_wire_resistance_u` of the C library.
#'
#' Units: m, m^2, ohm m -> ohm.
#' Valid input: length and resistivity finite and not negative; area finite and above 0.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
wire_resistance_u <- function(length_m, area_m2, resistivity_ohm_m) {
  .Call(C_rm_wire_resistance_u, length_m, area_m2, resistivity_ohm_m)
}

#' Calls `rm_circuits_wire_voltage_drop` of the C library.
#'
#' Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
#' Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.
#' @return c(resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w).
#' @export
wire_voltage_drop <- function(current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit) {
  .Call(C_rm_wire_voltage_drop, current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit)
}

#' Calls `rm_circuits_wire_voltage_drop_u` of the C library.
#'
#' Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
#' Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.
#' @return list(value, std_dev, warning); warning is "none", "near_limit" or "outside_calibration".
#' @export
wire_voltage_drop_u <- function(current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit) {
  .Call(C_rm_wire_voltage_drop_u, current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit)
}

#' Calls `rm_circuits_wye_to_delta` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a numeric vector.
#' @export
wye_to_delta <- function(r_a, r_b, r_c) {
  .Call(C_rm_wye_to_delta, r_a, r_b, r_c)
}

#' Calls `rm_circuits_wye_to_delta_propagate` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a named list: result: a list of list(value, std_dev, warning); jacobian: a numeric vector.
#' @export
wye_to_delta_propagate <- function(values, std_devs, correlation = NULL) {
  .Call(C_rm_wye_to_delta_propagate, list(values, std_devs, .rm_corr(correlation)))
}

#' Calls `rm_circuits_wye_to_delta_u` of the C library.
#'
#' Units: ohm x3 -> ohm x3.
#' Valid input: each resistance finite and above 0.
#' @return a list of list(value, std_dev, warning).
#' @export
wye_to_delta_u <- function(r_a, r_b, r_c) {
  .Call(C_rm_wye_to_delta_u, r_a, r_b, r_c)
}
