//! Everyday electronics formulas with tolerances: standard values, colour codes, dividers, filters and timers. `no_std`.
//!
//! The plain functions take plain numbers. The `_u` forms take [`Measured`] numbers (a value and a standard
//! deviation) and give an [`Uncertain`] result. The `_propagate` forms take slices of values and standard
//! deviations and give the gradient too.
//!
//! The `_f32` forms take `f32`. The `_ratio` forms take integers and exact ratios ([`ExactNumber`]).
#![no_std]
#![forbid(unsafe_code)]

mod color;
mod error;
mod led_timer;
mod marks;
mod network;
mod number;
mod pairs;
mod propagate;
mod reactance;
mod series;
mod series_table;
mod uncertain;
mod whole_task;
mod wire;

pub use color::{
    Color, ResistorColors, resistor_color_code, resistor_color_code_propagate,
    resistor_color_code_u, resistor_from_colors,
};
pub use error::Error;
pub use marks::{capacitor_from_mark, resistor_from_mark};
pub use series::{
    Series, e_series_above, e_series_above_propagate, e_series_above_u, e_series_below,
    e_series_below_propagate, e_series_below_u, e_series_values, is_e_series, nearest_e_series,
    nearest_e_series_propagate, nearest_e_series_u, series_tolerance_percent,
};
pub use uncertain::{
    Budget, Field, Fraction, Measured, Propagated, Unavailable, Uncertain, UncertainError, Warning,
    WarningKind, tolerance,
};

/// Returns the input unchanged, including signed zero and non-finite values.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::identity(2.0), 2.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/lib.md#identity`.
/// <!-- bib:end -->
#[must_use]
pub const fn identity(value: f64) -> f64 {
    value
}

pub use whole_task::{
    DividerChoice, LedResistorChoice, WireCircuit, WireVoltageDrop, divider_from_e_series,
    led_resistor_from_e_series, wire_voltage_drop, wire_voltage_drop_u,
};

pub use wire::{
    awg_area_mm2, awg_diameter_mm, awg_from_diameter_mm, awg_from_diameter_mm_propagate,
    awg_from_diameter_mm_u, wire_resistance, wire_resistance_propagate, wire_resistance_u,
};

pub use network::{
    PropagatedSet, capacitors_parallel, capacitors_parallel_u, capacitors_series,
    capacitors_series_u, current_divider, current_divider_propagate, current_divider_u,
    delta_to_wye, delta_to_wye_propagate, delta_to_wye_u, ohms_law_current,
    ohms_law_current_propagate, ohms_law_current_u, ohms_law_resistance,
    ohms_law_resistance_propagate, ohms_law_resistance_u, ohms_law_voltage,
    ohms_law_voltage_propagate, ohms_law_voltage_u, parallel, parallel_exact, parallel_u,
    power_from_current, power_from_current_propagate, power_from_current_u, power_from_voltage,
    power_from_voltage_propagate, power_from_voltage_u, series, series_u, voltage_divider,
    voltage_divider_loaded, voltage_divider_loaded_propagate, voltage_divider_loaded_u,
    voltage_divider_propagate, voltage_divider_u, wheatstone_unknown, wheatstone_unknown_propagate,
    wheatstone_unknown_u, wheatstone_voltage, wheatstone_voltage_propagate, wheatstone_voltage_u,
    wye_to_delta, wye_to_delta_propagate, wye_to_delta_u,
};
pub use number::ExactNumber;
pub use pairs::{PairKind, ResistorPair, divider_best_pair, resistor_best_pair};

pub use reactance::{
    Impedance, bandwidth_hz, bandwidth_hz_propagate, bandwidth_hz_u, capacitor_energy_j,
    capacitor_energy_j_propagate, capacitor_energy_j_u, impedance_rlc_parallel,
    impedance_rlc_parallel_propagate, impedance_rlc_parallel_u, impedance_rlc_series,
    impedance_rlc_series_propagate, impedance_rlc_series_u, inductor_energy_j,
    inductor_energy_j_propagate, inductor_energy_j_u, lc_resonance_hz, lc_resonance_hz_propagate,
    lc_resonance_hz_u, quality_factor_parallel, quality_factor_parallel_propagate,
    quality_factor_parallel_u, quality_factor_series, quality_factor_series_propagate,
    quality_factor_series_u, rc_charge_voltage, rc_charge_voltage_propagate, rc_charge_voltage_u,
    rc_cutoff_hz, rc_cutoff_hz_propagate, rc_cutoff_hz_u, rc_discharge_voltage,
    rc_discharge_voltage_propagate, rc_discharge_voltage_u, rc_highpass_gain,
    rc_highpass_gain_propagate, rc_highpass_gain_u, rc_highpass_phase_rad,
    rc_highpass_phase_rad_propagate, rc_highpass_phase_rad_u, rc_lowpass_gain,
    rc_lowpass_gain_propagate, rc_lowpass_gain_u, rc_lowpass_phase_rad,
    rc_lowpass_phase_rad_propagate, rc_lowpass_phase_rad_u, rc_pair_for_cutoff, rc_time_constant,
    rc_time_constant_propagate, rc_time_constant_u, rc_time_to_voltage,
    rc_time_to_voltage_propagate, rc_time_to_voltage_u, reactance_capacitor,
    reactance_capacitor_propagate, reactance_capacitor_u, reactance_inductor,
    reactance_inductor_propagate, reactance_inductor_u, rl_cutoff_hz, rl_cutoff_hz_propagate,
    rl_cutoff_hz_u, rl_time_constant, rl_time_constant_propagate, rl_time_constant_u,
};

pub use led_timer::{
    Astable555, adc_code, adc_voltage, adc_voltage_propagate, adc_voltage_u,
    amplitude_ratio_from_db, amplitude_ratio_from_db_propagate, amplitude_ratio_from_db_u,
    battery_life_h, battery_life_h_propagate, battery_life_h_u, db_from_amplitude_ratio,
    db_from_amplitude_ratio_propagate, db_from_amplitude_ratio_u, db_from_power_ratio,
    db_from_power_ratio_propagate, db_from_power_ratio_u, dbm_from_watt, dbm_from_watt_propagate,
    dbm_from_watt_u, led_resistor, led_resistor_power_w, led_resistor_power_w_propagate,
    led_resistor_power_w_u, led_resistor_propagate, led_resistor_u, opamp_bandwidth_hz,
    opamp_bandwidth_hz_propagate, opamp_bandwidth_hz_u, opamp_gain_inverting,
    opamp_gain_inverting_propagate, opamp_gain_inverting_u, opamp_gain_noninverting,
    opamp_gain_noninverting_propagate, opamp_gain_noninverting_u, opamp_output_difference,
    opamp_output_difference_propagate, opamp_output_difference_u, power_ratio_from_db,
    power_ratio_from_db_propagate, power_ratio_from_db_u, timer_555_astable,
    timer_555_astable_propagate, timer_555_astable_u, timer_555_monostable,
    timer_555_monostable_propagate, timer_555_monostable_u, timer_555_parts, watt_from_dbm,
    watt_from_dbm_propagate, watt_from_dbm_u,
};
