//! Everyday electronics formulas with tolerances: standard values, colour codes, dividers, filters and timers. `no_std`.
//!
//! The plain functions take plain numbers. The `_u` forms take [`Measured`] numbers (a value and a standard
//! deviation) and give an [`Uncertain`] result. The `_propagate` forms take slices of values and standard
//! deviations and give the gradient too.
#![no_std]

mod color;
mod error;
mod marks;
mod propagate;
mod series;
mod series_table;
mod uncertain;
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
    Budget, Field, Measured, Propagated, Unavailable, Uncertain, UncertainError, Warning,
    WarningKind, tolerance,
};

/// Returns the input unchanged, including signed zero and non-finite values.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::identity(2.0), 2.0);
/// ```
#[must_use]
pub const fn identity(value: f64) -> f64 {
    value
}

pub use wire::{
    awg_area_mm2, awg_diameter_mm, awg_from_diameter_mm, awg_from_diameter_mm_propagate,
    awg_from_diameter_mm_u, wire_resistance, wire_resistance_propagate, wire_resistance_u,
};
