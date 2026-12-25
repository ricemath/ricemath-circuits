/* ricemath_circuits.h: C interface of ricemath-circuits.
 * Written by tools/gen_capi.py from capi/src/lib.rs. Do not edit by hand.
 *
 * Every function returns a status: 0 on success, else one of the RM_CIRCUITS_* kinds.
 * The last argument is an optional detail (may be NULL). On an error the outputs are unchanged.
 */
#ifndef RICEMATH_CIRCUITS_H
#define RICEMATH_CIRCUITS_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define RM_CIRCUITS_OK 0
#define RM_CIRCUITS_INVALID 1
#define RM_CIRCUITS_LENGTH 2
#define RM_CIRCUITS_OVERFLOW 3
#define RM_CIRCUITS_NULL 4
#define RM_CIRCUITS_INTERNAL 5

typedef struct { int32_t kind; char argument[32]; char reason[96]; } rm_circuits_detail_t;
typedef struct { double value; double std_dev; } rm_circuits_measured_t;
/* warning: 0 none, 1 near limit, 2 outside calibration */
typedef struct { double value; double std_dev; int32_t warning; } rm_circuits_uncertain_t;
typedef struct { double time_high_s; double time_low_s; double period_s; double frequency_hz; double duty; } rm_circuits_astable555_t;
typedef struct { double real; double imag; double magnitude; double phase_rad; } rm_circuits_impedance_t;
/* kind: 0 single, 1 series, 2 parallel */
typedef struct { int32_t kind; double first; double second; double value; } rm_circuits_pair_t;
typedef struct { double value; double tolerance_percent; int32_t has_temp_coeff; double temp_coeff_ppm; } rm_circuits_resistor_colors_t;

int32_t rm_circuits_adc_code(double v_in, double v_ref, uint32_t bits, uint32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage(uint32_t code, double v_ref, uint32_t bits, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage_propagate(uint32_t code, uint32_t bits, const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage_u(uint32_t code, rm_circuits_measured_t v_ref, uint32_t bits, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_area_mm2(int32_t gauge, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_diameter_mm(int32_t gauge, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitor_from_mark(const uint8_t *text_ptr, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_delta_to_wye(double r_ab, double r_bc, double r_ca, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_divider_best_pair(double ratio, int32_t series, double total_min, double total_max, double *top, double *bottom, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_above(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_below(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_values(int32_t series, uint16_t *out, size_t capacity, size_t *needed, rm_circuits_detail_t *detail);
int32_t rm_circuits_identity(double value, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_parallel(double frequency_hz, double r, double inductance_h, double capacitance_f, rm_circuits_impedance_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_series(double frequency_hz, double r, double inductance_h, double capacitance_f, rm_circuits_impedance_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_is_e_series(double value, int32_t series, int32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_nearest_e_series(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_parallel_exact(const uint64_t *values, size_t len, uint64_t *numerator, uint64_t *denominator, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_pair_for_cutoff(double frequency_hz, int32_t series, double c_min_f, double c_max_f, double *r, double *c, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_best_pair(double value, int32_t series, rm_circuits_pair_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code(double value, double tolerance_percent, size_t bands, int32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code_propagate(const double *values, const double *std_devs, const double *correlation, double tolerance_percent, size_t bands, int32_t *colors, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code_u(rm_circuits_measured_t value, double tolerance_percent, size_t bands, int32_t *colors, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_from_colors(const int32_t *bands, size_t len, rm_circuits_resistor_colors_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_from_mark(const uint8_t *text_ptr, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series(const double *values, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series_tolerance_percent(int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series_u(const rm_circuits_measured_t *values, size_t len, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_astable(double ra, double rb, double c, rm_circuits_astable555_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_parts(double frequency_hz, double duty, int32_t series, double c, double *ra, double *rb, rm_circuits_detail_t *detail);
int32_t rm_circuits_tolerance(double value, double percent, rm_circuits_measured_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wye_to_delta(double r_a, double r_b, double r_c, double *out, rm_circuits_detail_t *detail);

#ifdef __cplusplus
}
#endif

#endif
