//! Helpers for the `_propagate` forms with correlated inputs.

use crate::{Error, UncertainError};

/// Checks the standard deviations and the correlation matrix.
pub(crate) fn check<const N: usize>(
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
    names: &[&'static str; N],
) -> Result<(), UncertainError> {
    for (s, name) in std_devs.iter().zip(names) {
        if !(s.is_finite() && *s >= 0.0) {
            return Err(UncertainError::BadStdDev { input: name });
        }
    }
    if let Some(r) = correlation {
        for (i, row) in r.iter().enumerate() {
            if row.get(i).map(|d| d.to_bits()) != Some(1.0_f64.to_bits()) {
                return Err(UncertainError::BadCorrelation {
                    reason: "has a diagonal other than 1",
                });
            }
            for (j, &x) in row.iter().enumerate().take(i) {
                let mirror = r.get(j).and_then(|other| other.get(i)).copied();
                if mirror.map(f64::to_bits) != Some(x.to_bits()) {
                    return Err(UncertainError::BadCorrelation {
                        reason: "is not symmetric",
                    });
                }
                if !(-1.0..=1.0).contains(&x) {
                    return Err(UncertainError::BadCorrelation {
                        reason: "has an entry outside -1 to 1",
                    });
                }
            }
        }
    }
    Ok(())
}

/// The correlation of inputs `i` and `j`: the identity when `correlation` is `None`.
fn corr_at<const N: usize>(correlation: Option<&[[f64; N]; N]>, i: usize, j: usize) -> f64 {
    match correlation {
        Some(r) => r.get(i).and_then(|row| row.get(j)).copied().unwrap_or(0.0),
        None if i == j => 1.0,
        None => 0.0,
    }
}

/// The variance sum in the order of the inputs. A term with a zero factor adds nothing and is skipped,
/// so an infinite product times a zero deviation never becomes NaN.
fn sum_plain<const N: usize>(
    gradient: &[f64; N],
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
) -> f64 {
    let mut variance = 0.0;
    for (i, (gi, si)) in gradient.iter().zip(std_devs).enumerate() {
        for (j, (gj, sj)) in gradient.iter().zip(std_devs).enumerate() {
            let r = corr_at(correlation, i, j);
            if *gi == 0.0 || *si == 0.0 || *gj == 0.0 || *sj == 0.0 || r == 0.0 {
                continue;
            }
            variance += gi * gj * si * sj * r;
        }
    }
    variance
}

/// The variance sum of the scaled terms `(g_i s_i / m) (g_j s_j / m) r`, which stays finite.
fn sum_scaled<const N: usize>(
    gradient: &[f64; N],
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
    m: f64,
) -> f64 {
    let mut variance = 0.0;
    for (i, (gi, si)) in gradient.iter().zip(std_devs).enumerate() {
        for (j, (gj, sj)) in gradient.iter().zip(std_devs).enumerate() {
            let r = corr_at(correlation, i, j);
            if *gi == 0.0 || *si == 0.0 || *gj == 0.0 || *sj == 0.0 || r == 0.0 {
                continue;
            }
            variance += (gi * si / m) * (gj * sj / m) * r;
        }
    }
    variance
}

/// The standard deviation from the gradient, the standard deviations and the correlation.
///
/// When the plain sum is not finite, the sum is taken on terms scaled by the largest `|g_i s_i|`, so a
/// large slope with a small deviation keeps its true value. When that largest value is not finite, the
/// result is the error.
pub(crate) fn std_dev<const N: usize>(
    gradient: &[f64; N],
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
) -> Result<f64, UncertainError> {
    let plain = sum_plain(gradient, std_devs, correlation);
    let sd = if plain.is_finite() {
        libm::sqrt(plain.max(0.0))
    } else {
        let m = gradient
            .iter()
            .zip(std_devs)
            .fold(0.0_f64, |acc, (g, s)| {
                let p = (g * s).abs();
                if p.is_nan() || acc.is_nan() {
                    f64::NAN
                } else if p > acc {
                    p
                } else {
                    acc
                }
            });
        if m.is_finite() && m > 0.0 {
            m * libm::sqrt(sum_scaled(gradient, std_devs, correlation, m).max(0.0))
        } else {
            f64::NAN
        }
    };
    if sd.is_finite() {
        Ok(sd)
    } else {
        Err(UncertainError::Plain(Error::invalid(
            "std_dev",
            "gives a result standard deviation that is not finite",
        )))
    }
}

#[cfg(test)]
mod tests {
    use super::std_dev;

    #[test]
    fn zero_deviation_with_a_huge_slope_keeps_the_true_value() {
        let sd = std_dev(&[1e200, 1.0], &[0.0, 1.0], None);
        assert_eq!(sd.ok(), Some(1.0));
    }

    #[test]
    fn large_slopes_with_negative_correlation_keep_the_true_value() {
        let r = [[1.0, -0.5], [-0.5, 1.0]];
        let sd = std_dev(&[1e200, 1e200], &[1.0, 1.0], Some(&r));
        let got = sd.unwrap_or(0.0);
        assert!(got > 9.9e199 && got < 1.01e200, "got {got}");
    }

    #[test]
    fn ordinary_case_is_unchanged() {
        let sd = std_dev(&[2.0, 3.0], &[0.5, 0.25], None);
        assert_eq!(sd.ok(), Some((1.0_f64 + 0.5625).sqrt()));
    }
}
