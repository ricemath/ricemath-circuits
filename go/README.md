# ricemath-circuits for Go

The Go package `circuits` gives everyday circuit formulas: Ohm's law, series and parallel
networks, dividers, reactance, filters and resonance. It uses the standard library only.
Each function returns a value and an error. An error names the argument and the rule.

## Functions that this package does not have yet

Each function below is in the Rust crate. It has no Go version in this release. The reason
is the same for each: the Go port covers the network and reactance functions first, and the
other groups follow in later releases. The `_u` and `_propagate` forms of uncertainty are
also not in the package.

- `adc_code`: not ported yet; planned for a later release
- `adc_voltage`: not ported yet; planned for a later release
- `amplitude_ratio_from_db`: not ported yet; planned for a later release
- `awg_area_mm2`: not ported yet; planned for a later release
- `awg_diameter_mm`: not ported yet; planned for a later release
- `awg_from_diameter_mm`: not ported yet; planned for a later release
- `battery_life_h`: not ported yet; planned for a later release
- `capacitor_from_mark`: not ported yet; planned for a later release
- `db_from_amplitude_ratio`: not ported yet; planned for a later release
- `db_from_power_ratio`: not ported yet; planned for a later release
- `dbm_from_watt`: not ported yet; planned for a later release
- `delta_to_wye`: not ported yet; planned for a later release
- `divider_best_pair`: not ported yet; planned for a later release
- `e_series_above`: not ported yet; planned for a later release
- `e_series_below`: not ported yet; planned for a later release
- `e_series_values`: not ported yet; planned for a later release
- `impedance_rlc_parallel`: not ported yet; planned for a later release
- `impedance_rlc_series`: not ported yet; planned for a later release
- `is_e_series`: not ported yet; planned for a later release
- `led_resistor`: not ported yet; planned for a later release
- `led_resistor_power_w`: not ported yet; planned for a later release
- `nearest_e_series`: not ported yet; planned for a later release
- `opamp_bandwidth_hz`: not ported yet; planned for a later release
- `opamp_gain_inverting`: not ported yet; planned for a later release
- `opamp_gain_noninverting`: not ported yet; planned for a later release
- `opamp_output_difference`: not ported yet; planned for a later release
- `parallel_exact`: not ported yet; planned for a later release
- `power_ratio_from_db`: not ported yet; planned for a later release
- `quality_factor_parallel`: not ported yet; planned for a later release
- `rc_pair_for_cutoff`: not ported yet; planned for a later release
- `rc_time_to_voltage`: not ported yet; planned for a later release
- `resistor_best_pair`: not ported yet; planned for a later release
- `resistor_color_code`: not ported yet; planned for a later release
- `resistor_from_colors`: not ported yet; planned for a later release
- `resistor_from_mark`: not ported yet; planned for a later release
- `series_tolerance_percent`: not ported yet; planned for a later release
- `timer_555_astable`: not ported yet; planned for a later release
- `timer_555_monostable`: not ported yet; planned for a later release
- `timer_555_parts`: not ported yet; planned for a later release
- `tolerance`: not ported yet; planned for a later release
- `voltage_divider_loaded`: not ported yet; planned for a later release
- `watt_from_dbm`: not ported yet; planned for a later release
- `wheatstone_unknown`: not ported yet; planned for a later release
- `wheatstone_voltage`: not ported yet; planned for a later release
- `wire_resistance`: not ported yet; planned for a later release
- `wye_to_delta`: not ported yet; planned for a later release
