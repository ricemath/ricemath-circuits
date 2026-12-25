<!-- functions:begin (written by tools/gen_python.py) -->
| Function | Arguments | Result |
| --- | --- | --- |
| `adc_code` | `v_in, v_ref, bits` | int |
| `adc_voltage` | `code, v_ref, bits` | float |
| `adc_voltage_propagate` | `code, bits, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `adc_voltage_u` | `code, v_ref, bits` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `amplitude_ratio_from_db` | `db` | float |
| `amplitude_ratio_from_db_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `amplitude_ratio_from_db_u` | `db` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `awg_area_mm2` | `gauge` | float |
| `awg_diameter_mm` | `gauge` | float |
| `awg_from_diameter_mm` | `diameter_mm` | float |
| `awg_from_diameter_mm_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `awg_from_diameter_mm_u` | `diameter_mm` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `bandwidth_hz` | `center_hz, q` | float |
| `bandwidth_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `bandwidth_hz_u` | `center_hz, q` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `battery_life_h` | `capacity_ah, current_a` | float |
| `battery_life_h_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `battery_life_h_u` | `capacity_ah, current_a` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitor_energy_j` | `capacitance_f, voltage` | float |
| `capacitor_energy_j_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `capacitor_energy_j_u` | `capacitance_f, voltage` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitor_from_mark` | `text` | float |
| `capacitors_parallel` | `values` | float |
| `capacitors_parallel_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitors_series` | `values` | float |
| `capacitors_series_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `current_divider` | `i_in, r_branch, r_other` | float |
| `current_divider_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `current_divider_u` | `i_in, r_branch, r_other` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `db_from_amplitude_ratio` | `ratio` | float |
| `db_from_amplitude_ratio_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `db_from_amplitude_ratio_u` | `ratio` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `db_from_power_ratio` | `ratio` | float |
| `db_from_power_ratio_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `db_from_power_ratio_u` | `ratio` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `dbm_from_watt` | `watt` | float |
| `dbm_from_watt_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `dbm_from_watt_u` | `watt` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `delta_to_wye` | `r_ab, r_bc, r_ca` | list of float |
| `delta_to_wye_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `delta_to_wye_u` | `r_ab, r_bc, r_ca` | list of [value, std_dev, warning] |
| `divider_best_pair` | `ratio, series, total_min, total_max` | list of: top: float; bottom: float |
| `e_series_above` | `value, series` | float |
| `e_series_above_propagate` | `series, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `e_series_above_u` | `value, series` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `e_series_below` | `value, series` | float |
| `e_series_below_propagate` | `series, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `e_series_below_u` | `value, series` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `e_series_values` | `series` | `list[int]` |
| `identity` | `value` | float |
| `impedance_rlc_parallel` | `frequency_hz, r, inductance_h, capacitance_f` | complex (real, imag) |
| `impedance_rlc_parallel_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `impedance_rlc_parallel_u` | `frequency_hz, r, inductance_h, capacitance_f` | list of [value, std_dev, warning] |
| `impedance_rlc_series` | `frequency_hz, r, inductance_h, capacitance_f` | complex (real, imag) |
| `impedance_rlc_series_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `impedance_rlc_series_u` | `frequency_hz, r, inductance_h, capacitance_f` | list of [value, std_dev, warning] |
| `inductor_energy_j` | `inductance_h, current` | float |
| `inductor_energy_j_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `inductor_energy_j_u` | `inductance_h, current` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `is_e_series` | `value, series` | bool |
| `lc_resonance_hz` | `inductance_h, capacitance_f` | float |
| `lc_resonance_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `lc_resonance_hz_u` | `inductance_h, capacitance_f` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `led_resistor` | `v_supply, v_forward, current_a` | float |
| `led_resistor_power_w` | `v_supply, v_forward, current_a` | float |
| `led_resistor_power_w_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `led_resistor_power_w_u` | `v_supply, v_forward, current_a` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `led_resistor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `led_resistor_u` | `v_supply, v_forward, current_a` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `nearest_e_series` | `value, series` | float |
| `nearest_e_series_propagate` | `series, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `nearest_e_series_u` | `value, series` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `ohms_law_current` | `voltage, resistance` | float |
| `ohms_law_current_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `ohms_law_current_u` | `voltage, resistance` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `ohms_law_resistance` | `voltage, current` | float |
| `ohms_law_resistance_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `ohms_law_resistance_u` | `voltage, current` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `ohms_law_voltage` | `current, resistance` | float |
| `ohms_law_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `ohms_law_voltage_u` | `current, resistance` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_bandwidth_hz` | `gain_bandwidth_hz, noise_gain` | float |
| `opamp_bandwidth_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_bandwidth_hz_u` | `gain_bandwidth_hz, noise_gain` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_gain_inverting` | `r_f, r_in` | float |
| `opamp_gain_inverting_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_gain_inverting_u` | `r_f, r_in` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_gain_noninverting` | `r_f, r_g` | float |
| `opamp_gain_noninverting_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_gain_noninverting_u` | `r_f, r_g` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_output_difference` | `gain, v_plus, v_minus` | float |
| `opamp_output_difference_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_output_difference_u` | `gain, v_plus, v_minus` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `parallel` | `values` | float |
| `parallel_exact` | `values` | fractions.Fraction (the exact value) |
| `parallel_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `power_from_current` | `current, resistance` | float |
| `power_from_current_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `power_from_current_u` | `current, resistance` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `power_from_voltage` | `voltage, resistance` | float |
| `power_from_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `power_from_voltage_u` | `voltage, resistance` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `power_ratio_from_db` | `db` | float |
| `power_ratio_from_db_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `power_ratio_from_db_u` | `db` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `quality_factor_parallel` | `r, inductance_h, capacitance_f` | float |
| `quality_factor_parallel_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `quality_factor_parallel_u` | `r, inductance_h, capacitance_f` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `quality_factor_series` | `r, inductance_h, capacitance_f` | float |
| `quality_factor_series_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `quality_factor_series_u` | `r, inductance_h, capacitance_f` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_charge_voltage` | `v_in, r, c, time_s` | float |
| `rc_charge_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_charge_voltage_u` | `v_in, r, c, time_s` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_cutoff_hz` | `r, c` | float |
| `rc_cutoff_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_cutoff_hz_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_discharge_voltage` | `v_start, r, c, time_s` | float |
| `rc_discharge_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_discharge_voltage_u` | `v_start, r, c, time_s` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_highpass_gain` | `frequency_hz, r, c` | float |
| `rc_highpass_gain_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_highpass_gain_u` | `frequency_hz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_highpass_phase_rad` | `frequency_hz, r, c` | float |
| `rc_highpass_phase_rad_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_highpass_phase_rad_u` | `frequency_hz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_lowpass_gain` | `frequency_hz, r, c` | float |
| `rc_lowpass_gain_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_lowpass_gain_u` | `frequency_hz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_lowpass_phase_rad` | `frequency_hz, r, c` | float |
| `rc_lowpass_phase_rad_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_lowpass_phase_rad_u` | `frequency_hz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_pair_for_cutoff` | `frequency_hz, series, c_min_f, c_max_f` | list of: r: float; c: float |
| `rc_time_constant` | `r, c` | float |
| `rc_time_constant_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_time_constant_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_time_to_voltage` | `v_in, r, c, v_target` | float |
| `rc_time_to_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_time_to_voltage_u` | `v_in, r, c, v_target` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `reactance_capacitor` | `frequency_hz, capacitance_f` | float |
| `reactance_capacitor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `reactance_capacitor_u` | `frequency_hz, capacitance_f` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `reactance_inductor` | `frequency_hz, inductance_h` | float |
| `reactance_inductor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `reactance_inductor_u` | `frequency_hz, inductance_h` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `resistor_best_pair` | `value, series` | [kind ('single', 'series' or 'parallel'), first, second, value] |
| `resistor_color_code` | `value, tolerance_percent, bands` | list of colour names |
| `resistor_color_code_propagate` | `tolerance_percent, bands, values, std_devs, correlation` | list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `resistor_color_code_u` | `value, tolerance_percent, bands` | list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `resistor_from_colors` | `bands` | [value, tolerance_percent, temp_coeff_ppm or None] |
| `resistor_from_mark` | `text` | float |
| `rl_cutoff_hz` | `r, inductance_h` | float |
| `rl_cutoff_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rl_cutoff_hz_u` | `r, inductance_h` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rl_time_constant` | `inductance_h, r` | float |
| `rl_time_constant_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rl_time_constant_u` | `inductance_h, r` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `series` | `values` | float |
| `series_tolerance_percent` | `series` | float |
| `series_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `timer_555_astable` | `ra, rb, c` | [time_high_s, time_low_s, period_s, frequency_hz, duty] |
| `timer_555_astable_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `timer_555_astable_u` | `ra, rb, c` | list of [value, std_dev, warning] |
| `timer_555_monostable` | `r, c` | float |
| `timer_555_monostable_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `timer_555_monostable_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `timer_555_parts` | `frequency_hz, duty, series, c` | list of: ra: float; rb: float |
| `tolerance` | `value, percent` | [value, std_dev] |
| `voltage_divider` | `v_in, r_top, r_bottom` | float |
| `voltage_divider_loaded` | `v_in, r_top, r_bottom, r_load` | float |
| `voltage_divider_loaded_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `voltage_divider_loaded_u` | `v_in, r_top, r_bottom, r_load` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `voltage_divider_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `voltage_divider_u` | `v_in, r_top, r_bottom` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `watt_from_dbm` | `dbm` | float |
| `watt_from_dbm_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `watt_from_dbm_u` | `dbm` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wheatstone_unknown` | `r1, r2, r3` | float |
| `wheatstone_unknown_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wheatstone_unknown_u` | `r1, r2, r3` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wheatstone_voltage` | `v_in, r1, r2, r3, r4` | float |
| `wheatstone_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wheatstone_voltage_u` | `v_in, r1, r2, r3, r4` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wire_resistance` | `length_m, area_m2, resistivity_ohm_m` | float |
| `wire_resistance_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wire_resistance_u` | `length_m, area_m2, resistivity_ohm_m` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wye_to_delta` | `r_a, r_b, r_c` | list of float |
| `wye_to_delta_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `wye_to_delta_u` | `r_a, r_b, r_c` | list of [value, std_dev, warning] |
<!-- functions:end -->
