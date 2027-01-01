/* Written by tools/gen_capi.py. Do not edit by hand.
 * All pointers must be aligned and valid, including empty arrays.
 * Output, first_error and detail must be disjoint from each other and all inputs.
 * Length errors leave output unchanged. Otherwise all rows are written; invalid rows get NaN.
 * Return status/detail describe the first invalid row. first_error receives its index,
 * or SIZE_MAX for success and length errors. Null/oversized arguments leave it unchanged.
 */
#ifndef RICEMATH_CIRCUITS_BATCH_H
#define RICEMATH_CIRCUITS_BATCH_H
#include "ricemath_circuits.h"
#ifdef __cplusplus
extern "C" {
#endif
int32_t rm_circuits_ohms_law_voltage_batch(const double *current, size_t current_len, const double *resistance, size_t resistance_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_batch(const double *v_in, size_t v_in_len, const double *r_top, size_t r_top_len, const double *r_bottom, size_t r_bottom_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_cutoff_hz_batch(const double *r, size_t r_len, const double *c, size_t c_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
int32_t rm_circuits_lc_resonance_hz_batch(const double *inductance_h, size_t inductance_h_len, const double *capacitance_f, size_t capacitance_f_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_batch(const double *v_supply, size_t v_supply_len, const double *v_forward, size_t v_forward_len, const double *current_a, size_t current_a_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_power_ratio_batch(const double *ratio, size_t ratio_len, double *out, size_t out_len, size_t *first_error, rm_circuits_detail_t *detail);
#ifdef __cplusplus
}
#endif
#endif
