//! Measured and uncertain numbers (the rules are in `spec/uncertainty.md`).

use crate::Error;
use core::fmt;

/// A measured number: a value and a standard deviation (0 for an exact number).
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Measured<T> {
    value: T,
    std_dev: T,
}

impl Measured<f64> {
    /// Makes a measured number. The value is not checked here: the function that receives it checks the range.
    ///
    /// # Errors
    /// `BadStdDev` when `std_dev` is negative, infinite or NaN.
    ///
    /// # Examples
    /// ```
    /// use ricemath_circuits::Measured;
    /// assert!(Measured::new(1.0, -1.0).is_err());
    /// assert_eq!(Measured::new(1.0, 0.5).unwrap().std_dev(), 0.5);
    /// ```
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/uncertain.md#measurednew`.
    /// <!-- bib:end -->
    pub fn new(value: f64, std_dev: f64) -> Result<Self, UncertainError> {
        if std_dev.is_finite() && std_dev >= 0.0 {
            Ok(Self { value, std_dev })
        } else {
            Err(UncertainError::BadStdDev { input: "" })
        }
    }

    /// Makes an exact number: the standard deviation is 0.
    ///
    /// # Examples
    /// ```
    /// assert_eq!(ricemath_circuits::Measured::exact(4.7).std_dev(), 0.0);
    /// ```
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/uncertain.md#measuredexact`.
    /// <!-- bib:end -->
    #[must_use]
    pub const fn exact(value: f64) -> Self {
        Self {
            value,
            std_dev: 0.0,
        }
    }
}

impl<T: Copy> Measured<T> {
    /// The value.
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/uncertain.md#measuredvalue`.
    /// <!-- bib:end -->
    #[must_use]
    pub const fn value(&self) -> T {
        self.value
    }

    /// The standard deviation.
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/uncertain.md#measuredstd_dev`.
    /// <!-- bib:end -->
    #[must_use]
    pub const fn std_dev(&self) -> T {
        self.std_dev
    }
}

/// The kind of a warning.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum WarningKind {
    /// The value plus or minus 2 standard deviations leaves the range of an input.
    NearLimit,
    /// An input is outside the range where a calibration was fitted.
    OutsideCalibration,
}

/// A warning that names the input.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Warning {
    /// The kind of the warning.
    pub kind: WarningKind,
    /// The name of the input.
    pub input: &'static str,
}

impl fmt::Display for Warning {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self.kind {
            WarningKind::NearLimit => write!(f, "near_limit: {}", self.input),
            WarningKind::OutsideCalibration => write!(f, "outside_calibration: {}", self.input),
        }
    }
}

/// A result with its standard deviation and an optional warning.
#[must_use]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Uncertain<T> {
    /// The value. It has the same bits as the plain result.
    pub value: T,
    /// The standard deviation.
    pub std_dev: T,
    /// A warning, when there is one.
    pub warning: Option<Warning>,
}

impl<T: fmt::Display> fmt::Display for Uncertain<T> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{} +/- {}", self.value, self.std_dev)?;
        match self.warning {
            Some(w) => write!(f, " (warning: {w})"),
            None => Ok(()),
        }
    }
}

/// A result that cannot be given, with the reason.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Unavailable {
    /// The reason.
    pub reason: &'static str,
}

impl fmt::Display for Unavailable {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "unavailable: {}", self.reason)
    }
}

/// One output of a function with more outputs.
pub type Field<T> = Result<Uncertain<T>, Unavailable>;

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
    Ok(Measured { value, std_dev })
}
