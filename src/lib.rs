//! Everyday electronics formulas with tolerances: standard values, colour codes, dividers, filters and timers. `no_std`.
//!
//! The plain functions take plain numbers. The `_u` forms take [`Measured`] numbers (a value and a standard
//! deviation) and give an [`Uncertain`] result. The `_propagate` forms take slices of values and standard
//! deviations and give the gradient too.
//!
//! The `_f32` forms take `f32`. The `_ratio` forms take integers and exact ratios ([`ExactNumber`]).
#![no_std]
#![forbid(unsafe_code)]

pub mod batch;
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

/// Returns a measured input unchanged, with its standard deviation.
///
/// The derivative of `identity(x) = x` is 1, so the output standard deviation is
/// the input standard deviation. Signed zero and non-finite values are preserved.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, identity_u};
/// let input = Measured::new(2.0, 0.5).unwrap();
/// let output = identity_u(input);
/// assert_eq!(output.value, input.value());
/// assert_eq!(output.std_dev, input.std_dev());
/// assert_eq!(output.warning, None);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `identity`.
/// <!-- bib:end -->
pub fn identity_u(value: Measured<f64>) -> Uncertain<f64> {
    Uncertain {
        value: identity(value.value()),
        std_dev: value.std_dev(),
        warning: None,
    }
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

pub use color::{resistor_color_code_f32, resistor_color_code_ratio};

pub use led_timer::{
    adc_code_f32, adc_code_ratio, adc_voltage_f32, adc_voltage_ratio, amplitude_ratio_from_db_f32,
    amplitude_ratio_from_db_ratio, battery_life_h_f32, battery_life_h_ratio,
    db_from_amplitude_ratio_f32, db_from_amplitude_ratio_ratio, db_from_power_ratio_f32,
    db_from_power_ratio_ratio, dbm_from_watt_f32, dbm_from_watt_ratio, led_resistor_f32,
    led_resistor_power_w_f32, led_resistor_power_w_ratio, led_resistor_ratio,
    opamp_bandwidth_hz_f32, opamp_bandwidth_hz_ratio, opamp_gain_inverting_f32,
    opamp_gain_inverting_ratio, opamp_gain_noninverting_f32, opamp_gain_noninverting_ratio,
    opamp_output_difference_f32, opamp_output_difference_ratio, power_ratio_from_db_f32,
    power_ratio_from_db_ratio, timer_555_astable_f32, timer_555_astable_ratio,
    timer_555_monostable_f32, timer_555_monostable_ratio, timer_555_parts_f32,
    timer_555_parts_ratio, watt_from_dbm_f32, watt_from_dbm_ratio,
};

pub use marks::{capacitor_from_mark_f32, resistor_from_mark_f32};

pub use network::{
    capacitors_parallel_f32, capacitors_parallel_ratio, capacitors_series_f32,
    capacitors_series_ratio, current_divider_f32, current_divider_ratio, delta_to_wye_f32,
    delta_to_wye_ratio, ohms_law_current_f32, ohms_law_current_ratio, ohms_law_resistance_f32,
    ohms_law_resistance_ratio, ohms_law_voltage_f32, ohms_law_voltage_ratio, parallel_f32,
    parallel_ratio, power_from_current_f32, power_from_current_ratio, power_from_voltage_f32,
    power_from_voltage_ratio, series_f32, series_ratio, voltage_divider_f32,
    voltage_divider_loaded_f32, voltage_divider_loaded_ratio, voltage_divider_ratio,
    wheatstone_unknown_f32, wheatstone_unknown_ratio, wheatstone_voltage_f32,
    wheatstone_voltage_ratio, wye_to_delta_f32, wye_to_delta_ratio,
};

pub use pairs::{
    divider_best_pair_f32, divider_best_pair_ratio, resistor_best_pair_f32,
    resistor_best_pair_ratio,
};

pub use reactance::{
    bandwidth_hz_f32, bandwidth_hz_ratio, capacitor_energy_j_f32, capacitor_energy_j_ratio,
    impedance_rlc_parallel_f32, impedance_rlc_parallel_ratio, impedance_rlc_series_f32,
    impedance_rlc_series_ratio, inductor_energy_j_f32, inductor_energy_j_ratio,
    lc_resonance_hz_f32, lc_resonance_hz_ratio, quality_factor_parallel_f32,
    quality_factor_parallel_ratio, quality_factor_series_f32, quality_factor_series_ratio,
    rc_charge_voltage_f32, rc_charge_voltage_ratio, rc_cutoff_hz_f32, rc_cutoff_hz_ratio,
    rc_discharge_voltage_f32, rc_discharge_voltage_ratio, rc_highpass_gain_f32,
    rc_highpass_gain_ratio, rc_highpass_phase_rad_f32, rc_highpass_phase_rad_ratio,
    rc_lowpass_gain_f32, rc_lowpass_gain_ratio, rc_lowpass_phase_rad_f32,
    rc_lowpass_phase_rad_ratio, rc_pair_for_cutoff_f32, rc_pair_for_cutoff_ratio,
    rc_time_constant_f32, rc_time_constant_ratio, rc_time_to_voltage_f32, rc_time_to_voltage_ratio,
    reactance_capacitor_f32, reactance_capacitor_ratio, reactance_inductor_f32,
    reactance_inductor_ratio, rl_cutoff_hz_f32, rl_cutoff_hz_ratio, rl_time_constant_f32,
    rl_time_constant_ratio,
};

pub use series::{
    e_series_above_f32, e_series_above_ratio, e_series_below_f32, e_series_below_ratio,
    is_e_series_ratio, nearest_e_series_f32, nearest_e_series_ratio, series_tolerance_percent_f32,
};

pub use uncertain::{tolerance_f32, tolerance_ratio};

pub use whole_task::{
    divider_from_e_series_f32, divider_from_e_series_ratio, led_resistor_from_e_series_f32,
    led_resistor_from_e_series_ratio,
};

pub use wire::{
    awg_area_mm2_f32, awg_diameter_mm_f32, awg_from_diameter_mm_f32, awg_from_diameter_mm_ratio,
    wire_resistance_f32, wire_resistance_ratio,
};

#[rustfmt::skip]
#[path = "generated/lib.rs"]
mod forms;
pub use forms::*;
