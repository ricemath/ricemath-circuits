/* ricemath_circuits.h: C interface of ricemath-circuits.
 * Written by tools/gen_capi.py from capi/src/lib.rs. Do not edit by hand.
 *
 * Every function returns a status: 0 on success, else one of the RM_CIRCUITS_* kinds.
 * The last argument is an optional detail (may be NULL). On an error the outputs are unchanged, except for batch calls (see batch header).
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
typedef struct { double exact_ohm; double resistor_ohm; double real_current_a; double resistor_power_w; double led_power_w; double supply_power_w; double efficiency; } rm_circuits_led_resistor_choice_t;
typedef struct { double r_top; double r_bottom; double real_v_out; double error_percent; double current_a; double power_top_w; double power_bottom_w; double source_resistance_ohm; } rm_circuits_divider_choice_t;
typedef struct { double resistance_ohm; double drop_v; double drop_percent; double load_voltage_v; double loss_w; } rm_circuits_wire_voltage_drop_t;
typedef struct { double real; double imag; double magnitude; double phase_rad; } rm_circuits_impedance_t;
/* kind: 0 single, 1 series, 2 parallel */
typedef struct { int32_t kind; double first; double second; double value; } rm_circuits_pair_t;
typedef struct { double value; double tolerance_percent; int32_t has_temp_coeff; double temp_coeff_ppm; } rm_circuits_resistor_colors_t;

