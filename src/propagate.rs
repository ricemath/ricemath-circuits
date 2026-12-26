//! Helpers for the `_propagate` forms with correlated inputs.
#![expect(
    clippy::indexing_slicing,
    reason = "numeric code with fixed-size and checked-length arrays"
)]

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
        for i in 0..N {
            if r[i][i].to_bits() != 1.0_f64.to_bits() {
                return Err(UncertainError::BadCorrelation {
                    reason: "has a diagonal other than 1",
                });
            }
            for j in 0..i {
                if r[i][j].to_bits() != r[j][i].to_bits() {
                    return Err(UncertainError::BadCorrelation {
                        reason: "is not symmetric",
                    });
                }
                if !(r[i][j] >= -1.0 && r[i][j] <= 1.0) {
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
    for i in 0..N {
        for j in 0..N {
            let r = match correlation {
                Some(r) => r[i][j],
                None if i == j => 1.0,
                None => 0.0,
            };
            variance += gradient[i] * gradient[j] * std_devs[i] * std_devs[j] * r;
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
