<!-- functions:begin (written by tools/gen_python.py) -->
| Function | Arguments | Result |
| --- | --- | --- |
| `adc_code` | `vIn, vRef, bits` | int |
| `adc_voltage` | `code, vRef, bits` | float |
| `adc_voltage_propagate` | `code, bits, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `adc_voltage_u` | `code, vRef, bits` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `amplitude_ratio_from_db` | `db` | float |
| `amplitude_ratio_from_db_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `amplitude_ratio_from_db_u` | `db` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `awg_area_mm2` | `gauge` | float |
| `awg_diameter_mm` | `gauge` | float |
| `awg_from_diameter_mm` | `diameterMm` | float |
| `awg_from_diameter_mm_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `awg_from_diameter_mm_u` | `diameterMm` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `bandwidth_hz` | `centerHz, q` | float |
| `bandwidth_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `bandwidth_hz_u` | `centerHz, q` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `battery_life_h` | `capacityAh, currentA` | float |
| `battery_life_h_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `battery_life_h_u` | `capacityAh, currentA` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitor_energy_j` | `capacitanceF, voltage` | float |
| `capacitor_energy_j_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `capacitor_energy_j_u` | `capacitanceF, voltage` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitor_from_mark` | `text` | float |
| `capacitors_parallel` | `values` | float |
| `capacitors_parallel_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `capacitors_series` | `values` | float |
| `capacitors_series_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `current_divider` | `iIn, rBranch, rOther` | float |
| `current_divider_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `current_divider_u` | `iIn, rBranch, rOther` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `db_from_amplitude_ratio` | `ratio` | float |
| `db_from_amplitude_ratio_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `db_from_amplitude_ratio_u` | `ratio` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `db_from_power_ratio` | `ratio` | float |
| `db_from_power_ratio_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `db_from_power_ratio_u` | `ratio` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `dbm_from_watt` | `watt` | float |
| `dbm_from_watt_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `dbm_from_watt_u` | `watt` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `delta_to_wye` | `rAb, rBc, rCa` | list of float |
| `delta_to_wye_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `delta_to_wye_u` | `rAb, rBc, rCa` | list of [value, std_dev, warning] |
| `divider_best_pair` | `ratio, series, totalMin, totalMax` | list of: top: float; bottom: float |
| `e_series_above` | `value, series` | float |
| `e_series_above_propagate` | `series, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `e_series_above_u` | `value, series` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `e_series_below` | `value, series` | float |
| `e_series_below_propagate` | `series, values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `e_series_below_u` | `value, series` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `e_series_values` | `series` | `list[int]` |
| `identity` | `value` | float |
| `impedance_rlc_parallel` | `frequencyHz, r, inductanceH, capacitanceF` | complex (real, imag) |
| `impedance_rlc_parallel_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `impedance_rlc_parallel_u` | `frequencyHz, r, inductanceH, capacitanceF` | list of [value, std_dev, warning] |
| `impedance_rlc_series` | `frequencyHz, r, inductanceH, capacitanceF` | complex (real, imag) |
| `impedance_rlc_series_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `impedance_rlc_series_u` | `frequencyHz, r, inductanceH, capacitanceF` | list of [value, std_dev, warning] |
| `inductor_energy_j` | `inductanceH, current` | float |
| `inductor_energy_j_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `inductor_energy_j_u` | `inductanceH, current` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `is_e_series` | `value, series` | bool |
| `lc_resonance_hz` | `inductanceH, capacitanceF` | float |
| `lc_resonance_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `lc_resonance_hz_u` | `inductanceH, capacitanceF` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `led_resistor` | `vSupply, vForward, currentA` | float |
| `led_resistor_power_w` | `vSupply, vForward, currentA` | float |
| `led_resistor_power_w_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `led_resistor_power_w_u` | `vSupply, vForward, currentA` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `led_resistor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `led_resistor_u` | `vSupply, vForward, currentA` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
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
| `opamp_bandwidth_hz` | `gainBandwidthHz, noiseGain` | float |
| `opamp_bandwidth_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_bandwidth_hz_u` | `gainBandwidthHz, noiseGain` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_gain_inverting` | `rF, rIn` | float |
| `opamp_gain_inverting_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_gain_inverting_u` | `rF, rIn` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_gain_noninverting` | `rF, rG` | float |
| `opamp_gain_noninverting_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_gain_noninverting_u` | `rF, rG` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `opamp_output_difference` | `gain, vPlus, vMinus` | float |
| `opamp_output_difference_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `opamp_output_difference_u` | `gain, vPlus, vMinus` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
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
| `quality_factor_parallel` | `r, inductanceH, capacitanceF` | float |
| `quality_factor_parallel_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `quality_factor_parallel_u` | `r, inductanceH, capacitanceF` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `quality_factor_series` | `r, inductanceH, capacitanceF` | float |
| `quality_factor_series_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `quality_factor_series_u` | `r, inductanceH, capacitanceF` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_charge_voltage` | `vIn, r, c, timeS` | float |
| `rc_charge_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_charge_voltage_u` | `vIn, r, c, timeS` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_cutoff_hz` | `r, c` | float |
| `rc_cutoff_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_cutoff_hz_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_discharge_voltage` | `vStart, r, c, timeS` | float |
| `rc_discharge_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_discharge_voltage_u` | `vStart, r, c, timeS` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_highpass_gain` | `frequencyHz, r, c` | float |
| `rc_highpass_gain_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_highpass_gain_u` | `frequencyHz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_highpass_phase_rad` | `frequencyHz, r, c` | float |
| `rc_highpass_phase_rad_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_highpass_phase_rad_u` | `frequencyHz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_lowpass_gain` | `frequencyHz, r, c` | float |
| `rc_lowpass_gain_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_lowpass_gain_u` | `frequencyHz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_lowpass_phase_rad` | `frequencyHz, r, c` | float |
| `rc_lowpass_phase_rad_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_lowpass_phase_rad_u` | `frequencyHz, r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_pair_for_cutoff` | `frequencyHz, series, cMinF, cMaxF` | list of: r: float; c: float |
| `rc_time_constant` | `r, c` | float |
| `rc_time_constant_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_time_constant_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rc_time_to_voltage` | `vIn, r, c, vTarget` | float |
| `rc_time_to_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rc_time_to_voltage_u` | `vIn, r, c, vTarget` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `reactance_capacitor` | `frequencyHz, capacitanceF` | float |
| `reactance_capacitor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `reactance_capacitor_u` | `frequencyHz, capacitanceF` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `reactance_inductor` | `frequencyHz, inductanceH` | float |
| `reactance_inductor_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `reactance_inductor_u` | `frequencyHz, inductanceH` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `resistor_best_pair` | `value, series` | [kind ('single', 'series' or 'parallel'), first, second, value] |
| `resistor_color_code` | `value, tolerancePercent, bands` | list of colour names |
| `resistor_color_code_propagate` | `tolerancePercent, bands, values, std_devs, correlation` | list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `resistor_color_code_u` | `value, tolerancePercent, bands` | list of: colors: list of colour names; result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `resistor_from_colors` | `bands` | [value, tolerance_percent, temp_coeff_ppm or None] |
| `resistor_from_mark` | `text` | float |
| `rl_cutoff_hz` | `r, inductanceH` | float |
| `rl_cutoff_hz_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rl_cutoff_hz_u` | `r, inductanceH` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `rl_time_constant` | `inductanceH, r` | float |
| `rl_time_constant_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `rl_time_constant_u` | `inductanceH, r` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `series` | `values` | float |
| `series_tolerance_percent` | `series` | float |
| `series_u` | `values` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `timer_555_astable` | `ra, rb, c` | [time_high_s, time_low_s, period_s, frequency_hz, duty] |
| `timer_555_astable_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `timer_555_astable_u` | `ra, rb, c` | list of [value, std_dev, warning] |
| `timer_555_monostable` | `r, c` | float |
| `timer_555_monostable_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `timer_555_monostable_u` | `r, c` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `timer_555_parts` | `frequencyHz, duty, series, c` | list of: ra: float; rb: float |
| `tolerance` | `value, percent` | [value, std_dev] |
| `voltage_divider` | `vIn, rTop, rBottom` | float |
| `voltage_divider_loaded` | `vIn, rTop, rBottom, rLoad` | float |
| `voltage_divider_loaded_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `voltage_divider_loaded_u` | `vIn, rTop, rBottom, rLoad` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `voltage_divider_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `voltage_divider_u` | `vIn, rTop, rBottom` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `watt_from_dbm` | `dbm` | float |
| `watt_from_dbm_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `watt_from_dbm_u` | `dbm` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wheatstone_unknown` | `r1, r2, r3` | float |
| `wheatstone_unknown_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wheatstone_unknown_u` | `r1, r2, r3` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wheatstone_voltage` | `vIn, r1, r2, r3, r4` | float |
| `wheatstone_voltage_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wheatstone_voltage_u` | `vIn, r1, r2, r3, r4` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wire_resistance` | `lengthM, areaM2, resistivityOhmM` | float |
| `wire_resistance_propagate` | `values, std_devs, correlation` | list of: result: [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration'); gradient: list of float |
| `wire_resistance_u` | `lengthM, areaM2, resistivityOhmM` | [value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration') |
| `wye_to_delta` | `rA, rB, rC` | list of float |
| `wye_to_delta_propagate` | `values, std_devs, correlation` | list of: result: list of [value, std_dev, warning]; jacobian: list of float |
| `wye_to_delta_u` | `rA, rB, rC` | list of [value, std_dev, warning] |
<!-- functions:end -->
