//! Caller-buffer batches. Each element uses the corresponding scalar function unchanged.

use crate::Error;
use core::fmt;

/// A shape error, or the first scalar error after all rows have been written.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BatchError {
    /// An input length differs from the result length. Results are unchanged.
    Length {
        /// Name of the input slice.
        input: &'static str,
        /// Required length (the result slice length).
        expected: usize,
        /// Length of the input slice.
        actual: usize,
    },
    /// An invalid row. Every invalid row receives NaN; valid rows are still written.
    Element {
        /// Zero-based index of the first invalid row.
        index: usize,
        /// The error returned by the scalar function for that row.
        error: Error,
    },
}

impl fmt::Display for BatchError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Length {
                input,
                expected,
                actual,
            } => write!(f, "`{input}` has length {actual}; expected {expected}"),
            Self::Element { index, error } => write!(f, "row {index}: {error}"),
        }
    }
}
impl core::error::Error for BatchError {}

fn run<const N: usize>(
    inputs: [&[f64]; N],
    names: [&'static str; N],
    out: &mut [f64],
    scalar: impl Fn([f64; N]) -> Result<f64, Error>,
) -> Result<(), BatchError> {
    for (input, name) in inputs.iter().zip(names) {
        if input.len() != out.len() {
            return Err(BatchError::Length {
                input: name,
                expected: out.len(),
                actual: input.len(),
            });
        }
    }
    let mut first = Ok(());
    for (index, slot) in out.iter_mut().enumerate() {
        // Lengths were checked before writing; get keeps this code free of indexing and panics.
        let values = inputs.map(|input| input.get(index).map_or(f64::NAN, |value| *value));
        *slot = match scalar(values) {
            Ok(value) => value,
            Err(error) => {
                if first.is_ok() {
                    first = Err(BatchError::Element { index, error });
                }
                f64::NAN
            }
        };
    }
    first
}

/// Apply [`crate::ohms_law_voltage`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `ohms_law_voltage`.
/// <!-- bib:end -->
pub fn ohms_law_voltage_batch(
    current: &[f64],
    resistance: &[f64],
    out: &mut [f64],
) -> Result<(), BatchError> {
    run(
        [current, resistance],
        ["current", "resistance"],
        out,
        |[current, resistance]| crate::ohms_law_voltage(current, resistance),
    )
}

/// Apply [`crate::voltage_divider`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `voltage_divider`.
/// <!-- bib:end -->
pub fn voltage_divider_batch(
    v_in: &[f64],
    r_top: &[f64],
    r_bottom: &[f64],
    out: &mut [f64],
) -> Result<(), BatchError> {
    run(
        [v_in, r_top, r_bottom],
        ["v_in", "r_top", "r_bottom"],
        out,
        |[v_in, r_top, r_bottom]| crate::voltage_divider(v_in, r_top, r_bottom),
    )
}

/// Apply [`crate::rc_cutoff_hz`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `rc_cutoff_hz`.
/// <!-- bib:end -->
pub fn rc_cutoff_hz_batch(r: &[f64], c: &[f64], out: &mut [f64]) -> Result<(), BatchError> {
    run([r, c], ["r", "c"], out, |[r, c]| crate::rc_cutoff_hz(r, c))
}

/// Apply [`crate::lc_resonance_hz`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `lc_resonance_hz`.
/// <!-- bib:end -->
pub fn lc_resonance_hz_batch(
    inductance_h: &[f64],
    capacitance_f: &[f64],
    out: &mut [f64],
) -> Result<(), BatchError> {
    run(
        [inductance_h, capacitance_f],
        ["inductance_h", "capacitance_f"],
        out,
        |[inductance_h, capacitance_f]| crate::lc_resonance_hz(inductance_h, capacitance_f),
    )
}

/// Apply [`crate::led_resistor`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `led_resistor`.
/// <!-- bib:end -->
pub fn led_resistor_batch(
    v_supply: &[f64],
    v_forward: &[f64],
    current_a: &[f64],
    out: &mut [f64],
) -> Result<(), BatchError> {
    run(
        [v_supply, v_forward, current_a],
        ["v_supply", "v_forward", "current_a"],
        out,
        |[v_supply, v_forward, current_a]| crate::led_resistor(v_supply, v_forward, current_a),
    )
}

/// Apply [`crate::db_from_power_ratio`] to each row without changing its operations.
///
/// # Errors
/// Returns [`BatchError::Length`] without writing if lengths differ. Otherwise writes every
/// row, places NaN at invalid rows and returns the first [`BatchError::Element`].
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `db_from_power_ratio`.
/// <!-- bib:end -->
pub fn db_from_power_ratio_batch(ratio: &[f64], out: &mut [f64]) -> Result<(), BatchError> {
    run([ratio], ["ratio"], out, |[ratio]| {
        crate::db_from_power_ratio(ratio)
    })
}
