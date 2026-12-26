//! The E series of standard values (free sources, see PROVENANCE.md) and the nearest standard part.
//!
//! The digits of each series are integers: the mantissa times 100 (`470` is 4.7). Values are valid from
//! 1e-12 to 1e15 (any unit); the decades outside that range are not offered.

use crate::series_table::{E3, E6, E12, E24, E48, E96, E192};
use crate::{
    Error, Measured, Propagated, Unavailable, Uncertain, UncertainError, Warning, WarningKind,
};

/// An E series of standard values.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Series {
    /// 3 values per decade.
    E3,
    /// 6 values per decade.
    E6,
    /// 12 values per decade.
    E12,
    /// 24 values per decade.
    E24,
    /// 48 values per decade.
    E48,
    /// 96 values per decade.
    E96,
    /// 192 values per decade.
    E192,
}

pub(crate) const MIN_VALUE: f64 = 1.0 / 1e12;
pub(crate) const MAX_VALUE: f64 = 1e15;
pub(crate) const MIN_EXP: i32 = -12;
pub(crate) const MAX_EXP: i32 = 15;

/// 10 to the power `k`, exact for `k` up to 22.
fn pow10(k: u32) -> f64 {
    let mut x = 1.0;
    for _ in 0..k {
        x *= 10.0;
    }
    x
}

/// The value `digits / 100 * 10^exp` with one rounding.
pub(crate) fn scale(digits: u16, exp: i32) -> f64 {
    if exp >= 2 {
        f64::from(digits) * pow10((exp - 2).unsigned_abs())
    } else {
        f64::from(digits) / pow10((2 - exp).unsigned_abs())
    }
}

fn check_value(value: f64) -> Result<(), Error> {
    if !value.is_finite() {
        Err(Error::invalid("value", "must be finite"))
    } else if !(MIN_VALUE..=MAX_VALUE).contains(&value) {
        Err(Error::invalid("value", "must be from 1e-12 to 1e15"))
    } else {
        Ok(())
    }
}

/// The decade of a checked value: the largest exponent whose first value is at most `value`.
fn decade(value: f64) -> i32 {
    let mut exp = MIN_EXP;
    while exp < MAX_EXP && scale(100, exp + 1) <= value {
        exp += 1;
    }
    exp
}

fn below_checked(value: f64, series: Series) -> f64 {
    let exp = decade(value);
    let mut best = scale(100, exp);
    for &d in e_series_values(series) {
        let c = scale(d, exp);
        if c <= value {
            best = c;
        }
    }
    best
}

