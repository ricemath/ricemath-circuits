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

/// The standard deviation from the gradient, the standard deviations and the correlation.
pub(crate) fn std_dev<const N: usize>(
    gradient: &[f64; N],
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
) -> Result<f64, UncertainError> {
    let mut variance = 0.0;
    for (i, (gi, si)) in gradient.iter().zip(std_devs).enumerate() {
        for (j, (gj, sj)) in gradient.iter().zip(std_devs).enumerate() {
            let r = match correlation {
                Some(r) => r.get(i).and_then(|row| row.get(j)).copied().unwrap_or(0.0),
                None if i == j => 1.0,
                None => 0.0,
            };
            variance += gi * gj * si * sj * r;
        }
    }
    let sd = libm::sqrt(variance.max(0.0));
    if sd.is_finite() {
        Ok(sd)
    } else {
        Err(UncertainError::Plain(Error::invalid(
            "std_dev",
            "gives a result standard deviation that is not finite",
        )))
    }
}
