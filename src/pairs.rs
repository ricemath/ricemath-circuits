//! The best pair of standard parts for a divider ratio or a wanted resistance.

use crate::series::{MAX_EXP, MAX_VALUE, MIN_EXP, MIN_VALUE, scale};
use crate::{Error, Series, e_series_above, e_series_below, e_series_values};

/// Errors closer than this are equal (a relative error; real parts never differ by less).
pub(crate) const EQUAL: f64 = 1.0 / 1e15;

/// Both series neighbours of `target` (clamped into the valid range of values).
pub(crate) fn neighbours(target: f64, series: Series) -> [Option<f64>; 2] {
    let t = target.clamp(MIN_VALUE, MAX_VALUE);
    [
        e_series_below(t, series).ok(),
        e_series_above(t, series).ok(),
    ]
}

/// Calls `f` with each value of the series from 1e-12 to 1e15.
pub(crate) fn each_value(series: Series, mut f: impl FnMut(f64)) {
    for exp in MIN_EXP..=MAX_EXP {
        for &d in e_series_values(series) {
            let v = scale(d, exp);
            if (MIN_VALUE..=MAX_VALUE).contains(&v) {
                f(v);
            }
        }
    }
}

/// The best pair of a divider: `(r_top, r_bottom)` of the series, `ratio` = `r_bottom / (r_top + r_bottom)`.
///
/// The pair has the smallest relative error `|ratio_found / ratio - 1|` among all pairs of series values whose
/// total `r_top + r_bottom` is from `total_min` to `total_max` (ohm). Errors that differ by less than 1e-15 are
/// equal; an equal error takes the smaller total, then the smaller `r_top`. Valid range: `ratio` finite, above 0
/// and below 1; `0 < total_min <= total_max <= 1e15`. The search takes a few thousand steps. A `_u` form is not
/// given: the result is a step function of the ratio.
///
/// # Errors
/// `Error::Invalid` naming `ratio`, `total_min` or `total_max`; `total_min` also when no pair has a total in range.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Series, divider_best_pair};
/// let (top, bottom) = divider_best_pair(0.5, Series::E12, 1000.0, 30000.0).unwrap();
/// assert_eq!((top, bottom), (560.0, 560.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Method: `docs/methods/pairs.md#divider_best_pair`.
/// <!-- bib:end -->
pub fn divider_best_pair(
    ratio: f64,
    series: Series,
    total_min: f64,
    total_max: f64,
) -> Result<(f64, f64), Error> {
    if !(ratio > 0.0 && ratio < 1.0) {
        return Err(Error::invalid(
            "ratio",
            "must be finite, above 0 and below 1",
        ));
    }
    if !(total_min.is_finite() && total_min > 0.0) {
        return Err(Error::invalid("total_min", "must be finite and above 0"));
    }
    if !(total_max.is_finite() && total_max >= total_min && total_max <= MAX_VALUE) {
        return Err(Error::invalid(
            "total_max",
            "must be finite, at least total_min and at most 1e15",
        ));
    }
    let mut best: Option<(f64, f64, f64, f64)> = None; // error, total, top, bottom
    each_value(series, |rb| {
        let lo = (total_min - rb).max(MIN_VALUE);
        let hi = (total_max - rb).min(MAX_VALUE);
        if hi < lo {
            return;
        }
        let ideal = rb * (1.0 - ratio) / ratio;
        let [below, above] = neighbours(ideal.clamp(lo, hi), series);
        let edges = [neighbours(lo, series)[1], neighbours(hi, series)[0]];
        for rt in [below, above, edges[0], edges[1]].into_iter().flatten() {
            let total = rt + rb;
            if total < total_min || total > total_max {
                continue;
            }
            let err = (rb / total - ratio).abs() / ratio;
            let better = match best {
                None => true,
                Some((be, bt, brt, _)) => {
                    err < be - EQUAL
                        || ((err - be).abs() <= EQUAL
                            && (total, rt)
                                .partial_cmp(&(bt, brt))
                                .is_some_and(core::cmp::Ordering::is_lt))
                }
            };
            if better {
                best = Some((err, total, rt, rb));
            }
        }
    });
    best.map(|(_, _, top, bottom)| (top, bottom))
        .ok_or_else(|| {
            Error::invalid(
                "total_min",
                "leaves no pair of series values with a total in range",
            )
        })
}

