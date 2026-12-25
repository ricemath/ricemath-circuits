//! Everyday electronics formulas with tolerances: standard values, colour codes, dividers, filters and timers. `no_std`.
#![no_std]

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