fn above_checked(value: f64, series: Series) -> f64 {
    let exp = decade(value);
    for &d in e_series_values(series) {
        let c = scale(d, exp);
        if c >= value {
            return c;
        }
    }
    scale(100, exp + 1)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The mantissa digits of a series, from 100 up (the mantissa times 100).
///
/// Units: none. Valid range: every [`Series`]. Errors: none.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, e_series_values};
/// assert_eq!(e_series_values(Series::E6), &[100, 150, 220, 330, 470, 680]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: constants.
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: constants.
///
/// Method: `docs/methods/series.md#e_series_values`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
#[must_use]
pub const fn e_series_values(series: Series) -> &'static [u16] {
    match series {
        Series::E3 => &E3,
        Series::E6 => &E6,
        Series::E12 => &E12,
        Series::E24 => &E24,
        Series::E48 => &E48,
        Series::E96 => &E96,
        Series::E192 => &E192,
    }
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The largest value of the series that is at most `value`.
///
/// Units: any (ohm, farad, ...). Valid range: `value` finite, from 1e-12 to 1e15.
/// Errors: `Error::Invalid` naming `value`. The `_u` form checks for a step near the value.
///
/// # Errors
/// `value` is not finite or is outside the range.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, e_series_below};
/// assert_eq!(e_series_below(5000.0, Series::E12).unwrap(), 4700.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: algorithm.
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: algorithm.
///
/// Method: `docs/methods/series.md#e_series_below`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn e_series_below(value: f64, series: Series) -> Result<f64, Error> {
    check_value(value)?;
    Ok(below_checked(value, series))
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The smallest value of the series that is at least `value`.
///
/// Units: any. Valid range: `value` finite, from 1e-12 to 1e15. Errors: `Error::Invalid` naming `value`.
///
/// # Errors
/// `value` is not finite or is outside the range.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, e_series_above};
/// assert_eq!(e_series_above(4800.0, Series::E12).unwrap(), 5600.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: algorithm.
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: algorithm.
///
/// Method: `docs/methods/series.md#e_series_above`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn e_series_above(value: f64, series: Series) -> Result<f64, Error> {
    check_value(value)?;
    Ok(above_checked(value, series))
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The value of the series nearest to `value` by ratio (a tie gives the lower value).
///
/// Units: any. Valid range: `value` finite, from 1e-12 to 1e15. Errors: `Error::Invalid` naming `value`.
///
/// # Errors
/// `value` is not finite or is outside the range.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, nearest_e_series};
/// assert_eq!(nearest_e_series(5000.0, Series::E12).unwrap(), 4700.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: algorithm.
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: algorithm.
///
/// Method: `docs/methods/series.md#nearest_e_series`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn nearest_e_series(value: f64, series: Series) -> Result<f64, Error> {
    check_value(value)?;
    let below = below_checked(value, series);
    let above = above_checked(value, series);
    Ok(if value / below <= above / value {
        below
    } else {
        above
    })
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// Tells whether `value` is a value of the series, in any decade from 1e-12 to 1e15.
///
/// Units: any. Valid range: any `f64`. Errors: none; a value that is not finite or out of range gives `false`.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, is_e_series};
/// assert!(is_e_series(4700.0, Series::E12));
/// assert!(!is_e_series(4800.0, Series::E12));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: algorithm.
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: algorithm.
///
/// Method: `docs/methods/series.md#is_e_series`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
#[must_use]
pub fn is_e_series(value: f64, series: Series) -> bool {
    check_value(value).is_ok() && below_checked(value, series).to_bits() == value.to_bits()
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The usual tolerance of a part of the series, in percent: E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; E3 gives an error because no free source gives its value.
///
/// Units: percent. Valid range: every [`Series`] but E3. Errors: `Error::NoValue` for E3. The data is in `spec/e_series.tsv`.
///
/// # Errors
///
/// `Error::NoValue` for `Series::E3`: no free source gives its tolerance.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, series_tolerance_percent};
/// assert_eq!(series_tolerance_percent(Series::E24), Ok(5.0));
/// assert!(series_tolerance_percent(Series::E3).is_err());
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - University of Notre Dame (unknown), EIA Standard Resistor Values, locator missing. Read: none. Role: constants.
/// - US Department of Defense (2007), MIL-R-10509J: Resistors, fixed, film (high stability), general specification (Table III, page 3), locator missing. Read: none. Role: constants.
///
/// Method: `docs/methods/series.md#series_tolerance_percent`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub const fn series_tolerance_percent(series: Series) -> Result<f64, Error> {
    match series {
        // Owner decision of 2026-12-25: no free source gives this value, so the library does not give it.
        // Do not add it from memory or from a paid standard. It can come back only with a free source that
        // was read.
        Series::E3 => Err(Error::NoValue { input: "series" }),
        Series::E6 => Ok(20.0),
        Series::E12 => Ok(10.0),
        Series::E24 => Ok(5.0),
        Series::E48 => Ok(2.0),
        Series::E96 => Ok(1.0),
        Series::E192 => Ok(0.5),
    }
}

type Plain = fn(f64, Series) -> Result<f64, Error>;

/// The result is a step function: its derivative is 0 except at the steps. Near a step the standard deviation
/// is `Unavailable`, unless the steps in two standard deviations total at most 1 % of the standard deviation.
#[expect(
    clippy::trivially_copy_pass_by_ref,
    reason = "same slice form as the public propagate functions"
)]
fn step_propagate(
    plain: Plain,
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
    series: Series,
) -> Result<Propagated<f64, 1>, UncertainError> {
    if let Some(r) = correlation {
        if r[0][0].to_bits() != 1.0_f64.to_bits() {
            return Err(UncertainError::BadCorrelation {
                reason: "has a diagonal other than 1",
            });
        }
    }
    let measured = Measured::new(values[0], std_devs[0])
        .map_err(|_| UncertainError::BadStdDev { input: "value" })?;
    let (value, sd) = (measured.value(), measured.std_dev());
    let result = plain(value, series)?;
    let mut warning = None;
    let mut std_dev = 0.0;
    if sd > 0.0 {
        let (lo, hi) = (value - 2.0 * sd, value + 2.0 * sd);
        if lo < MIN_VALUE || hi > MAX_VALUE {
            warning = Some(Warning {
                kind: WarningKind::NearLimit,
                input: "value",
            });
        }
        let f_lo = plain(lo.max(MIN_VALUE), series)?;
        let f_hi = plain(hi.min(MAX_VALUE), series)?;
        if f_lo.to_bits() != f_hi.to_bits() {
            if (f_hi - f_lo).abs() <= sd / 100.0 {
                warning = Some(Warning {
                    kind: WarningKind::NearLimit,
                    input: "value",
                });
            } else {
                return Err(UncertainError::Unavailable(Unavailable {
                    reason: "value is within 2 standard deviations of a step of the result",
                }));
            }
        }
        std_dev = 0.0;
    }
    Ok(Propagated {
        output: Uncertain {
            value: result,
            std_dev,
            warning,
        },
        gradient: [0.0],
    })
}