int32_t rm_circuits_adc_code(double v_in, double v_ref, uint32_t bits, uint32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage(uint32_t code, double v_ref, uint32_t bits, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage_propagate(uint32_t code, uint32_t bits, const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_adc_voltage_u(uint32_t code, rm_circuits_measured_t v_ref, uint32_t bits, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_amplitude_ratio_from_db(double db, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_amplitude_ratio_from_db_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_amplitude_ratio_from_db_u(rm_circuits_measured_t db, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_area_mm2(int32_t gauge, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_diameter_mm(int32_t gauge, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_from_diameter_mm(double diameter_mm, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_from_diameter_mm_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_awg_from_diameter_mm_u(rm_circuits_measured_t diameter_mm, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_bandwidth_hz(double center_hz, double q, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_bandwidth_hz_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_bandwidth_hz_u(rm_circuits_measured_t center_hz, rm_circuits_measured_t q, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_battery_life_h(double capacity_ah, double current_a, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_battery_life_h_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_battery_life_h_u(rm_circuits_measured_t capacity_ah, rm_circuits_measured_t current_a, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitor_energy_j(double capacitance_f, double voltage, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitor_energy_j_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitor_energy_j_u(rm_circuits_measured_t capacitance_f, rm_circuits_measured_t voltage, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitor_from_mark(const uint8_t *text_ptr, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitors_parallel(const double *values, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitors_parallel_u(const rm_circuits_measured_t *values, size_t len, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitors_series(const double *values, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_capacitors_series_u(const rm_circuits_measured_t *values, size_t len, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_current_divider(double i_in, double r_branch, double r_other, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_current_divider_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_current_divider_u(rm_circuits_measured_t i_in, rm_circuits_measured_t r_branch, rm_circuits_measured_t r_other, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_amplitude_ratio(double ratio, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_amplitude_ratio_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_amplitude_ratio_u(rm_circuits_measured_t ratio, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_power_ratio(double ratio, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_power_ratio_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_db_from_power_ratio_u(rm_circuits_measured_t ratio, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_dbm_from_watt(double watt, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_dbm_from_watt_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_dbm_from_watt_u(rm_circuits_measured_t watt, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_delta_to_wye(double r_ab, double r_bc, double r_ca, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_delta_to_wye_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *jacobian, rm_circuits_detail_t *detail);
int32_t rm_circuits_delta_to_wye_u(rm_circuits_measured_t r_ab, rm_circuits_measured_t r_bc, rm_circuits_measured_t r_ca, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_divider_best_pair(double ratio, int32_t series, double total_min, double total_max, double *top, double *bottom, rm_circuits_detail_t *detail);
int32_t rm_circuits_divider_from_e_series(double v_in, double v_out, int32_t series, double total_min, double total_max, rm_circuits_divider_choice_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_above(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_above_propagate(const double *values, const double *std_devs, const double *correlation, int32_t series, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_above_u(rm_circuits_measured_t value, int32_t series, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_below(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_below_propagate(const double *values, const double *std_devs, const double *correlation, int32_t series, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_below_u(rm_circuits_measured_t value, int32_t series, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_e_series_values(int32_t series, uint16_t *out, size_t capacity, size_t *needed, rm_circuits_detail_t *detail);
int32_t rm_circuits_identity(double value, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_parallel(double frequency_hz, double r, double inductance_h, double capacitance_f, rm_circuits_impedance_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_parallel_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *jacobian, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_parallel_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t inductance_h, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_series(double frequency_hz, double r, double inductance_h, double capacitance_f, rm_circuits_impedance_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_series_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *jacobian, rm_circuits_detail_t *detail);
int32_t rm_circuits_impedance_rlc_series_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t inductance_h, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_inductor_energy_j(double inductance_h, double current, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_inductor_energy_j_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_inductor_energy_j_u(rm_circuits_measured_t inductance_h, rm_circuits_measured_t current, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_is_e_series(double value, int32_t series, int32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_lc_resonance_hz(double inductance_h, double capacitance_f, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_lc_resonance_hz_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_lc_resonance_hz_u(rm_circuits_measured_t inductance_h, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor(double v_supply, double v_forward, double current_a, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_from_e_series(double v_supply, double v_forward, double current_a, uint32_t leds_in_series, int32_t series, rm_circuits_led_resistor_choice_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_power_w(double v_supply, double v_forward, double current_a, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_power_w_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_power_w_u(rm_circuits_measured_t v_supply, rm_circuits_measured_t v_forward, rm_circuits_measured_t current_a, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_led_resistor_u(rm_circuits_measured_t v_supply, rm_circuits_measured_t v_forward, rm_circuits_measured_t current_a, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_nearest_e_series(double value, int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_nearest_e_series_propagate(const double *values, const double *std_devs, const double *correlation, int32_t series, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_nearest_e_series_u(rm_circuits_measured_t value, int32_t series, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_current(double voltage, double resistance, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_current_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_current_u(rm_circuits_measured_t voltage, rm_circuits_measured_t resistance, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_resistance(double voltage, double current, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_resistance_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_resistance_u(rm_circuits_measured_t voltage, rm_circuits_measured_t current, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_voltage(double current, double resistance, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_ohms_law_voltage_u(rm_circuits_measured_t current, rm_circuits_measured_t resistance, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_bandwidth_hz(double gain_bandwidth_hz, double noise_gain, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_bandwidth_hz_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_bandwidth_hz_u(rm_circuits_measured_t gain_bandwidth_hz, rm_circuits_measured_t noise_gain, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_inverting(double r_f, double r_in, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_inverting_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_inverting_u(rm_circuits_measured_t r_f, rm_circuits_measured_t r_in, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_noninverting(double r_f, double r_g, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_noninverting_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_gain_noninverting_u(rm_circuits_measured_t r_f, rm_circuits_measured_t r_g, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_output_difference(double gain, double v_plus, double v_minus, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_output_difference_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_opamp_output_difference_u(rm_circuits_measured_t gain, rm_circuits_measured_t v_plus, rm_circuits_measured_t v_minus, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_parallel(const double *values, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_parallel_exact(const uint64_t *values, size_t len, uint64_t *numerator, uint64_t *denominator, rm_circuits_detail_t *detail);
int32_t rm_circuits_parallel_u(const rm_circuits_measured_t *values, size_t len, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_current(double current, double resistance, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_current_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_current_u(rm_circuits_measured_t current, rm_circuits_measured_t resistance, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_voltage(double voltage, double resistance, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_from_voltage_u(rm_circuits_measured_t voltage, rm_circuits_measured_t resistance, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_ratio_from_db(double db, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_ratio_from_db_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_power_ratio_from_db_u(rm_circuits_measured_t db, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_parallel(double r, double inductance_h, double capacitance_f, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_parallel_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_parallel_u(rm_circuits_measured_t r, rm_circuits_measured_t inductance_h, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_series(double r, double inductance_h, double capacitance_f, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_series_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_quality_factor_series_u(rm_circuits_measured_t r, rm_circuits_measured_t inductance_h, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_charge_voltage(double v_in, double r, double c, double time_s, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_charge_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_charge_voltage_u(rm_circuits_measured_t v_in, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_measured_t time_s, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_cutoff_hz(double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_cutoff_hz_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_cutoff_hz_u(rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_discharge_voltage(double v_start, double r, double c, double time_s, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_discharge_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_discharge_voltage_u(rm_circuits_measured_t v_start, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_measured_t time_s, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_gain(double frequency_hz, double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_gain_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_gain_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_phase_rad(double frequency_hz, double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_phase_rad_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_highpass_phase_rad_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_gain(double frequency_hz, double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_gain_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_gain_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_phase_rad(double frequency_hz, double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_phase_rad_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_lowpass_phase_rad_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_pair_for_cutoff(double frequency_hz, int32_t series, double c_min_f, double c_max_f, double *r, double *c, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_constant(double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_constant_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_constant_u(rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_to_voltage(double v_in, double r, double c, double v_target, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_to_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rc_time_to_voltage_u(rm_circuits_measured_t v_in, rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_measured_t v_target, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_capacitor(double frequency_hz, double capacitance_f, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_capacitor_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_capacitor_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t capacitance_f, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_inductor(double frequency_hz, double inductance_h, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_inductor_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_reactance_inductor_u(rm_circuits_measured_t frequency_hz, rm_circuits_measured_t inductance_h, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_best_pair(double value, int32_t series, rm_circuits_pair_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code(double value, double tolerance_percent, size_t bands, int32_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code_propagate(const double *values, const double *std_devs, const double *correlation, double tolerance_percent, size_t bands, int32_t *colors, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_color_code_u(rm_circuits_measured_t value, double tolerance_percent, size_t bands, int32_t *colors, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_from_colors(const int32_t *bands, size_t len, rm_circuits_resistor_colors_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_resistor_from_mark(const uint8_t *text_ptr, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_cutoff_hz(double r, double inductance_h, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_cutoff_hz_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_cutoff_hz_u(rm_circuits_measured_t r, rm_circuits_measured_t inductance_h, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_time_constant(double inductance_h, double r, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_time_constant_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_rl_time_constant_u(rm_circuits_measured_t inductance_h, rm_circuits_measured_t r, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series(const double *values, size_t len, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series_tolerance_percent(int32_t series, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_series_u(const rm_circuits_measured_t *values, size_t len, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_astable(double ra, double rb, double c, rm_circuits_astable555_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_astable_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *jacobian, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_astable_u(rm_circuits_measured_t ra, rm_circuits_measured_t rb, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_monostable(double r, double c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_monostable_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_monostable_u(rm_circuits_measured_t r, rm_circuits_measured_t c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_timer_555_parts(double frequency_hz, double duty, int32_t series, double c, double *ra, double *rb, rm_circuits_detail_t *detail);
int32_t rm_circuits_tolerance(double value, double percent, rm_circuits_measured_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider(double v_in, double r_top, double r_bottom, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_loaded(double v_in, double r_top, double r_bottom, double r_load, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_loaded_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_loaded_u(rm_circuits_measured_t v_in, rm_circuits_measured_t r_top, rm_circuits_measured_t r_bottom, rm_circuits_measured_t r_load, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_voltage_divider_u(rm_circuits_measured_t v_in, rm_circuits_measured_t r_top, rm_circuits_measured_t r_bottom, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_watt_from_dbm(double dbm, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_watt_from_dbm_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_watt_from_dbm_u(rm_circuits_measured_t dbm, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_unknown(double r1, double r2, double r3, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_unknown_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_unknown_u(rm_circuits_measured_t r1, rm_circuits_measured_t r2, rm_circuits_measured_t r3, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_voltage(double v_in, double r1, double r2, double r3, double r4, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_voltage_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_wheatstone_voltage_u(rm_circuits_measured_t v_in, rm_circuits_measured_t r1, rm_circuits_measured_t r2, rm_circuits_measured_t r3, rm_circuits_measured_t r4, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wire_resistance(double length_m, double area_m2, double resistivity_ohm_m, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wire_resistance_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *gradient, rm_circuits_detail_t *detail);
int32_t rm_circuits_wire_resistance_u(rm_circuits_measured_t length_m, rm_circuits_measured_t area_m2, rm_circuits_measured_t resistivity_ohm_m, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wire_voltage_drop(double current_a, double length_m, double area_mm2, double resistivity_ohm_m, double v_supply, int32_t circuit, rm_circuits_wire_voltage_drop_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wire_voltage_drop_u(rm_circuits_measured_t current_a, rm_circuits_measured_t length_m, rm_circuits_measured_t area_mm2, rm_circuits_measured_t resistivity_ohm_m, rm_circuits_measured_t v_supply, int32_t circuit, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wye_to_delta(double r_a, double r_b, double r_c, double *out, rm_circuits_detail_t *detail);
int32_t rm_circuits_wye_to_delta_propagate(const double *values, const double *std_devs, const double *correlation, rm_circuits_uncertain_t *out, double *jacobian, rm_circuits_detail_t *detail);
int32_t rm_circuits_wye_to_delta_u(rm_circuits_measured_t r_a, rm_circuits_measured_t r_b, rm_circuits_measured_t r_c, rm_circuits_uncertain_t *out, rm_circuits_detail_t *detail);

#ifdef __cplusplus
}
#endif

#include "ricemath_circuits_batch.h"

#endif
