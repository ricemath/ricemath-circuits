//! Measured and uncertain numbers (the rules are in `spec/uncertainty.md`).
//!
//! The types `Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable` and `Field` are shared by the
//! ricemath libraries: they are re-exported from `ricemath_core::measured`.

use crate::Error;
use core::fmt;

pub use num_core::Fraction;
pub use num_core::measured::{Field, Measured, Unavailable, Uncertain, Warning, WarningKind};

/// The error of the `_u` and `_propagate` forms.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum UncertainError {
    /// A standard deviation is negative, infinite or NaN. `input` is empty when it is not known.
    BadStdDev {
        /// The name of the input.
        input: &'static str,
    },
    /// The correlation matrix is refused.
    BadCorrelation {
        /// Why.
        reason: &'static str,
    },
    /// The result cannot be given.
    Unavailable(Unavailable),
    /// The plain call refuses an input.
    Plain(Error),
}

impl From<num_core::measured::UncertainError> for UncertainError {
    fn from(error: num_core::measured::UncertainError) -> Self {
        match error {
            num_core::measured::UncertainError::BadCorrelation { reason } => {
                Self::BadCorrelation { reason }
            }
            num_core::measured::UncertainError::Unavailable(u) => Self::Unavailable(u),
            // `BadStdDev`, and any kind that a later version of the shared crate adds.
            num_core::measured::UncertainError::BadStdDev { input } => Self::BadStdDev { input },
            _ => Self::BadStdDev { input: "" },
        }
    }
}

impl From<Error> for UncertainError {
    fn from(error: Error) -> Self {
        Self::Plain(error)
    }
}

impl fmt::Display for UncertainError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BadStdDev { input: "" } => {
                write!(f, "std_dev is negative, infinite or NaN")
            }
            Self::BadStdDev { input } => {
                write!(f, "std_dev of input `{input}` is negative, infinite or NaN")
            }
            Self::BadCorrelation { reason } => write!(f, "correlation matrix {reason}"),
            Self::Unavailable(u) => u.fmt(f),
            Self::Plain(e) => e.fmt(f),
        }
    }
}

impl core::error::Error for UncertainError {}

/// The result of a `_propagate` form with one output.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Propagated<T, const N: usize> {
    /// The result.
    pub output: Uncertain<T>,
    /// The partial derivative for each input.
    pub gradient: [T; N],
}

/// The result of a `_budget` form: the three sources of uncertainty and their total.
#[must_use]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Budget<T> {
    /// The value.
    pub value: T,
    /// The part from the inputs.
    pub from_inputs: T,
    /// The part from the settings.
    pub from_settings: T,
    /// The part from the scatter of the relation.
    pub scatter: T,
    /// The square root of the sum of the squares of the three parts.
    pub total: T,
    /// A warning, when there is one.
    pub warning: Option<Warning>,
}

/// A part with a tolerance, as a measured number.
///
/// Rule: the tolerance is the half-width `a = percent / 100 * |value|` of a uniform (rectangular) distribution,
/// so the standard deviation is `a / sqrt(3)` (JCGM 100:2008, 4.3.7). Units: `value` in any unit, `percent`
/// in percent. The standard deviation has the unit of `value`.
///
/// # Errors
/// `value` is not finite, `percent` is negative or not finite, or the standard deviation overflows.
///
/// # Examples
/// ```
/// let m = ricemath_circuits::tolerance(1000.0, 5.0).unwrap();
/// assert_eq!(m.value(), 1000.0);
/// assert!((m.std_dev() - 28.867_513_459_481_287).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - JCGM (2008), JCGM 100:2008, Evaluation of measurement data: Guide to the expression of uncertainty in measurement (GUM), clause 4.3.7, eq. (7). Read: direct. Role: formula.
///
/// Method: `docs/methods/uncertain.md#tolerance`.
/// <!-- bib:end -->
pub fn tolerance(value: f64, percent: f64) -> Result<Measured<f64>, Error> {
    if !value.is_finite() {
        return Err(Error::invalid("value", "must be finite"));
    }
    if !percent.is_finite() || percent < 0.0 {
        return Err(Error::invalid("percent", "must be finite and not negative"));
    }
    let std_dev = percent / 100.0 * value.abs() / libm::sqrt(3.0);
    if !std_dev.is_finite() {
        return Err(Error::invalid(
            "value",
            "gives a standard deviation that is not finite",
        ));
    }
    Measured::new(value, std_dev)
        .map_err(|_| Error::invalid("value", "gives a standard deviation that is not finite"))
}

#[rustfmt::skip]
#[path = "generated/uncertain.rs"]
mod forms;
pub use forms::*;