/// How the parts of a [`ResistorPair`] are joined.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum PairKind {
    /// One part: `first` only, `second` is 0.
    Single,
    /// Two parts in series.
    Series,
    /// Two parts in parallel.
    Parallel,
}

/// The result of [`resistor_best_pair`].
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ResistorPair {
    /// How the parts are joined.
    pub kind: PairKind,
    /// The first part (ohm), not above the second.
    pub first: f64,
    /// The second part (ohm); 0 for a single part.
    pub second: f64,
    /// The value that the parts give (ohm).
    pub value: f64,
}

fn rank(kind: PairKind) -> u8 {
    match kind {
        PairKind::Single => 0,
        PairKind::Series => 1,
        PairKind::Parallel => 2,
    }
}

/// The best way to make `value` from the series: one part, two in series or two in parallel.
///
/// The best result has the smallest relative error `|found / value - 1|` over all those choices. Errors that
/// differ by less than 1e-15 are equal; an equal error takes fewer parts, then series before parallel, then the
/// smaller first part, then the smaller second part. Units: ohm. Valid range: `value` finite, from 1e-12 to 1e15.
/// A `_u` form is not given: the result is a step function of the value.
///
/// # Errors
/// `Error::Invalid` naming `value`.
///
/// # Examples
/// ```
/// use ricemath_circuits::{PairKind, Series, resistor_best_pair};
/// let p = resistor_best_pair(4700.0, Series::E12).unwrap();
/// assert_eq!((p.kind, p.first, p.value), (PairKind::Single, 4700.0, 4700.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.2), section 10.2. Read: direct. Role: see-also.
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.3), section 10.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/pairs.md#resistor_best_pair`.
/// <!-- bib:end -->
pub fn resistor_best_pair(value: f64, series: Series) -> Result<ResistorPair, Error> {
    if !value.is_finite() {
        return Err(Error::invalid("value", "must be finite"));
    }
    if !(MIN_VALUE..=MAX_VALUE).contains(&value) {
        return Err(Error::invalid("value", "must be from 1e-12 to 1e15"));
    }
    let mut best: Option<(f64, ResistorPair)> = None;
    let mut offer = |kind: PairKind, x: f64, y: f64| {
        let (first, second) = if x <= y || kind == PairKind::Single {
            (x, y)
        } else {
            (y, x)
        };
        let found = match kind {
            PairKind::Single => first,
            PairKind::Series => first + second,
            PairKind::Parallel => first * second / (first + second),
        };
        let err = (found / value - 1.0).abs();
        let key = |p: &ResistorPair| (rank(p.kind), p.first, p.second);
        let candidate = ResistorPair {
            kind,
            first,
            second: if kind == PairKind::Single {
                0.0
            } else {
                second
            },
            value: found,
        };
        let better = match &best {
            None => true,
            Some((be, bp)) => {
                err < be - EQUAL || ((err - be).abs() <= EQUAL && key(&candidate) < key(bp))
            }
        };
        if better {
            best = Some((err, candidate));
        }
    };
    for v in neighbours(value, series).into_iter().flatten() {
        offer(PairKind::Single, v, 0.0);
    }
    each_value(series, |a| {
        if a < value {
            for b in neighbours(value - a, series).into_iter().flatten() {
                offer(PairKind::Series, a, b);
            }
        }
        if a > value {
            let target = a * value / (a - value);
            for b in neighbours(target, series).into_iter().flatten() {
                offer(PairKind::Parallel, a, b);
            }
        }
    });
    best.map(|(_, p)| p)
        .ok_or_else(|| Error::invalid("value", "has no pair of series values"))
}

#[rustfmt::skip]
#[path = "generated/pairs.rs"]
mod forms;
pub use forms::*;