fn step_u(
    plain: Plain,
    value: Measured<f64>,
    series: Series,
) -> Result<Uncertain<f64>, UncertainError> {
    step_propagate(plain, &[value.value()], &[value.std_dev()], None, series).map(|p| p.output)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`nearest_e_series`] for a measured value. The derivative is 0 except at the steps.
///
/// # Errors
/// As the plain call, a bad standard deviation, or `Unavailable` within 2 standard deviations of a step.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, Series, nearest_e_series_u};
/// let r = nearest_e_series_u(Measured::new(4700.0, 10.0).unwrap(), Series::E12).unwrap();
/// assert_eq!((r.value, r.std_dev), (4700.0, 0.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `nearest_e_series`.
/// <!-- bib:end -->
pub fn nearest_e_series_u(
    value: Measured<f64>,
    series: Series,
) -> Result<Uncertain<f64>, UncertainError> {
    step_u(nearest_e_series, value, series)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`nearest_e_series`] with a standard deviation, a correlation matrix (1 by 1) and the gradient (always 0).
///
/// # Errors
/// As [`nearest_e_series_u`], and `BadCorrelation` when the diagonal is not 1.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, nearest_e_series_propagate};
/// let p = nearest_e_series_propagate(&[4700.0], &[0.0], None, Series::E12).unwrap();
/// assert_eq!((p.output.value, p.gradient[0]), (4700.0, 0.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `nearest_e_series`.
/// <!-- bib:end -->
pub fn nearest_e_series_propagate(
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
    series: Series,
) -> Result<Propagated<f64, 1>, UncertainError> {
    step_propagate(nearest_e_series, values, std_devs, correlation, series)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`e_series_below`] for a measured value. The derivative is 0 except at the steps.
///
/// # Errors
/// As [`nearest_e_series_u`].
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, Series, e_series_below_u};
/// let r = e_series_below_u(Measured::exact(5000.0), Series::E12).unwrap();
/// assert_eq!(r.value, 4700.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `e_series_below`.
/// <!-- bib:end -->
pub fn e_series_below_u(
    value: Measured<f64>,
    series: Series,
) -> Result<Uncertain<f64>, UncertainError> {
    step_u(e_series_below, value, series)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`e_series_below`] with a standard deviation, a correlation matrix and the gradient.
///
/// # Errors
/// As [`nearest_e_series_propagate`].
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, e_series_below_propagate};
/// let p = e_series_below_propagate(&[5000.0], &[0.0], None, Series::E12).unwrap();
/// assert_eq!(p.output.value, 4700.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `e_series_below`.
/// <!-- bib:end -->
pub fn e_series_below_propagate(
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
    series: Series,
) -> Result<Propagated<f64, 1>, UncertainError> {
    step_propagate(e_series_below, values, std_devs, correlation, series)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`e_series_above`] for a measured value. The derivative is 0 except at the steps.
///
/// # Errors
/// As [`nearest_e_series_u`].
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, Series, e_series_above_u};
/// let r = e_series_above_u(Measured::exact(4800.0), Series::E12).unwrap();
/// assert_eq!(r.value, 5600.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `e_series_above`.
/// <!-- bib:end -->
pub fn e_series_above_u(
    value: Measured<f64>,
    series: Series,
) -> Result<Uncertain<f64>, UncertainError> {
    step_u(e_series_above, value, series)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// [`e_series_above`] with a standard deviation, a correlation matrix and the gradient.
///
/// # Errors
/// As [`nearest_e_series_propagate`].
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, e_series_above_propagate};
/// let p = e_series_above_propagate(&[4800.0], &[0.0], None, Series::E12).unwrap();
/// assert_eq!(p.output.value, 5600.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `e_series_above`.
/// <!-- bib:end -->
pub fn e_series_above_propagate(
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
    series: Series,
) -> Result<Propagated<f64, 1>, UncertainError> {
    step_propagate(e_series_above, values, std_devs, correlation, series)
}
