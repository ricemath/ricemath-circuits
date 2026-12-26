/* The .Call entries of the R package. Written by tools/gen_r.py. Do not edit by hand. */
#include "core.h"

static SEXP rm_r_adc_code(SEXP s_v_in, SEXP s_v_ref, SEXP s_bits) {
  double v_in = rm_num(s_v_in, "v_in");
  double v_ref = rm_num(s_v_ref, "v_ref");
  uint32_t bits = (uint32_t)rm_uint(s_bits, "bits", 4294967295.0);
  uint32_t o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_adc_code(v_in, v_ref, bits, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal((double)o0);
}

static SEXP rm_r_adc_voltage(SEXP s_code, SEXP s_v_ref, SEXP s_bits) {
  uint32_t code = (uint32_t)rm_uint(s_code, "code", 4294967295.0);
  double v_ref = rm_num(s_v_ref, "v_ref");
  uint32_t bits = (uint32_t)rm_uint(s_bits, "bits", 4294967295.0);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_adc_voltage(code, v_ref, bits, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_adc_voltage_propagate(SEXP s_code, SEXP s_bits, SEXP s_input) {
  uint32_t code = (uint32_t)rm_uint(s_code, "code", 4294967295.0);
  uint32_t bits = (uint32_t)rm_uint(s_bits, "bits", 4294967295.0);
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_adc_voltage_propagate(code, bits, input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_adc_voltage_u(SEXP s_code, SEXP s_v_ref, SEXP s_bits) {
  uint32_t code = (uint32_t)rm_uint(s_code, "code", 4294967295.0);
  rm_circuits_measured_t v_ref = rm_measured(s_v_ref, "v_ref");
  uint32_t bits = (uint32_t)rm_uint(s_bits, "bits", 4294967295.0);
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_adc_voltage_u(code, v_ref, bits, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_amplitude_ratio_from_db(SEXP s_db) {
  double db = rm_num(s_db, "db");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_amplitude_ratio_from_db(db, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_amplitude_ratio_from_db_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_amplitude_ratio_from_db_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_amplitude_ratio_from_db_u(SEXP s_db) {
  rm_circuits_measured_t db = rm_measured(s_db, "db");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_amplitude_ratio_from_db_u(db, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_awg_area_mm2(SEXP s_gauge) {
  int32_t gauge = (int32_t)rm_int(s_gauge, "gauge");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_awg_area_mm2(gauge, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_awg_diameter_mm(SEXP s_gauge) {
  int32_t gauge = (int32_t)rm_int(s_gauge, "gauge");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_awg_diameter_mm(gauge, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_awg_from_diameter_mm(SEXP s_diameter_mm) {
  double diameter_mm = rm_num(s_diameter_mm, "diameter_mm");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_awg_from_diameter_mm(diameter_mm, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_awg_from_diameter_mm_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_awg_from_diameter_mm_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_awg_from_diameter_mm_u(SEXP s_diameter_mm) {
  rm_circuits_measured_t diameter_mm = rm_measured(s_diameter_mm, "diameter_mm");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_awg_from_diameter_mm_u(diameter_mm, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_bandwidth_hz(SEXP s_center_hz, SEXP s_q) {
  double center_hz = rm_num(s_center_hz, "center_hz");
  double q = rm_num(s_q, "q");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_bandwidth_hz(center_hz, q, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_bandwidth_hz_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_bandwidth_hz_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_bandwidth_hz_u(SEXP s_center_hz, SEXP s_q) {
  rm_circuits_measured_t center_hz = rm_measured(s_center_hz, "center_hz");
  rm_circuits_measured_t q = rm_measured(s_q, "q");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_bandwidth_hz_u(center_hz, q, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_battery_life_h(SEXP s_capacity_ah, SEXP s_current_a) {
  double capacity_ah = rm_num(s_capacity_ah, "capacity_ah");
  double current_a = rm_num(s_current_a, "current_a");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_battery_life_h(capacity_ah, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_battery_life_h_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_battery_life_h_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_battery_life_h_u(SEXP s_capacity_ah, SEXP s_current_a) {
  rm_circuits_measured_t capacity_ah = rm_measured(s_capacity_ah, "capacity_ah");
  rm_circuits_measured_t current_a = rm_measured(s_current_a, "current_a");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_battery_life_h_u(capacity_ah, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_capacitor_energy_j(SEXP s_capacitance_f, SEXP s_voltage) {
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  double voltage = rm_num(s_voltage, "voltage");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitor_energy_j(capacitance_f, voltage, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_capacitor_energy_j_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitor_energy_j_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_capacitor_energy_j_u(SEXP s_capacitance_f, SEXP s_voltage) {
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  rm_circuits_measured_t voltage = rm_measured(s_voltage, "voltage");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitor_energy_j_u(capacitance_f, voltage, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_capacitor_from_mark(SEXP s_text) {
  size_t text_n = 0;
  const uint8_t *text = rm_text(s_text, "text", &text_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitor_from_mark(text, text_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_capacitors_parallel(SEXP s_values) {
  size_t values_n = 0;
  const double *values = rm_doubles(s_values, "values", &values_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitors_parallel(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_capacitors_parallel_u(SEXP s_values) {
  size_t values_n = 0;
  const rm_circuits_measured_t *values = rm_measureds(s_values, "values", &values_n);
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitors_parallel_u(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_capacitors_series(SEXP s_values) {
  size_t values_n = 0;
  const double *values = rm_doubles(s_values, "values", &values_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitors_series(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_capacitors_series_u(SEXP s_values) {
  size_t values_n = 0;
  const rm_circuits_measured_t *values = rm_measureds(s_values, "values", &values_n);
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_capacitors_series_u(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_current_divider(SEXP s_i_in, SEXP s_r_branch, SEXP s_r_other) {
  double i_in = rm_num(s_i_in, "i_in");
  double r_branch = rm_num(s_r_branch, "r_branch");
  double r_other = rm_num(s_r_other, "r_other");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_current_divider(i_in, r_branch, r_other, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_current_divider_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_current_divider_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_current_divider_u(SEXP s_i_in, SEXP s_r_branch, SEXP s_r_other) {
  rm_circuits_measured_t i_in = rm_measured(s_i_in, "i_in");
  rm_circuits_measured_t r_branch = rm_measured(s_r_branch, "r_branch");
  rm_circuits_measured_t r_other = rm_measured(s_r_other, "r_other");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_current_divider_u(i_in, r_branch, r_other, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_db_from_amplitude_ratio(SEXP s_ratio) {
  double ratio = rm_num(s_ratio, "ratio");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_amplitude_ratio(ratio, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_db_from_amplitude_ratio_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_amplitude_ratio_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_db_from_amplitude_ratio_u(SEXP s_ratio) {
  rm_circuits_measured_t ratio = rm_measured(s_ratio, "ratio");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_amplitude_ratio_u(ratio, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_db_from_power_ratio(SEXP s_ratio) {
  double ratio = rm_num(s_ratio, "ratio");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_power_ratio(ratio, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_db_from_power_ratio_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_power_ratio_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_db_from_power_ratio_u(SEXP s_ratio) {
  rm_circuits_measured_t ratio = rm_measured(s_ratio, "ratio");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_db_from_power_ratio_u(ratio, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_dbm_from_watt(SEXP s_watt) {
  double watt = rm_num(s_watt, "watt");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_dbm_from_watt(watt, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_dbm_from_watt_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_dbm_from_watt_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_dbm_from_watt_u(SEXP s_watt) {
  rm_circuits_measured_t watt = rm_measured(s_watt, "watt");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_dbm_from_watt_u(watt, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_delta_to_wye(SEXP s_r_ab, SEXP s_r_bc, SEXP s_r_ca) {
  double r_ab = rm_num(s_r_ab, "r_ab");
  double r_bc = rm_num(s_r_bc, "r_bc");
  double r_ca = rm_num(s_r_ca, "r_ca");
  size_t o0_n = (size_t)3;
  double *o0 = (double *)R_alloc(o0_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_delta_to_wye(r_ab, r_bc, r_ca, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_doubles(o0, o0_n);
}

static SEXP rm_r_delta_to_wye_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  size_t o0_n = (size_t)3;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  size_t o1_n = (size_t)9;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_delta_to_wye_propagate(input_v, input_d, input_c, o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertains(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "jacobian");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_delta_to_wye_u(SEXP s_r_ab, SEXP s_r_bc, SEXP s_r_ca) {
  rm_circuits_measured_t r_ab = rm_measured(s_r_ab, "r_ab");
  rm_circuits_measured_t r_bc = rm_measured(s_r_bc, "r_bc");
  rm_circuits_measured_t r_ca = rm_measured(s_r_ca, "r_ca");
  size_t o0_n = (size_t)3;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_delta_to_wye_u(r_ab, r_bc, r_ca, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertains(o0, o0_n);
}

static SEXP rm_r_divider_best_pair(SEXP s_ratio, SEXP s_series, SEXP s_total_min, SEXP s_total_max) {
  double ratio = rm_num(s_ratio, "ratio");
  int32_t series = rm_series(s_series, "series");
  double total_min = rm_num(s_total_min, "total_min");
  double total_max = rm_num(s_total_max, "total_max");
  double o0 = 0;
  double o1 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_divider_best_pair(ratio, series, total_min, total_max, &o0, &o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, ScalarReal(o0));
  SET_VECTOR_ELT(result, 1, ScalarReal(o1));
  rm_names(result, 2, "top", "bottom");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_divider_from_e_series(SEXP s_v_in, SEXP s_v_out, SEXP s_series, SEXP s_total_min, SEXP s_total_max) {
  double v_in = rm_num(s_v_in, "v_in");
  double v_out = rm_num(s_v_out, "v_out");
  int32_t series = rm_series(s_series, "series");
  double total_min = rm_num(s_total_min, "total_min");
  double total_max = rm_num(s_total_max, "total_max");
  rm_circuits_divider_choice_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_divider_from_e_series(v_in, v_out, series, total_min, total_max, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_dividerchoice(&o0);
}

static SEXP rm_r_e_series_above(SEXP s_value, SEXP s_series) {
  double value = rm_num(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_above(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_e_series_above_propagate(SEXP s_series, SEXP s_input) {
  int32_t series = rm_series(s_series, "series");
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_above_propagate(input_v, input_d, input_c, series, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_e_series_above_u(SEXP s_value, SEXP s_series) {
  rm_circuits_measured_t value = rm_measured(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_above_u(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_e_series_below(SEXP s_value, SEXP s_series) {
  double value = rm_num(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_below(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_e_series_below_propagate(SEXP s_series, SEXP s_input) {
  int32_t series = rm_series(s_series, "series");
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_below_propagate(input_v, input_d, input_c, series, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_e_series_below_u(SEXP s_value, SEXP s_series) {
  rm_circuits_measured_t value = rm_measured(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_below_u(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_e_series_values(SEXP s_series) {
  int32_t series = rm_series(s_series, "series");
  uint16_t buffer[192];
  size_t needed = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_values(series, buffer, 192, &needed, &detail);
  if (status != 0) rm_fail(status, &detail);
  if (needed > 192) needed = 192;
  SEXP result = PROTECT(allocVector(INTSXP, (R_xlen_t)needed));
  for (size_t i = 0; i < needed; i++) INTEGER(result)[i] = (int)buffer[i];
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_identity(SEXP s_value) {
  double value = rm_num(s_value, "value");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_identity(value, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_impedance_rlc_parallel(SEXP s_frequency_hz, SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  rm_circuits_impedance_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_parallel(frequency_hz, r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_impedance(&o0);
}

static SEXP rm_r_impedance_rlc_parallel_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  size_t o0_n = (size_t)4;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  size_t o1_n = (size_t)16;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_parallel_propagate(input_v, input_d, input_c, o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertains(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "jacobian");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_impedance_rlc_parallel_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  size_t o0_n = (size_t)4;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_parallel_u(frequency_hz, r, inductance_h, capacitance_f, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertains(o0, o0_n);
}

static SEXP rm_r_impedance_rlc_series(SEXP s_frequency_hz, SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  rm_circuits_impedance_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_impedance(&o0);
}

static SEXP rm_r_impedance_rlc_series_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  size_t o0_n = (size_t)4;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  size_t o1_n = (size_t)16;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_series_propagate(input_v, input_d, input_c, o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertains(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "jacobian");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_impedance_rlc_series_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  size_t o0_n = (size_t)4;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_impedance_rlc_series_u(frequency_hz, r, inductance_h, capacitance_f, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertains(o0, o0_n);
}

static SEXP rm_r_inductor_energy_j(SEXP s_inductance_h, SEXP s_current) {
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double current = rm_num(s_current, "current");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_inductor_energy_j(inductance_h, current, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_inductor_energy_j_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_inductor_energy_j_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_inductor_energy_j_u(SEXP s_inductance_h, SEXP s_current) {
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t current = rm_measured(s_current, "current");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_inductor_energy_j_u(inductance_h, current, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_is_e_series(SEXP s_value, SEXP s_series) {
  double value = rm_num(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  int32_t o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_is_e_series(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarLogical(o0 != 0);
}

static SEXP rm_r_lc_resonance_hz(SEXP s_inductance_h, SEXP s_capacitance_f) {
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_lc_resonance_hz(inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_lc_resonance_hz_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_lc_resonance_hz_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_lc_resonance_hz_u(SEXP s_inductance_h, SEXP s_capacitance_f) {
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_lc_resonance_hz_u(inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_led_resistor(SEXP s_v_supply, SEXP s_v_forward, SEXP s_current_a) {
  double v_supply = rm_num(s_v_supply, "v_supply");
  double v_forward = rm_num(s_v_forward, "v_forward");
  double current_a = rm_num(s_current_a, "current_a");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor(v_supply, v_forward, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_led_resistor_from_e_series(SEXP s_v_supply, SEXP s_v_forward, SEXP s_current_a, SEXP s_leds_in_series, SEXP s_series) {
  double v_supply = rm_num(s_v_supply, "v_supply");
  double v_forward = rm_num(s_v_forward, "v_forward");
  double current_a = rm_num(s_current_a, "current_a");
  uint32_t leds_in_series = (uint32_t)rm_uint(s_leds_in_series, "leds_in_series", 4294967295.0);
  int32_t series = rm_series(s_series, "series");
  rm_circuits_led_resistor_choice_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_from_e_series(v_supply, v_forward, current_a, leds_in_series, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_ledchoice(&o0);
}

static SEXP rm_r_led_resistor_power_w(SEXP s_v_supply, SEXP s_v_forward, SEXP s_current_a) {
  double v_supply = rm_num(s_v_supply, "v_supply");
  double v_forward = rm_num(s_v_forward, "v_forward");
  double current_a = rm_num(s_current_a, "current_a");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_power_w(v_supply, v_forward, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_led_resistor_power_w_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_power_w_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_led_resistor_power_w_u(SEXP s_v_supply, SEXP s_v_forward, SEXP s_current_a) {
  rm_circuits_measured_t v_supply = rm_measured(s_v_supply, "v_supply");
  rm_circuits_measured_t v_forward = rm_measured(s_v_forward, "v_forward");
  rm_circuits_measured_t current_a = rm_measured(s_current_a, "current_a");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_power_w_u(v_supply, v_forward, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_led_resistor_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_led_resistor_u(SEXP s_v_supply, SEXP s_v_forward, SEXP s_current_a) {
  rm_circuits_measured_t v_supply = rm_measured(s_v_supply, "v_supply");
  rm_circuits_measured_t v_forward = rm_measured(s_v_forward, "v_forward");
  rm_circuits_measured_t current_a = rm_measured(s_current_a, "current_a");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_led_resistor_u(v_supply, v_forward, current_a, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_nearest_e_series(SEXP s_value, SEXP s_series) {
  double value = rm_num(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_nearest_e_series(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_nearest_e_series_propagate(SEXP s_series, SEXP s_input) {
  int32_t series = rm_series(s_series, "series");
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_nearest_e_series_propagate(input_v, input_d, input_c, series, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_nearest_e_series_u(SEXP s_value, SEXP s_series) {
  rm_circuits_measured_t value = rm_measured(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_nearest_e_series_u(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_ohms_law_current(SEXP s_voltage, SEXP s_resistance) {
  double voltage = rm_num(s_voltage, "voltage");
  double resistance = rm_num(s_resistance, "resistance");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_current(voltage, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_ohms_law_current_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_current_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_ohms_law_current_u(SEXP s_voltage, SEXP s_resistance) {
  rm_circuits_measured_t voltage = rm_measured(s_voltage, "voltage");
  rm_circuits_measured_t resistance = rm_measured(s_resistance, "resistance");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_current_u(voltage, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_ohms_law_resistance(SEXP s_voltage, SEXP s_current) {
  double voltage = rm_num(s_voltage, "voltage");
  double current = rm_num(s_current, "current");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_resistance(voltage, current, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_ohms_law_resistance_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_resistance_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_ohms_law_resistance_u(SEXP s_voltage, SEXP s_current) {
  rm_circuits_measured_t voltage = rm_measured(s_voltage, "voltage");
  rm_circuits_measured_t current = rm_measured(s_current, "current");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_resistance_u(voltage, current, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_ohms_law_voltage(SEXP s_current, SEXP s_resistance) {
  double current = rm_num(s_current, "current");
  double resistance = rm_num(s_resistance, "resistance");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_voltage(current, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_ohms_law_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_ohms_law_voltage_u(SEXP s_current, SEXP s_resistance) {
  rm_circuits_measured_t current = rm_measured(s_current, "current");
  rm_circuits_measured_t resistance = rm_measured(s_resistance, "resistance");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_ohms_law_voltage_u(current, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_opamp_bandwidth_hz(SEXP s_gain_bandwidth_hz, SEXP s_noise_gain) {
  double gain_bandwidth_hz = rm_num(s_gain_bandwidth_hz, "gain_bandwidth_hz");
  double noise_gain = rm_num(s_noise_gain, "noise_gain");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_opamp_bandwidth_hz_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_bandwidth_hz_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_opamp_bandwidth_hz_u(SEXP s_gain_bandwidth_hz, SEXP s_noise_gain) {
  rm_circuits_measured_t gain_bandwidth_hz = rm_measured(s_gain_bandwidth_hz, "gain_bandwidth_hz");
  rm_circuits_measured_t noise_gain = rm_measured(s_noise_gain, "noise_gain");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_bandwidth_hz_u(gain_bandwidth_hz, noise_gain, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_opamp_gain_inverting(SEXP s_r_f, SEXP s_r_in) {
  double r_f = rm_num(s_r_f, "r_f");
  double r_in = rm_num(s_r_in, "r_in");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_inverting(r_f, r_in, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_opamp_gain_inverting_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_inverting_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_opamp_gain_inverting_u(SEXP s_r_f, SEXP s_r_in) {
  rm_circuits_measured_t r_f = rm_measured(s_r_f, "r_f");
  rm_circuits_measured_t r_in = rm_measured(s_r_in, "r_in");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_inverting_u(r_f, r_in, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_opamp_gain_noninverting(SEXP s_r_f, SEXP s_r_g) {
  double r_f = rm_num(s_r_f, "r_f");
  double r_g = rm_num(s_r_g, "r_g");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_noninverting(r_f, r_g, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_opamp_gain_noninverting_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_noninverting_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_opamp_gain_noninverting_u(SEXP s_r_f, SEXP s_r_g) {
  rm_circuits_measured_t r_f = rm_measured(s_r_f, "r_f");
  rm_circuits_measured_t r_g = rm_measured(s_r_g, "r_g");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_gain_noninverting_u(r_f, r_g, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_opamp_output_difference(SEXP s_gain, SEXP s_v_plus, SEXP s_v_minus) {
  double gain = rm_num(s_gain, "gain");
  double v_plus = rm_num(s_v_plus, "v_plus");
  double v_minus = rm_num(s_v_minus, "v_minus");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_output_difference(gain, v_plus, v_minus, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_opamp_output_difference_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_output_difference_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_opamp_output_difference_u(SEXP s_gain, SEXP s_v_plus, SEXP s_v_minus) {
  rm_circuits_measured_t gain = rm_measured(s_gain, "gain");
  rm_circuits_measured_t v_plus = rm_measured(s_v_plus, "v_plus");
  rm_circuits_measured_t v_minus = rm_measured(s_v_minus, "v_minus");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_opamp_output_difference_u(gain, v_plus, v_minus, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_parallel(SEXP s_values) {
  size_t values_n = 0;
  const double *values = rm_doubles(s_values, "values", &values_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_parallel(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_parallel_exact(SEXP s_values) {
  size_t values_n = 0;
  const uint64_t *values = rm_u64s(s_values, "values", &values_n);
  uint64_t o0 = 0;
  uint64_t o1 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_parallel_exact(values, values_n, &o0, &o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, ScalarReal((double)o0));
  SET_VECTOR_ELT(result, 1, ScalarReal((double)o1));
  rm_names(result, 2, "numerator", "denominator");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_parallel_u(SEXP s_values) {
  size_t values_n = 0;
  const rm_circuits_measured_t *values = rm_measureds(s_values, "values", &values_n);
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_parallel_u(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_power_from_current(SEXP s_current, SEXP s_resistance) {
  double current = rm_num(s_current, "current");
  double resistance = rm_num(s_resistance, "resistance");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_current(current, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_power_from_current_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_current_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_power_from_current_u(SEXP s_current, SEXP s_resistance) {
  rm_circuits_measured_t current = rm_measured(s_current, "current");
  rm_circuits_measured_t resistance = rm_measured(s_resistance, "resistance");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_current_u(current, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_power_from_voltage(SEXP s_voltage, SEXP s_resistance) {
  double voltage = rm_num(s_voltage, "voltage");
  double resistance = rm_num(s_resistance, "resistance");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_voltage(voltage, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_power_from_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_power_from_voltage_u(SEXP s_voltage, SEXP s_resistance) {
  rm_circuits_measured_t voltage = rm_measured(s_voltage, "voltage");
  rm_circuits_measured_t resistance = rm_measured(s_resistance, "resistance");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_from_voltage_u(voltage, resistance, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_power_ratio_from_db(SEXP s_db) {
  double db = rm_num(s_db, "db");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_ratio_from_db(db, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_power_ratio_from_db_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_ratio_from_db_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_power_ratio_from_db_u(SEXP s_db) {
  rm_circuits_measured_t db = rm_measured(s_db, "db");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_power_ratio_from_db_u(db, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_quality_factor_parallel(SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  double r = rm_num(s_r, "r");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_parallel(r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_quality_factor_parallel_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_parallel_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_quality_factor_parallel_u(SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_parallel_u(r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_quality_factor_series(SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  double r = rm_num(s_r, "r");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_series(r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_quality_factor_series_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_series_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_quality_factor_series_u(SEXP s_r, SEXP s_inductance_h, SEXP s_capacitance_f) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_quality_factor_series_u(r, inductance_h, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_charge_voltage(SEXP s_v_in, SEXP s_r, SEXP s_c, SEXP s_time_s) {
  double v_in = rm_num(s_v_in, "v_in");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double time_s = rm_num(s_time_s, "time_s");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_charge_voltage(v_in, r, c, time_s, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_charge_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)4;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_charge_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_charge_voltage_u(SEXP s_v_in, SEXP s_r, SEXP s_c, SEXP s_time_s) {
  rm_circuits_measured_t v_in = rm_measured(s_v_in, "v_in");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_measured_t time_s = rm_measured(s_time_s, "time_s");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_charge_voltage_u(v_in, r, c, time_s, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_cutoff_hz(SEXP s_r, SEXP s_c) {
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_cutoff_hz(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_cutoff_hz_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_cutoff_hz_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_cutoff_hz_u(SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_cutoff_hz_u(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_discharge_voltage(SEXP s_v_start, SEXP s_r, SEXP s_c, SEXP s_time_s) {
  double v_start = rm_num(s_v_start, "v_start");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double time_s = rm_num(s_time_s, "time_s");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_discharge_voltage(v_start, r, c, time_s, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_discharge_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)4;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_discharge_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_discharge_voltage_u(SEXP s_v_start, SEXP s_r, SEXP s_c, SEXP s_time_s) {
  rm_circuits_measured_t v_start = rm_measured(s_v_start, "v_start");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_measured_t time_s = rm_measured(s_time_s, "time_s");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_discharge_voltage_u(v_start, r, c, time_s, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_highpass_gain(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_gain(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_highpass_gain_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_gain_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_highpass_gain_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_gain_u(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_highpass_phase_rad(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_phase_rad(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_highpass_phase_rad_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_phase_rad_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_highpass_phase_rad_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_highpass_phase_rad_u(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_lowpass_gain(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_gain(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_lowpass_gain_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_gain_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_lowpass_gain_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_gain_u(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_lowpass_phase_rad(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_phase_rad(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_lowpass_phase_rad_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_phase_rad_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_lowpass_phase_rad_u(SEXP s_frequency_hz, SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_lowpass_phase_rad_u(frequency_hz, r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_pair_for_cutoff(SEXP s_frequency_hz, SEXP s_series, SEXP s_c_min_f, SEXP s_c_max_f) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  int32_t series = rm_series(s_series, "series");
  double c_min_f = rm_num(s_c_min_f, "c_min_f");
  double c_max_f = rm_num(s_c_max_f, "c_max_f");
  double o0 = 0;
  double o1 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f, &o0, &o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, ScalarReal(o0));
  SET_VECTOR_ELT(result, 1, ScalarReal(o1));
  rm_names(result, 2, "r", "c");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_time_constant(SEXP s_r, SEXP s_c) {
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_constant(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_time_constant_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_constant_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_time_constant_u(SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_constant_u(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rc_time_to_voltage(SEXP s_v_in, SEXP s_r, SEXP s_c, SEXP s_v_target) {
  double v_in = rm_num(s_v_in, "v_in");
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double v_target = rm_num(s_v_target, "v_target");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_to_voltage(v_in, r, c, v_target, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rc_time_to_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)4;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_to_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rc_time_to_voltage_u(SEXP s_v_in, SEXP s_r, SEXP s_c, SEXP s_v_target) {
  rm_circuits_measured_t v_in = rm_measured(s_v_in, "v_in");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_measured_t v_target = rm_measured(s_v_target, "v_target");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rc_time_to_voltage_u(v_in, r, c, v_target, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_reactance_capacitor(SEXP s_frequency_hz, SEXP s_capacitance_f) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double capacitance_f = rm_num(s_capacitance_f, "capacitance_f");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_capacitor(frequency_hz, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_reactance_capacitor_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_capacitor_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_reactance_capacitor_u(SEXP s_frequency_hz, SEXP s_capacitance_f) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t capacitance_f = rm_measured(s_capacitance_f, "capacitance_f");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_capacitor_u(frequency_hz, capacitance_f, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_reactance_inductor(SEXP s_frequency_hz, SEXP s_inductance_h) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_inductor(frequency_hz, inductance_h, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_reactance_inductor_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_inductor_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_reactance_inductor_u(SEXP s_frequency_hz, SEXP s_inductance_h) {
  rm_circuits_measured_t frequency_hz = rm_measured(s_frequency_hz, "frequency_hz");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_reactance_inductor_u(frequency_hz, inductance_h, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_resistor_best_pair(SEXP s_value, SEXP s_series) {
  double value = rm_num(s_value, "value");
  int32_t series = rm_series(s_series, "series");
  rm_circuits_pair_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_best_pair(value, series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_pair(&o0);
}

static SEXP rm_r_resistor_color_code(SEXP s_value, SEXP s_tolerance_percent, SEXP s_bands) {
  double value = rm_num(s_value, "value");
  double tolerance_percent = rm_num(s_tolerance_percent, "tolerance_percent");
  size_t bands = (size_t)rm_uint(s_bands, "bands", 9007199254740992.0);
  size_t o0_n = rm_band_count(bands);
  int32_t *o0 = (int32_t *)R_alloc(o0_n + 1, sizeof(int32_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_color_code(value, tolerance_percent, bands, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_colors(o0, o0_n);
}

static SEXP rm_r_resistor_color_code_propagate(SEXP s_tolerance_percent, SEXP s_bands, SEXP s_input) {
  double tolerance_percent = rm_num(s_tolerance_percent, "tolerance_percent");
  size_t bands = (size_t)rm_uint(s_bands, "bands", 9007199254740992.0);
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  size_t o0_n = rm_band_count(bands);
  int32_t *o0 = (int32_t *)R_alloc(o0_n + 1, sizeof(int32_t));
  rm_circuits_uncertain_t o1 = {0};
  size_t o2_n = (size_t)1;
  double *o2 = (double *)R_alloc(o2_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_color_code_propagate(input_v, input_d, input_c, tolerance_percent, bands, o0, &o1, o2, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 3));
  SET_VECTOR_ELT(result, 0, rm_out_colors(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_uncertain(&o1));
  SET_VECTOR_ELT(result, 2, rm_out_doubles(o2, o2_n));
  rm_names(result, 3, "colors", "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_resistor_color_code_u(SEXP s_value, SEXP s_tolerance_percent, SEXP s_bands) {
  rm_circuits_measured_t value = rm_measured(s_value, "value");
  double tolerance_percent = rm_num(s_tolerance_percent, "tolerance_percent");
  size_t bands = (size_t)rm_uint(s_bands, "bands", 9007199254740992.0);
  size_t o0_n = rm_band_count(bands);
  int32_t *o0 = (int32_t *)R_alloc(o0_n + 1, sizeof(int32_t));
  rm_circuits_uncertain_t o1 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_color_code_u(value, tolerance_percent, bands, o0, &o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_colors(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_uncertain(&o1));
  rm_names(result, 2, "colors", "result");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_resistor_from_colors(SEXP s_bands) {
  size_t bands_n = 0;
  const int32_t *bands = rm_colors_in(s_bands, "bands", &bands_n);
  rm_circuits_resistor_colors_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_from_colors(bands, bands_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_rcolors(&o0);
}

static SEXP rm_r_resistor_from_mark(SEXP s_text) {
  size_t text_n = 0;
  const uint8_t *text = rm_text(s_text, "text", &text_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_resistor_from_mark(text, text_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rl_cutoff_hz(SEXP s_r, SEXP s_inductance_h) {
  double r = rm_num(s_r, "r");
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_cutoff_hz(r, inductance_h, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rl_cutoff_hz_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_cutoff_hz_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rl_cutoff_hz_u(SEXP s_r, SEXP s_inductance_h) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_cutoff_hz_u(r, inductance_h, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_rl_time_constant(SEXP s_inductance_h, SEXP s_r) {
  double inductance_h = rm_num(s_inductance_h, "inductance_h");
  double r = rm_num(s_r, "r");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_time_constant(inductance_h, r, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_rl_time_constant_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_time_constant_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_rl_time_constant_u(SEXP s_inductance_h, SEXP s_r) {
  rm_circuits_measured_t inductance_h = rm_measured(s_inductance_h, "inductance_h");
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_rl_time_constant_u(inductance_h, r, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_series(SEXP s_values) {
  size_t values_n = 0;
  const double *values = rm_doubles(s_values, "values", &values_n);
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_series(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_series_tolerance_percent(SEXP s_series) {
  int32_t series = rm_series(s_series, "series");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_series_tolerance_percent(series, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_series_u(SEXP s_values) {
  size_t values_n = 0;
  const rm_circuits_measured_t *values = rm_measureds(s_values, "values", &values_n);
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_series_u(values, values_n, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_timer_555_astable(SEXP s_ra, SEXP s_rb, SEXP s_c) {
  double ra = rm_num(s_ra, "ra");
  double rb = rm_num(s_rb, "rb");
  double c = rm_num(s_c, "c");
  rm_circuits_astable555_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_astable(ra, rb, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_astable(&o0);
}

static SEXP rm_r_timer_555_astable_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  size_t o0_n = (size_t)5;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  size_t o1_n = (size_t)15;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_astable_propagate(input_v, input_d, input_c, o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertains(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "jacobian");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_timer_555_astable_u(SEXP s_ra, SEXP s_rb, SEXP s_c) {
  rm_circuits_measured_t ra = rm_measured(s_ra, "ra");
  rm_circuits_measured_t rb = rm_measured(s_rb, "rb");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  size_t o0_n = (size_t)5;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_astable_u(ra, rb, c, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertains(o0, o0_n);
}

static SEXP rm_r_timer_555_monostable(SEXP s_r, SEXP s_c) {
  double r = rm_num(s_r, "r");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_monostable(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_timer_555_monostable_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 2, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)2;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_monostable_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_timer_555_monostable_u(SEXP s_r, SEXP s_c) {
  rm_circuits_measured_t r = rm_measured(s_r, "r");
  rm_circuits_measured_t c = rm_measured(s_c, "c");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_monostable_u(r, c, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_timer_555_parts(SEXP s_frequency_hz, SEXP s_duty, SEXP s_series, SEXP s_c) {
  double frequency_hz = rm_num(s_frequency_hz, "frequency_hz");
  double duty = rm_num(s_duty, "duty");
  int32_t series = rm_series(s_series, "series");
  double c = rm_num(s_c, "c");
  double o0 = 0;
  double o1 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_timer_555_parts(frequency_hz, duty, series, c, &o0, &o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, ScalarReal(o0));
  SET_VECTOR_ELT(result, 1, ScalarReal(o1));
  rm_names(result, 2, "ra", "rb");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_tolerance(SEXP s_value, SEXP s_percent) {
  double value = rm_num(s_value, "value");
  double percent = rm_num(s_percent, "percent");
  rm_circuits_measured_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_tolerance(value, percent, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_measured(&o0);
}

static SEXP rm_r_voltage_divider(SEXP s_v_in, SEXP s_r_top, SEXP s_r_bottom) {
  double v_in = rm_num(s_v_in, "v_in");
  double r_top = rm_num(s_r_top, "r_top");
  double r_bottom = rm_num(s_r_bottom, "r_bottom");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider(v_in, r_top, r_bottom, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_voltage_divider_loaded(SEXP s_v_in, SEXP s_r_top, SEXP s_r_bottom, SEXP s_r_load) {
  double v_in = rm_num(s_v_in, "v_in");
  double r_top = rm_num(s_r_top, "r_top");
  double r_bottom = rm_num(s_r_bottom, "r_bottom");
  double r_load = rm_num(s_r_load, "r_load");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider_loaded(v_in, r_top, r_bottom, r_load, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_voltage_divider_loaded_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 4, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)4;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider_loaded_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_voltage_divider_loaded_u(SEXP s_v_in, SEXP s_r_top, SEXP s_r_bottom, SEXP s_r_load) {
  rm_circuits_measured_t v_in = rm_measured(s_v_in, "v_in");
  rm_circuits_measured_t r_top = rm_measured(s_r_top, "r_top");
  rm_circuits_measured_t r_bottom = rm_measured(s_r_bottom, "r_bottom");
  rm_circuits_measured_t r_load = rm_measured(s_r_load, "r_load");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider_loaded_u(v_in, r_top, r_bottom, r_load, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_voltage_divider_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_voltage_divider_u(SEXP s_v_in, SEXP s_r_top, SEXP s_r_bottom) {
  rm_circuits_measured_t v_in = rm_measured(s_v_in, "v_in");
  rm_circuits_measured_t r_top = rm_measured(s_r_top, "r_top");
  rm_circuits_measured_t r_bottom = rm_measured(s_r_bottom, "r_bottom");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_voltage_divider_u(v_in, r_top, r_bottom, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_watt_from_dbm(SEXP s_dbm) {
  double dbm = rm_num(s_dbm, "dbm");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_watt_from_dbm(dbm, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_watt_from_dbm_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 1, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)1;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_watt_from_dbm_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_watt_from_dbm_u(SEXP s_dbm) {
  rm_circuits_measured_t dbm = rm_measured(s_dbm, "dbm");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_watt_from_dbm_u(dbm, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_wheatstone_unknown(SEXP s_r1, SEXP s_r2, SEXP s_r3) {
  double r1 = rm_num(s_r1, "r1");
  double r2 = rm_num(s_r2, "r2");
  double r3 = rm_num(s_r3, "r3");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_unknown(r1, r2, r3, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_wheatstone_unknown_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_unknown_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_wheatstone_unknown_u(SEXP s_r1, SEXP s_r2, SEXP s_r3) {
  rm_circuits_measured_t r1 = rm_measured(s_r1, "r1");
  rm_circuits_measured_t r2 = rm_measured(s_r2, "r2");
  rm_circuits_measured_t r3 = rm_measured(s_r3, "r3");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_unknown_u(r1, r2, r3, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_wheatstone_voltage(SEXP s_v_in, SEXP s_r1, SEXP s_r2, SEXP s_r3, SEXP s_r4) {
  double v_in = rm_num(s_v_in, "v_in");
  double r1 = rm_num(s_r1, "r1");
  double r2 = rm_num(s_r2, "r2");
  double r3 = rm_num(s_r3, "r3");
  double r4 = rm_num(s_r4, "r4");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_voltage(v_in, r1, r2, r3, r4, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_wheatstone_voltage_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 5, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)5;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_voltage_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_wheatstone_voltage_u(SEXP s_v_in, SEXP s_r1, SEXP s_r2, SEXP s_r3, SEXP s_r4) {
  rm_circuits_measured_t v_in = rm_measured(s_v_in, "v_in");
  rm_circuits_measured_t r1 = rm_measured(s_r1, "r1");
  rm_circuits_measured_t r2 = rm_measured(s_r2, "r2");
  rm_circuits_measured_t r3 = rm_measured(s_r3, "r3");
  rm_circuits_measured_t r4 = rm_measured(s_r4, "r4");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wheatstone_voltage_u(v_in, r1, r2, r3, r4, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_wire_resistance(SEXP s_length_m, SEXP s_area_m2, SEXP s_resistivity_ohm_m) {
  double length_m = rm_num(s_length_m, "length_m");
  double area_m2 = rm_num(s_area_m2, "area_m2");
  double resistivity_ohm_m = rm_num(s_resistivity_ohm_m, "resistivity_ohm_m");
  double o0 = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wire_resistance(length_m, area_m2, resistivity_ohm_m, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return ScalarReal(o0);
}

static SEXP rm_r_wire_resistance_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  rm_circuits_uncertain_t o0 = {0};
  size_t o1_n = (size_t)3;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wire_resistance_propagate(input_v, input_d, input_c, &o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertain(&o0));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "gradient");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_wire_resistance_u(SEXP s_length_m, SEXP s_area_m2, SEXP s_resistivity_ohm_m) {
  rm_circuits_measured_t length_m = rm_measured(s_length_m, "length_m");
  rm_circuits_measured_t area_m2 = rm_measured(s_area_m2, "area_m2");
  rm_circuits_measured_t resistivity_ohm_m = rm_measured(s_resistivity_ohm_m, "resistivity_ohm_m");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wire_resistance_u(length_m, area_m2, resistivity_ohm_m, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_wire_voltage_drop(SEXP s_current_a, SEXP s_length_m, SEXP s_area_mm2, SEXP s_resistivity_ohm_m, SEXP s_v_supply, SEXP s_circuit) {
  double current_a = rm_num(s_current_a, "current_a");
  double length_m = rm_num(s_length_m, "length_m");
  double area_mm2 = rm_num(s_area_mm2, "area_mm2");
  double resistivity_ohm_m = rm_num(s_resistivity_ohm_m, "resistivity_ohm_m");
  double v_supply = rm_num(s_v_supply, "v_supply");
  int32_t circuit = (int32_t)rm_int(s_circuit, "circuit");
  rm_circuits_wire_voltage_drop_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wire_voltage_drop(current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_wiredrop(&o0);
}

static SEXP rm_r_wire_voltage_drop_u(SEXP s_current_a, SEXP s_length_m, SEXP s_area_mm2, SEXP s_resistivity_ohm_m, SEXP s_v_supply, SEXP s_circuit) {
  rm_circuits_measured_t current_a = rm_measured(s_current_a, "current_a");
  rm_circuits_measured_t length_m = rm_measured(s_length_m, "length_m");
  rm_circuits_measured_t area_mm2 = rm_measured(s_area_mm2, "area_mm2");
  rm_circuits_measured_t resistivity_ohm_m = rm_measured(s_resistivity_ohm_m, "resistivity_ohm_m");
  rm_circuits_measured_t v_supply = rm_measured(s_v_supply, "v_supply");
  int32_t circuit = (int32_t)rm_int(s_circuit, "circuit");
  rm_circuits_uncertain_t o0 = {0};
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wire_voltage_drop_u(current_a, length_m, area_mm2, resistivity_ohm_m, v_supply, circuit, &o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertain(&o0);
}

static SEXP rm_r_wye_to_delta(SEXP s_r_a, SEXP s_r_b, SEXP s_r_c) {
  double r_a = rm_num(s_r_a, "r_a");
  double r_b = rm_num(s_r_b, "r_b");
  double r_c = rm_num(s_r_c, "r_c");
  size_t o0_n = (size_t)3;
  double *o0 = (double *)R_alloc(o0_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wye_to_delta(r_a, r_b, r_c, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_doubles(o0, o0_n);
}

static SEXP rm_r_wye_to_delta_propagate(SEXP s_input) {
  const double *input_v, *input_d, *input_c;
  rm_group(s_input, 3, &input_v, &input_d, &input_c);
  size_t o0_n = (size_t)3;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  size_t o1_n = (size_t)9;
  double *o1 = (double *)R_alloc(o1_n + 1, sizeof(double));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wye_to_delta_propagate(input_v, input_d, input_c, o0, o1, &detail);
  if (status != 0) rm_fail(status, &detail);
  SEXP result = PROTECT(allocVector(VECSXP, 2));
  SET_VECTOR_ELT(result, 0, rm_out_uncertains(o0, o0_n));
  SET_VECTOR_ELT(result, 1, rm_out_doubles(o1, o1_n));
  rm_names(result, 2, "result", "jacobian");
  UNPROTECT(1);
  return result;
}

static SEXP rm_r_wye_to_delta_u(SEXP s_r_a, SEXP s_r_b, SEXP s_r_c) {
  rm_circuits_measured_t r_a = rm_measured(s_r_a, "r_a");
  rm_circuits_measured_t r_b = rm_measured(s_r_b, "r_b");
  rm_circuits_measured_t r_c = rm_measured(s_r_c, "r_c");
  size_t o0_n = (size_t)3;
  rm_circuits_uncertain_t *o0 = (rm_circuits_uncertain_t *)R_alloc(o0_n + 1, sizeof(rm_circuits_uncertain_t));
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_wye_to_delta_u(r_a, r_b, r_c, o0, &detail);
  if (status != 0) rm_fail(status, &detail);
  return rm_out_uncertains(o0, o0_n);
}

static const R_CallMethodDef rm_call_table[] = {
  {"rm_adc_code", (DL_FUNC)&rm_r_adc_code, 3},
  {"rm_adc_voltage", (DL_FUNC)&rm_r_adc_voltage, 3},
  {"rm_adc_voltage_propagate", (DL_FUNC)&rm_r_adc_voltage_propagate, 3},
  {"rm_adc_voltage_u", (DL_FUNC)&rm_r_adc_voltage_u, 3},
  {"rm_amplitude_ratio_from_db", (DL_FUNC)&rm_r_amplitude_ratio_from_db, 1},
  {"rm_amplitude_ratio_from_db_propagate", (DL_FUNC)&rm_r_amplitude_ratio_from_db_propagate, 1},
  {"rm_amplitude_ratio_from_db_u", (DL_FUNC)&rm_r_amplitude_ratio_from_db_u, 1},
  {"rm_awg_area_mm2", (DL_FUNC)&rm_r_awg_area_mm2, 1},
  {"rm_awg_diameter_mm", (DL_FUNC)&rm_r_awg_diameter_mm, 1},
  {"rm_awg_from_diameter_mm", (DL_FUNC)&rm_r_awg_from_diameter_mm, 1},
  {"rm_awg_from_diameter_mm_propagate", (DL_FUNC)&rm_r_awg_from_diameter_mm_propagate, 1},
  {"rm_awg_from_diameter_mm_u", (DL_FUNC)&rm_r_awg_from_diameter_mm_u, 1},
  {"rm_bandwidth_hz", (DL_FUNC)&rm_r_bandwidth_hz, 2},
  {"rm_bandwidth_hz_propagate", (DL_FUNC)&rm_r_bandwidth_hz_propagate, 1},
  {"rm_bandwidth_hz_u", (DL_FUNC)&rm_r_bandwidth_hz_u, 2},
  {"rm_battery_life_h", (DL_FUNC)&rm_r_battery_life_h, 2},
  {"rm_battery_life_h_propagate", (DL_FUNC)&rm_r_battery_life_h_propagate, 1},
  {"rm_battery_life_h_u", (DL_FUNC)&rm_r_battery_life_h_u, 2},
  {"rm_capacitor_energy_j", (DL_FUNC)&rm_r_capacitor_energy_j, 2},
  {"rm_capacitor_energy_j_propagate", (DL_FUNC)&rm_r_capacitor_energy_j_propagate, 1},
  {"rm_capacitor_energy_j_u", (DL_FUNC)&rm_r_capacitor_energy_j_u, 2},
  {"rm_capacitor_from_mark", (DL_FUNC)&rm_r_capacitor_from_mark, 1},
  {"rm_capacitors_parallel", (DL_FUNC)&rm_r_capacitors_parallel, 1},
  {"rm_capacitors_parallel_u", (DL_FUNC)&rm_r_capacitors_parallel_u, 1},
  {"rm_capacitors_series", (DL_FUNC)&rm_r_capacitors_series, 1},
  {"rm_capacitors_series_u", (DL_FUNC)&rm_r_capacitors_series_u, 1},
  {"rm_current_divider", (DL_FUNC)&rm_r_current_divider, 3},
  {"rm_current_divider_propagate", (DL_FUNC)&rm_r_current_divider_propagate, 1},
  {"rm_current_divider_u", (DL_FUNC)&rm_r_current_divider_u, 3},
  {"rm_db_from_amplitude_ratio", (DL_FUNC)&rm_r_db_from_amplitude_ratio, 1},
  {"rm_db_from_amplitude_ratio_propagate", (DL_FUNC)&rm_r_db_from_amplitude_ratio_propagate, 1},
  {"rm_db_from_amplitude_ratio_u", (DL_FUNC)&rm_r_db_from_amplitude_ratio_u, 1},
  {"rm_db_from_power_ratio", (DL_FUNC)&rm_r_db_from_power_ratio, 1},
  {"rm_db_from_power_ratio_propagate", (DL_FUNC)&rm_r_db_from_power_ratio_propagate, 1},
  {"rm_db_from_power_ratio_u", (DL_FUNC)&rm_r_db_from_power_ratio_u, 1},
  {"rm_dbm_from_watt", (DL_FUNC)&rm_r_dbm_from_watt, 1},
  {"rm_dbm_from_watt_propagate", (DL_FUNC)&rm_r_dbm_from_watt_propagate, 1},
  {"rm_dbm_from_watt_u", (DL_FUNC)&rm_r_dbm_from_watt_u, 1},
  {"rm_delta_to_wye", (DL_FUNC)&rm_r_delta_to_wye, 3},
  {"rm_delta_to_wye_propagate", (DL_FUNC)&rm_r_delta_to_wye_propagate, 1},
  {"rm_delta_to_wye_u", (DL_FUNC)&rm_r_delta_to_wye_u, 3},
  {"rm_divider_best_pair", (DL_FUNC)&rm_r_divider_best_pair, 4},
  {"rm_divider_from_e_series", (DL_FUNC)&rm_r_divider_from_e_series, 5},
  {"rm_e_series_above", (DL_FUNC)&rm_r_e_series_above, 2},
  {"rm_e_series_above_propagate", (DL_FUNC)&rm_r_e_series_above_propagate, 2},
  {"rm_e_series_above_u", (DL_FUNC)&rm_r_e_series_above_u, 2},
  {"rm_e_series_below", (DL_FUNC)&rm_r_e_series_below, 2},
  {"rm_e_series_below_propagate", (DL_FUNC)&rm_r_e_series_below_propagate, 2},
  {"rm_e_series_below_u", (DL_FUNC)&rm_r_e_series_below_u, 2},
  {"rm_e_series_values", (DL_FUNC)&rm_r_e_series_values, 1},
  {"rm_identity", (DL_FUNC)&rm_r_identity, 1},
  {"rm_impedance_rlc_parallel", (DL_FUNC)&rm_r_impedance_rlc_parallel, 4},
  {"rm_impedance_rlc_parallel_propagate", (DL_FUNC)&rm_r_impedance_rlc_parallel_propagate, 1},
  {"rm_impedance_rlc_parallel_u", (DL_FUNC)&rm_r_impedance_rlc_parallel_u, 4},
  {"rm_impedance_rlc_series", (DL_FUNC)&rm_r_impedance_rlc_series, 4},
  {"rm_impedance_rlc_series_propagate", (DL_FUNC)&rm_r_impedance_rlc_series_propagate, 1},
  {"rm_impedance_rlc_series_u", (DL_FUNC)&rm_r_impedance_rlc_series_u, 4},
  {"rm_inductor_energy_j", (DL_FUNC)&rm_r_inductor_energy_j, 2},
  {"rm_inductor_energy_j_propagate", (DL_FUNC)&rm_r_inductor_energy_j_propagate, 1},
  {"rm_inductor_energy_j_u", (DL_FUNC)&rm_r_inductor_energy_j_u, 2},
  {"rm_is_e_series", (DL_FUNC)&rm_r_is_e_series, 2},
  {"rm_lc_resonance_hz", (DL_FUNC)&rm_r_lc_resonance_hz, 2},
  {"rm_lc_resonance_hz_propagate", (DL_FUNC)&rm_r_lc_resonance_hz_propagate, 1},
  {"rm_lc_resonance_hz_u", (DL_FUNC)&rm_r_lc_resonance_hz_u, 2},
  {"rm_led_resistor", (DL_FUNC)&rm_r_led_resistor, 3},
  {"rm_led_resistor_from_e_series", (DL_FUNC)&rm_r_led_resistor_from_e_series, 5},
  {"rm_led_resistor_power_w", (DL_FUNC)&rm_r_led_resistor_power_w, 3},
  {"rm_led_resistor_power_w_propagate", (DL_FUNC)&rm_r_led_resistor_power_w_propagate, 1},
  {"rm_led_resistor_power_w_u", (DL_FUNC)&rm_r_led_resistor_power_w_u, 3},
  {"rm_led_resistor_propagate", (DL_FUNC)&rm_r_led_resistor_propagate, 1},
  {"rm_led_resistor_u", (DL_FUNC)&rm_r_led_resistor_u, 3},
  {"rm_nearest_e_series", (DL_FUNC)&rm_r_nearest_e_series, 2},
  {"rm_nearest_e_series_propagate", (DL_FUNC)&rm_r_nearest_e_series_propagate, 2},
  {"rm_nearest_e_series_u", (DL_FUNC)&rm_r_nearest_e_series_u, 2},
  {"rm_ohms_law_current", (DL_FUNC)&rm_r_ohms_law_current, 2},
  {"rm_ohms_law_current_propagate", (DL_FUNC)&rm_r_ohms_law_current_propagate, 1},
  {"rm_ohms_law_current_u", (DL_FUNC)&rm_r_ohms_law_current_u, 2},
  {"rm_ohms_law_resistance", (DL_FUNC)&rm_r_ohms_law_resistance, 2},
  {"rm_ohms_law_resistance_propagate", (DL_FUNC)&rm_r_ohms_law_resistance_propagate, 1},
  {"rm_ohms_law_resistance_u", (DL_FUNC)&rm_r_ohms_law_resistance_u, 2},
  {"rm_ohms_law_voltage", (DL_FUNC)&rm_r_ohms_law_voltage, 2},
  {"rm_ohms_law_voltage_propagate", (DL_FUNC)&rm_r_ohms_law_voltage_propagate, 1},
  {"rm_ohms_law_voltage_u", (DL_FUNC)&rm_r_ohms_law_voltage_u, 2},
  {"rm_opamp_bandwidth_hz", (DL_FUNC)&rm_r_opamp_bandwidth_hz, 2},
  {"rm_opamp_bandwidth_hz_propagate", (DL_FUNC)&rm_r_opamp_bandwidth_hz_propagate, 1},
  {"rm_opamp_bandwidth_hz_u", (DL_FUNC)&rm_r_opamp_bandwidth_hz_u, 2},
  {"rm_opamp_gain_inverting", (DL_FUNC)&rm_r_opamp_gain_inverting, 2},
  {"rm_opamp_gain_inverting_propagate", (DL_FUNC)&rm_r_opamp_gain_inverting_propagate, 1},
  {"rm_opamp_gain_inverting_u", (DL_FUNC)&rm_r_opamp_gain_inverting_u, 2},
  {"rm_opamp_gain_noninverting", (DL_FUNC)&rm_r_opamp_gain_noninverting, 2},
  {"rm_opamp_gain_noninverting_propagate", (DL_FUNC)&rm_r_opamp_gain_noninverting_propagate, 1},
  {"rm_opamp_gain_noninverting_u", (DL_FUNC)&rm_r_opamp_gain_noninverting_u, 2},
  {"rm_opamp_output_difference", (DL_FUNC)&rm_r_opamp_output_difference, 3},
  {"rm_opamp_output_difference_propagate", (DL_FUNC)&rm_r_opamp_output_difference_propagate, 1},
  {"rm_opamp_output_difference_u", (DL_FUNC)&rm_r_opamp_output_difference_u, 3},
  {"rm_parallel", (DL_FUNC)&rm_r_parallel, 1},
  {"rm_parallel_exact", (DL_FUNC)&rm_r_parallel_exact, 1},
  {"rm_parallel_u", (DL_FUNC)&rm_r_parallel_u, 1},
  {"rm_power_from_current", (DL_FUNC)&rm_r_power_from_current, 2},
  {"rm_power_from_current_propagate", (DL_FUNC)&rm_r_power_from_current_propagate, 1},
  {"rm_power_from_current_u", (DL_FUNC)&rm_r_power_from_current_u, 2},
  {"rm_power_from_voltage", (DL_FUNC)&rm_r_power_from_voltage, 2},
  {"rm_power_from_voltage_propagate", (DL_FUNC)&rm_r_power_from_voltage_propagate, 1},
  {"rm_power_from_voltage_u", (DL_FUNC)&rm_r_power_from_voltage_u, 2},
  {"rm_power_ratio_from_db", (DL_FUNC)&rm_r_power_ratio_from_db, 1},
  {"rm_power_ratio_from_db_propagate", (DL_FUNC)&rm_r_power_ratio_from_db_propagate, 1},
  {"rm_power_ratio_from_db_u", (DL_FUNC)&rm_r_power_ratio_from_db_u, 1},
  {"rm_quality_factor_parallel", (DL_FUNC)&rm_r_quality_factor_parallel, 3},
  {"rm_quality_factor_parallel_propagate", (DL_FUNC)&rm_r_quality_factor_parallel_propagate, 1},
  {"rm_quality_factor_parallel_u", (DL_FUNC)&rm_r_quality_factor_parallel_u, 3},
  {"rm_quality_factor_series", (DL_FUNC)&rm_r_quality_factor_series, 3},
  {"rm_quality_factor_series_propagate", (DL_FUNC)&rm_r_quality_factor_series_propagate, 1},
  {"rm_quality_factor_series_u", (DL_FUNC)&rm_r_quality_factor_series_u, 3},
  {"rm_rc_charge_voltage", (DL_FUNC)&rm_r_rc_charge_voltage, 4},
  {"rm_rc_charge_voltage_propagate", (DL_FUNC)&rm_r_rc_charge_voltage_propagate, 1},
  {"rm_rc_charge_voltage_u", (DL_FUNC)&rm_r_rc_charge_voltage_u, 4},
  {"rm_rc_cutoff_hz", (DL_FUNC)&rm_r_rc_cutoff_hz, 2},
  {"rm_rc_cutoff_hz_propagate", (DL_FUNC)&rm_r_rc_cutoff_hz_propagate, 1},
  {"rm_rc_cutoff_hz_u", (DL_FUNC)&rm_r_rc_cutoff_hz_u, 2},
  {"rm_rc_discharge_voltage", (DL_FUNC)&rm_r_rc_discharge_voltage, 4},
  {"rm_rc_discharge_voltage_propagate", (DL_FUNC)&rm_r_rc_discharge_voltage_propagate, 1},
  {"rm_rc_discharge_voltage_u", (DL_FUNC)&rm_r_rc_discharge_voltage_u, 4},
  {"rm_rc_highpass_gain", (DL_FUNC)&rm_r_rc_highpass_gain, 3},
  {"rm_rc_highpass_gain_propagate", (DL_FUNC)&rm_r_rc_highpass_gain_propagate, 1},
  {"rm_rc_highpass_gain_u", (DL_FUNC)&rm_r_rc_highpass_gain_u, 3},
  {"rm_rc_highpass_phase_rad", (DL_FUNC)&rm_r_rc_highpass_phase_rad, 3},
  {"rm_rc_highpass_phase_rad_propagate", (DL_FUNC)&rm_r_rc_highpass_phase_rad_propagate, 1},
  {"rm_rc_highpass_phase_rad_u", (DL_FUNC)&rm_r_rc_highpass_phase_rad_u, 3},
  {"rm_rc_lowpass_gain", (DL_FUNC)&rm_r_rc_lowpass_gain, 3},
  {"rm_rc_lowpass_gain_propagate", (DL_FUNC)&rm_r_rc_lowpass_gain_propagate, 1},
  {"rm_rc_lowpass_gain_u", (DL_FUNC)&rm_r_rc_lowpass_gain_u, 3},
  {"rm_rc_lowpass_phase_rad", (DL_FUNC)&rm_r_rc_lowpass_phase_rad, 3},
  {"rm_rc_lowpass_phase_rad_propagate", (DL_FUNC)&rm_r_rc_lowpass_phase_rad_propagate, 1},
  {"rm_rc_lowpass_phase_rad_u", (DL_FUNC)&rm_r_rc_lowpass_phase_rad_u, 3},
  {"rm_rc_pair_for_cutoff", (DL_FUNC)&rm_r_rc_pair_for_cutoff, 4},
  {"rm_rc_time_constant", (DL_FUNC)&rm_r_rc_time_constant, 2},
  {"rm_rc_time_constant_propagate", (DL_FUNC)&rm_r_rc_time_constant_propagate, 1},
  {"rm_rc_time_constant_u", (DL_FUNC)&rm_r_rc_time_constant_u, 2},
  {"rm_rc_time_to_voltage", (DL_FUNC)&rm_r_rc_time_to_voltage, 4},
  {"rm_rc_time_to_voltage_propagate", (DL_FUNC)&rm_r_rc_time_to_voltage_propagate, 1},
  {"rm_rc_time_to_voltage_u", (DL_FUNC)&rm_r_rc_time_to_voltage_u, 4},
  {"rm_reactance_capacitor", (DL_FUNC)&rm_r_reactance_capacitor, 2},
  {"rm_reactance_capacitor_propagate", (DL_FUNC)&rm_r_reactance_capacitor_propagate, 1},
  {"rm_reactance_capacitor_u", (DL_FUNC)&rm_r_reactance_capacitor_u, 2},
  {"rm_reactance_inductor", (DL_FUNC)&rm_r_reactance_inductor, 2},
  {"rm_reactance_inductor_propagate", (DL_FUNC)&rm_r_reactance_inductor_propagate, 1},
  {"rm_reactance_inductor_u", (DL_FUNC)&rm_r_reactance_inductor_u, 2},
  {"rm_resistor_best_pair", (DL_FUNC)&rm_r_resistor_best_pair, 2},
  {"rm_resistor_color_code", (DL_FUNC)&rm_r_resistor_color_code, 3},
  {"rm_resistor_color_code_propagate", (DL_FUNC)&rm_r_resistor_color_code_propagate, 3},
  {"rm_resistor_color_code_u", (DL_FUNC)&rm_r_resistor_color_code_u, 3},
  {"rm_resistor_from_colors", (DL_FUNC)&rm_r_resistor_from_colors, 1},
  {"rm_resistor_from_mark", (DL_FUNC)&rm_r_resistor_from_mark, 1},
  {"rm_rl_cutoff_hz", (DL_FUNC)&rm_r_rl_cutoff_hz, 2},
  {"rm_rl_cutoff_hz_propagate", (DL_FUNC)&rm_r_rl_cutoff_hz_propagate, 1},
  {"rm_rl_cutoff_hz_u", (DL_FUNC)&rm_r_rl_cutoff_hz_u, 2},
  {"rm_rl_time_constant", (DL_FUNC)&rm_r_rl_time_constant, 2},
  {"rm_rl_time_constant_propagate", (DL_FUNC)&rm_r_rl_time_constant_propagate, 1},
  {"rm_rl_time_constant_u", (DL_FUNC)&rm_r_rl_time_constant_u, 2},
  {"rm_series", (DL_FUNC)&rm_r_series, 1},
  {"rm_series_tolerance_percent", (DL_FUNC)&rm_r_series_tolerance_percent, 1},
  {"rm_series_u", (DL_FUNC)&rm_r_series_u, 1},
  {"rm_timer_555_astable", (DL_FUNC)&rm_r_timer_555_astable, 3},
  {"rm_timer_555_astable_propagate", (DL_FUNC)&rm_r_timer_555_astable_propagate, 1},
  {"rm_timer_555_astable_u", (DL_FUNC)&rm_r_timer_555_astable_u, 3},
  {"rm_timer_555_monostable", (DL_FUNC)&rm_r_timer_555_monostable, 2},
  {"rm_timer_555_monostable_propagate", (DL_FUNC)&rm_r_timer_555_monostable_propagate, 1},
  {"rm_timer_555_monostable_u", (DL_FUNC)&rm_r_timer_555_monostable_u, 2},
  {"rm_timer_555_parts", (DL_FUNC)&rm_r_timer_555_parts, 4},
  {"rm_tolerance", (DL_FUNC)&rm_r_tolerance, 2},
  {"rm_voltage_divider", (DL_FUNC)&rm_r_voltage_divider, 3},
  {"rm_voltage_divider_loaded", (DL_FUNC)&rm_r_voltage_divider_loaded, 4},
  {"rm_voltage_divider_loaded_propagate", (DL_FUNC)&rm_r_voltage_divider_loaded_propagate, 1},
  {"rm_voltage_divider_loaded_u", (DL_FUNC)&rm_r_voltage_divider_loaded_u, 4},
  {"rm_voltage_divider_propagate", (DL_FUNC)&rm_r_voltage_divider_propagate, 1},
  {"rm_voltage_divider_u", (DL_FUNC)&rm_r_voltage_divider_u, 3},
  {"rm_watt_from_dbm", (DL_FUNC)&rm_r_watt_from_dbm, 1},
  {"rm_watt_from_dbm_propagate", (DL_FUNC)&rm_r_watt_from_dbm_propagate, 1},
  {"rm_watt_from_dbm_u", (DL_FUNC)&rm_r_watt_from_dbm_u, 1},
  {"rm_wheatstone_unknown", (DL_FUNC)&rm_r_wheatstone_unknown, 3},
  {"rm_wheatstone_unknown_propagate", (DL_FUNC)&rm_r_wheatstone_unknown_propagate, 1},
  {"rm_wheatstone_unknown_u", (DL_FUNC)&rm_r_wheatstone_unknown_u, 3},
  {"rm_wheatstone_voltage", (DL_FUNC)&rm_r_wheatstone_voltage, 5},
  {"rm_wheatstone_voltage_propagate", (DL_FUNC)&rm_r_wheatstone_voltage_propagate, 1},
  {"rm_wheatstone_voltage_u", (DL_FUNC)&rm_r_wheatstone_voltage_u, 5},
  {"rm_wire_resistance", (DL_FUNC)&rm_r_wire_resistance, 3},
  {"rm_wire_resistance_propagate", (DL_FUNC)&rm_r_wire_resistance_propagate, 1},
  {"rm_wire_resistance_u", (DL_FUNC)&rm_r_wire_resistance_u, 3},
  {"rm_wire_voltage_drop", (DL_FUNC)&rm_r_wire_voltage_drop, 6},
  {"rm_wire_voltage_drop_u", (DL_FUNC)&rm_r_wire_voltage_drop_u, 6},
  {"rm_wye_to_delta", (DL_FUNC)&rm_r_wye_to_delta, 3},
  {"rm_wye_to_delta_propagate", (DL_FUNC)&rm_r_wye_to_delta_propagate, 1},
  {"rm_wye_to_delta_u", (DL_FUNC)&rm_r_wye_to_delta_u, 3},
  {"rm_set_env", (DL_FUNC)&rm_set_env, 1},
  {NULL, NULL, 0}
};

void R_init_ricemathcircuits(DllInfo *dll) {
  R_registerRoutines(dll, NULL, rm_call_table, NULL, NULL);
  R_useDynamicSymbols(dll, FALSE);
}
