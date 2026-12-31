//! Ohm's law, series and parallel parts, dividers, the Wheatstone bridge and the delta and wye change.
#![expect(
    clippy::indexing_slicing,
    reason = "numeric code with fixed-size and checked-length arrays"
)]

use crate::propagate;
use crate::{Error, Measured, Propagated, Uncertain, UncertainError, Warning, WarningKind};

/// The result of a `_propagate` form with `M` outputs and `N` inputs.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct PropagatedSet<const M: usize, const N: usize> {
    /// The results. They share the inputs, so they are correlated.
    pub outputs: [Uncertain<f64>; M],
    /// The partial derivatives: `jacobian[k][i]` is the derivative of output `k` by input `i`.
    pub jacobian: [[f64; N]; M],
}

/// A limit of an input: the lowest allowed value, and whether that value is itself refused.
pub(crate) type Limit = (f64, bool);
pub(crate) const FREE: Limit = (f64::NEG_INFINITY, false);
pub(crate) const POSITIVE: Limit = (0.0, true);
pub(crate) const NOT_NEGATIVE: Limit = (0.0, false);

fn finite(name: &'static str, x: f64, limit: Limit) -> Result<(), Error> {
    if !x.is_finite() {
        Err(Error::invalid(name, "must be finite"))
    } else if limit.1 && x <= limit.0 {
        Err(Error::invalid(name, "must be above 0"))
    } else if x < limit.0 {
        Err(Error::invalid(name, "must not be negative"))
    } else {
        Ok(())
    }
}

pub(crate) fn check_all<const N: usize>(
    values: &[f64; N],
    names: &[&'static str; N],
    limits: &[Limit; N],
) -> Result<(), Error> {
    for i in 0..N {
        finite(names[i], values[i], limits[i])?;
    }
    Ok(())
}

pub(crate) fn result_ok(x: f64) -> Result<f64, Error> {
    if x.is_finite() {
        Ok(x)
    } else {
        Err(Error::invalid("result", "is not finite for these inputs"))
    }
}

pub(crate) fn warning<const N: usize>(
    values: &[f64; N],
    std_devs: &[f64; N],
    names: &[&'static str; N],
    limits: &[Limit; N],
) -> Option<Warning> {
    for i in 0..N {
        let low = values[i] - 2.0 * std_devs[i];
        let (lo, open) = limits[i];
        if std_devs[i] > 0.0 && (if open { low <= lo } else { low < lo }) {
            return Some(Warning {
                kind: WarningKind::NearLimit,
                input: names[i],
            });
        }
    }
    None
}

pub(crate) fn all_finite(g: &[f64]) -> Result<(), UncertainError> {
    if g.iter().all(|x| x.is_finite()) {
        Ok(())
    } else {
        Err(Error::invalid("result", "has a derivative that is not finite").into())
    }
}

/// One output with `N` inputs: the standard deviation, the gradient and the warning.
pub(crate) fn one<const N: usize>(
    core: fn(&[f64; N]) -> Result<f64, Error>,
    grad: fn(&[f64; N]) -> [f64; N],
    names: &[&'static str; N],
    limits: &[Limit; N],
    values: &[f64; N],
    std_devs: &[f64; N],
    correlation: Option<&[[f64; N]; N]>,
) -> Result<Propagated<f64, N>, UncertainError> {
    propagate::check(std_devs, correlation, names)?;
    check_all(values, names, limits)?;
    let value = core(values)?;
    let gradient = grad(values);
    all_finite(&gradient)?;
    let std_dev = propagate::std_dev(&gradient, std_devs, correlation)?;
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev,
            warning: warning(values, std_devs, names, limits),
        },
        gradient,
    })
}

/// Makes the `_u` and `_propagate` forms of a function with one output.
macro_rules! forms {
    ($u:ident, $p:ident, $core:ident, $grad:ident, $n:literal, [$($arg:ident),+],
     $names:expr, $limits:expr, $udoc:expr, $pdoc:expr) => {
        #[doc = $udoc]
        pub fn $u($($arg: Measured<f64>),+) -> Result<Uncertain<f64>, UncertainError> {
            $p(&[$($arg.value()),+], &[$($arg.std_dev()),+], None).map(|p| p.output)
        }

        #[doc = $pdoc]
        pub fn $p(
            values: &[f64; $n],
            std_devs: &[f64; $n],
            correlation: Option<&[[f64; $n]; $n]>,
        ) -> Result<Propagated<f64, $n>, UncertainError> {
            one($core, $grad, &$names, &$limits, values, std_devs, correlation)
        }
    };
}

// ---- Ohm's law and power ------------------------------------------------------------------------------------

fn voltage_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] * v[1])
}
fn voltage_grad(v: &[f64; 2]) -> [f64; 2] {
    [v[1], v[0]]
}
fn current_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] / v[1])
}
fn current_grad(v: &[f64; 2]) -> [f64; 2] {
    [1.0 / v[1], -v[0] / (v[1] * v[1])]
}
fn resistance_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] / v[1])
}
fn resistance_grad(v: &[f64; 2]) -> [f64; 2] {
    [1.0 / v[1], -v[0] / (v[1] * v[1])]
}
fn pv_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] * v[0] / v[1])
}
fn pv_grad(v: &[f64; 2]) -> [f64; 2] {
    [2.0 * v[0] / v[1], -v[0] * v[0] / (v[1] * v[1])]
}
fn pi_core(v: &[f64; 2]) -> Result<f64, Error> {
    result_ok(v[0] * v[0] * v[1])
}
fn pi_grad(v: &[f64; 2]) -> [f64; 2] {
    [2.0 * v[0] * v[1], v[0] * v[0]]
}

const VR: [&str; 2] = ["current", "resistance"];
const VR_L: [Limit; 2] = [FREE, NOT_NEGATIVE];
const IV: [&str; 2] = ["voltage", "resistance"];
const IV_L: [Limit; 2] = [FREE, POSITIVE];
const RV: [&str; 2] = ["voltage", "current"];
const RV_L: [Limit; 2] = [FREE, POSITIVE];
const PV: [&str; 2] = ["voltage", "resistance"];
const PI: [&str; 2] = ["current", "resistance"];

/// The voltage `current * resistance` (volt) of a current (ampere) through a resistance (ohm).
///
/// Valid range: `current` finite; `resistance` finite and not negative. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::ohms_law_voltage(0.002, 1000.0).unwrap(), 2.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#ohms_law_voltage`.
/// <!-- bib:end -->
pub fn ohms_law_voltage(current: f64, resistance: f64) -> Result<f64, Error> {
    check_all(&[current, resistance], &VR, &VR_L)?;
    voltage_core(&[current, resistance])
}
forms!(
    ohms_law_voltage_u,
    ohms_law_voltage_propagate,
    voltage_core,
    voltage_grad,
    2,
    [current, resistance],
    VR,
    VR_L,
    "[`ohms_law_voltage`] for measured inputs. Gradient: `resistance`, `current`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, ohms_law_voltage_u};\nlet r = ohms_law_voltage_u(Measured::exact(0.002), Measured::new(1000.0, 10.0).unwrap()).unwrap();\nassert_eq!(r.value, 2.0);\nassert!((r.std_dev - 0.02).abs() < 1e-15);\n```",
    "[`ohms_law_voltage`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::ohms_law_voltage_propagate(&[0.002, 1000.0], &[0.0, 10.0], None).unwrap();\nassert_eq!(p.gradient, [1000.0, 0.002]);\n```"
);

/// The current `voltage / resistance` (ampere) of a voltage (volt) over a resistance (ohm).
///
/// Valid range: `voltage` finite; `resistance` finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::ohms_law_current(5.0, 1000.0).unwrap(), 0.005);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#ohms_law_current`.
/// <!-- bib:end -->
pub fn ohms_law_current(voltage: f64, resistance: f64) -> Result<f64, Error> {
    check_all(&[voltage, resistance], &IV, &IV_L)?;
    current_core(&[voltage, resistance])
}
forms!(
    ohms_law_current_u,
    ohms_law_current_propagate,
    current_core,
    current_grad,
    2,
    [voltage, resistance],
    IV,
    IV_L,
    "[`ohms_law_current`] for measured inputs. Gradient: `1/R`, `-V/R^2`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, ohms_law_current_u};\nlet r = ohms_law_current_u(Measured::exact(5.0), Measured::exact(1000.0)).unwrap();\nassert_eq!(r.value, 0.005);\n```",
    "[`ohms_law_current`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::ohms_law_current_propagate(&[5.0, 1000.0], &[0.0, 0.0], None).unwrap();\nassert_eq!(p.gradient[0], 0.001);\n```"
);

/// The resistance `voltage / current` (ohm) from a voltage (volt) and a current (ampere).
///
/// Valid range: `voltage` finite; `current` finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::ohms_law_resistance(5.0, 0.005).unwrap(), 1000.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#ohms_law_resistance`.
/// <!-- bib:end -->
pub fn ohms_law_resistance(voltage: f64, current: f64) -> Result<f64, Error> {
    check_all(&[voltage, current], &RV, &RV_L)?;
    resistance_core(&[voltage, current])
}
forms!(
    ohms_law_resistance_u,
    ohms_law_resistance_propagate,
    resistance_core,
    resistance_grad,
    2,
    [voltage, current],
    RV,
    RV_L,
    "[`ohms_law_resistance`] for measured inputs. Gradient: `1/I`, `-V/I^2`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, ohms_law_resistance_u};\nlet r = ohms_law_resistance_u(Measured::exact(5.0), Measured::exact(0.005)).unwrap();\nassert_eq!(r.value, 1000.0);\n```",
    "[`ohms_law_resistance`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::ohms_law_resistance_propagate(&[5.0, 0.005], &[0.0, 0.0], None).unwrap();\nassert_eq!(p.gradient[0], 200.0);\n```"
);

/// The power `voltage^2 / resistance` (watt) from a voltage (volt) and a resistance (ohm).
///
/// Valid range: `voltage` finite; `resistance` finite and above 0. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::power_from_voltage(10.0, 100.0).unwrap(), 1.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.13), section 9.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#power_from_voltage`.
/// <!-- bib:end -->
pub fn power_from_voltage(voltage: f64, resistance: f64) -> Result<f64, Error> {
    check_all(&[voltage, resistance], &PV, &IV_L)?;
    pv_core(&[voltage, resistance])
}
forms!(
    power_from_voltage_u,
    power_from_voltage_propagate,
    pv_core,
    pv_grad,
    2,
    [voltage, resistance],
    PV,
    IV_L,
    "[`power_from_voltage`] for measured inputs. Gradient: `2V/R`, `-V^2/R^2`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, power_from_voltage_u};\nlet r = power_from_voltage_u(Measured::exact(10.0), Measured::exact(100.0)).unwrap();\nassert_eq!(r.value, 1.0);\n```",
    "[`power_from_voltage`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::power_from_voltage_propagate(&[10.0, 100.0], &[0.0, 0.0], None).unwrap();\nassert_eq!(p.gradient[0], 0.2);\n```"
);

/// The power `current^2 * resistance` (watt) from a current (ampere) and a resistance (ohm).
///
/// Valid range: `current` finite; `resistance` finite and not negative. The result must be finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::power_from_current(0.5, 8.0).unwrap(), 2.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.13), section 9.5. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#power_from_current`.
/// <!-- bib:end -->
pub fn power_from_current(current: f64, resistance: f64) -> Result<f64, Error> {
    check_all(&[current, resistance], &PI, &VR_L)?;
    pi_core(&[current, resistance])
}
forms!(
    power_from_current_u,
    power_from_current_propagate,
    pi_core,
    pi_grad,
    2,
    [current, resistance],
    PI,
    VR_L,
    "[`power_from_current`] for measured inputs. Gradient: `2IR`, `I^2`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, power_from_current_u};\nlet r = power_from_current_u(Measured::exact(0.5), Measured::exact(8.0)).unwrap();\nassert_eq!(r.value, 2.0);\n```",
    "[`power_from_current`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::power_from_current_propagate(&[0.5, 8.0], &[0.0, 0.0], None).unwrap();\nassert_eq!(p.gradient[1], 0.25);\n```"
);

// ---- Series and parallel ------------------------------------------------------------------------------------

fn check_slice(values: &[f64], limit: Limit) -> Result<(), Error> {
    if values.is_empty() {
        return Err(Error::invalid("values", "must not be empty"));
    }
    for &x in values {
        finite("values", x, limit)?;
    }
    Ok(())
}

fn sum_of(it: impl Iterator<Item = f64>) -> Result<f64, Error> {
    result_ok(it.sum())
}

/// The value `1 / sum(1 / x)`.
fn parallel_of(it: impl Iterator<Item = f64>) -> Result<f64, Error> {
    let total: f64 = it.map(|x| 1.0 / x).sum();
    if total.is_finite() && total > 0.0 {
        result_ok(1.0 / total)
    } else {
        Err(Error::invalid("values", "give a result that is not finite"))
    }
}

fn u_check(values: &[Measured<f64>], limit: Limit) -> Result<(), UncertainError> {
    for m in values {
        if !(m.std_dev().is_finite() && m.std_dev() >= 0.0) {
            return Err(UncertainError::BadStdDev { input: "values" });
        }
    }
    if values.is_empty() {
        return Err(Error::invalid("values", "must not be empty").into());
    }
    for m in values {
        finite("values", m.value(), limit)?;
    }
    Ok(())
}

fn u_warning(values: &[Measured<f64>], limit: Limit) -> Option<Warning> {
    values
        .iter()
        .any(|m| {
            let low = m.value() - 2.0 * m.std_dev();
            m.std_dev() > 0.0
                && (if limit.1 {
                    low <= limit.0
                } else {
                    low < limit.0
                })
        })
        .then_some(Warning {
            kind: WarningKind::NearLimit,
            input: "values",
        })
}

fn u_finish(
    value: f64,
    variance: f64,
    warning: Option<Warning>,
) -> Result<Uncertain<f64>, UncertainError> {
    let std_dev = libm::sqrt(variance);
    if std_dev.is_finite() {
        Ok(Uncertain {
            value,
            std_dev,
            warning,
        })
    } else {
        Err(Error::invalid(
            "std_dev",
            "gives a result standard deviation that is not finite",
        )
        .into())
    }
}

/// The sum of measured parts; the inputs are independent.
fn sum_u(values: &[Measured<f64>], limit: Limit) -> Result<Uncertain<f64>, UncertainError> {
    u_check(values, limit)?;
    let value = sum_of(values.iter().map(Measured::value))?;
    let variance: f64 = values.iter().map(|m| m.std_dev() * m.std_dev()).sum();
    u_finish(value, variance, u_warning(values, limit))
}

/// The reciprocal sum of measured parts; the inputs are independent. Derivative `(R / x)^2`.
fn reciprocal_u(values: &[Measured<f64>]) -> Result<Uncertain<f64>, UncertainError> {
    u_check(values, POSITIVE)?;
    let value = parallel_of(values.iter().map(Measured::value))?;
    let variance: f64 = values
        .iter()
        .map(|m| {
            let g = value / m.value();
            g * g * g * g * m.std_dev() * m.std_dev()
        })
        .sum();
    u_finish(value, variance, u_warning(values, POSITIVE))
}

/// The total resistance (ohm) of parts in series: the sum.
///
/// Valid range: at least one value; each finite and not negative; the sum finite. The `_u` form takes
/// independent measured parts; there is no `_propagate` form for a slice (`spec/uncertainty.md` section 2).
///
/// # Errors
/// `Error::Invalid` naming `values`.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::series(&[100.0, 220.0]).unwrap(), 320.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.2), section 10.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#series`.
/// <!-- bib:end -->
pub fn series(values: &[f64]) -> Result<f64, Error> {
    check_slice(values, NOT_NEGATIVE)?;
    sum_of(values.iter().copied())
}

/// [`series`] for independent measured parts. The standard deviation is the root of the sum of squares.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, series_u};
/// let r = series_u(&[Measured::new(3.0, 3.0).unwrap(), Measured::new(4.0, 4.0).unwrap()]).unwrap();
/// assert_eq!((r.value, r.std_dev), (7.0, 5.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `series`.
/// <!-- bib:end -->
pub fn series_u(values: &[Measured<f64>]) -> Result<Uncertain<f64>, UncertainError> {
    sum_u(values, NOT_NEGATIVE)
}

/// The total resistance (ohm) of parts in parallel: `1 / sum(1 / x)`.
///
/// Valid range: at least one value; each finite and above 0. Example: two equal parts give half.
///
/// # Errors
/// `Error::Invalid` naming `values`.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::parallel(&[100.0, 100.0]).unwrap(), 50.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.3), section 10.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#parallel`.
/// <!-- bib:end -->
pub fn parallel(values: &[f64]) -> Result<f64, Error> {
    check_slice(values, POSITIVE)?;
    parallel_of(values.iter().copied())
}

/// [`parallel`] for independent measured parts. Derivative of each part: `(R / x)^2`.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, parallel_u};
/// let r = parallel_u(&[Measured::exact(100.0), Measured::exact(100.0)]).unwrap();
/// assert_eq!(r.value, 50.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `parallel`.
/// <!-- bib:end -->
pub fn parallel_u(values: &[Measured<f64>]) -> Result<Uncertain<f64>, UncertainError> {
    reciprocal_u(values)
}

fn gcd(mut a: u128, mut b: u128) -> u128 {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}

/// The exact parallel value of integer resistances as a fraction in lowest terms: `(numerator, denominator)`.
///
/// Units: any unit of the integers. Valid range: at least one value; each above 0. The fraction `1 / sum(1 / x)`
/// is computed without rounding.
///
/// # Errors
/// `Error::Invalid` naming `values` when a value is 0, the slice is empty, or the numerator or denominator does not
/// fit in `u64`.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::parallel_exact(&[2, 3]).unwrap(), (6, 5));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.3), section 10.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#parallel_exact`.
/// <!-- bib:end -->
pub fn parallel_exact(values: &[u64]) -> Result<(u64, u64), Error> {
    if values.is_empty() {
        return Err(Error::invalid("values", "must not be empty"));
    }
    // The sum of the reciprocals is n / d.
    let (mut n, mut d) = (0_u128, 1_u128);
    for &x in values {
        if x == 0 {
            return Err(Error::invalid("values", "must be above 0"));
        }
        let x = u128::from(x);
        let overflow = || Error::invalid("values", "give a fraction that does not fit in u64");
        let num = n
            .checked_mul(x)
            .and_then(|a| a.checked_add(d))
            .ok_or_else(overflow)?;
        let den = d.checked_mul(x).ok_or_else(overflow)?;
        let g = gcd(num, den);
        (n, d) = (num / g, den / g);
    }
    match (u64::try_from(d), u64::try_from(n)) {
        (Ok(a), Ok(b)) => Ok((a, b)),
        _ => Err(Error::invalid(
            "values",
            "give a fraction that does not fit in u64",
        )),
    }
}

/// The total capacitance (farad) of capacitors in series: `1 / sum(1 / x)`.
///
/// Valid range: at least one value; each finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming `values`.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::capacitors_series(&[2e-6, 2e-6]).unwrap(), 1e-6);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (8.7), section 8.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#capacitors_series`.
/// <!-- bib:end -->
pub fn capacitors_series(values: &[f64]) -> Result<f64, Error> {
    parallel(values)
}

/// [`capacitors_series`] for independent measured parts.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, capacitors_series_u};
/// let r = capacitors_series_u(&[Measured::exact(2.0), Measured::exact(2.0)]).unwrap();
/// assert_eq!(r.value, 1.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `capacitors_series`.
/// <!-- bib:end -->
pub fn capacitors_series_u(values: &[Measured<f64>]) -> Result<Uncertain<f64>, UncertainError> {
    reciprocal_u(values)
}

/// The total capacitance (farad) of capacitors in parallel: the sum.
///
/// Valid range: at least one value; each finite and not negative.
///
/// # Errors
/// `Error::Invalid` naming `values`.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::capacitors_parallel(&[1e-6, 2e-6]).unwrap(), 3e-6);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (8.8), section 8.2. Read: direct. Role: formula.
///
/// Method: `docs/methods/network.md#capacitors_parallel`.
/// <!-- bib:end -->
pub fn capacitors_parallel(values: &[f64]) -> Result<f64, Error> {
    series(values)
}

/// [`capacitors_parallel`] for independent measured parts.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, capacitors_parallel_u};
/// let r = capacitors_parallel_u(&[Measured::exact(1.0), Measured::exact(2.0)]).unwrap();
/// assert_eq!(r.value, 3.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `capacitors_parallel`.
/// <!-- bib:end -->
pub fn capacitors_parallel_u(values: &[Measured<f64>]) -> Result<Uncertain<f64>, UncertainError> {
    sum_u(values, NOT_NEGATIVE)
}

// ---- Dividers -----------------------------------------------------------------------------------------------

/// `x * b / (a + b)`, with the pair `a`, `b` not both 0.
fn split_core(v: &[f64; 3], name: &'static str) -> Result<f64, Error> {
    let s = v[1] + v[2];
    if s == 0.0 {
        return Err(Error::invalid(
            name,
            "must not be 0 when the other resistance is 0",
        ));
    }
    result_ok(v[0] * v[2] / s)
}
fn split_grad(v: &[f64; 3]) -> [f64; 3] {
    let s = v[1] + v[2];
    [v[2] / s, -v[0] * v[2] / (s * s), v[0] * v[1] / (s * s)]
}
fn vd_core(v: &[f64; 3]) -> Result<f64, Error> {
    split_core(v, "r_bottom")
}
fn cd_core(v: &[f64; 3]) -> Result<f64, Error> {
    split_core(v, "r_other")
}
const VD: [&str; 3] = ["v_in", "r_top", "r_bottom"];
const CD: [&str; 3] = ["i_in", "r_branch", "r_other"];
const DIV_L: [Limit; 3] = [FREE, NOT_NEGATIVE, NOT_NEGATIVE];

/// The output voltage (volt) of a divider: `v_in * r_bottom / (r_top + r_bottom)`.
///
/// Units: volt, ohm. Valid range: `v_in` finite; both resistances finite and not negative, not both 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::voltage_divider(10.0, 1000.0, 1000.0).unwrap(), 5.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#voltage_divider`.
/// <!-- bib:end -->
pub fn voltage_divider(v_in: f64, r_top: f64, r_bottom: f64) -> Result<f64, Error> {
    check_all(&[v_in, r_top, r_bottom], &VD, &DIV_L)?;
    vd_core(&[v_in, r_top, r_bottom])
}
forms!(
    voltage_divider_u,
    voltage_divider_propagate,
    vd_core,
    split_grad,
    3,
    [v_in, r_top, r_bottom],
    VD,
    DIV_L,
    "[`voltage_divider`] for measured inputs. Gradient: `b/S`, `-v b/S^2`, `v a/S^2` with `S = r_top + r_bottom`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, voltage_divider_u};\nlet r = voltage_divider_u(Measured::exact(10.0), Measured::exact(1000.0), Measured::exact(1000.0)).unwrap();\nassert_eq!(r.value, 5.0);\n```",
    "[`voltage_divider`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::voltage_divider_propagate(&[10.0, 1000.0, 1000.0], &[0.0; 3], None).unwrap();\nassert_eq!(p.gradient[0], 0.5);\n```"
);

/// The part `i_in * r_other / (r_branch + r_other)` (ampere) of a current that flows in the branch `r_branch`.
///
/// Units: ampere, ohm. Valid range: `i_in` finite; both resistances finite and not negative, not both 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::current_divider(3.0, 100.0, 200.0).unwrap(), 2.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#current_divider`.
/// <!-- bib:end -->
pub fn current_divider(i_in: f64, r_branch: f64, r_other: f64) -> Result<f64, Error> {
    check_all(&[i_in, r_branch, r_other], &CD, &DIV_L)?;
    cd_core(&[i_in, r_branch, r_other])
}
forms!(
    current_divider_u,
    current_divider_propagate,
    cd_core,
    split_grad,
    3,
    [i_in, r_branch, r_other],
    CD,
    DIV_L,
    "[`current_divider`] for measured inputs. The gradient is that of [`voltage_divider`].\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, current_divider_u};\nlet r = current_divider_u(Measured::exact(3.0), Measured::exact(100.0), Measured::exact(200.0)).unwrap();\nassert_eq!(r.value, 2.0);\n```",
    "[`current_divider`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::current_divider_propagate(&[3.0, 100.0, 200.0], &[0.0; 3], None).unwrap();\nassert!((p.gradient[0] - 2.0 / 3.0).abs() < 1e-15);\n```"
);

fn loaded_core(v: &[f64; 4]) -> Result<f64, Error> {
    let n = v[2] * v[3];
    result_ok(v[0] * n / (v[1] * (v[2] + v[3]) + n))
}
fn loaded_grad(v: &[f64; 4]) -> [f64; 4] {
    let (vin, rt, rb, rl) = (v[0], v[1], v[2], v[3]);
    let n = rb * rl;
    let d = rt * (rb + rl) + n;
    let d2 = d * d;
    [
        n / d,
        -vin * n * (rb + rl) / d2,
        vin * (rl * d - n * (rt + rl)) / d2,
        vin * (rb * d - n * (rt + rb)) / d2,
    ]
}
const LD: [&str; 4] = ["v_in", "r_top", "r_bottom", "r_load"];
const LD_L: [Limit; 4] = [FREE, NOT_NEGATIVE, POSITIVE, POSITIVE];

/// The output voltage (volt) of a divider with a load `r_load` across `r_bottom`.
///
/// Units: volt, ohm. Valid range: `v_in` finite; `r_top` finite and not negative; `r_bottom` and `r_load`
/// finite and above 0. The load in parallel with `r_bottom` replaces `r_bottom` in [`voltage_divider`].
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::voltage_divider_loaded(9.0, 1000.0, 1000.0, 1000.0).unwrap(), 3.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (10.3), section 10.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#voltage_divider_loaded`.
/// <!-- bib:end -->
pub fn voltage_divider_loaded(
    v_in: f64,
    r_top: f64,
    r_bottom: f64,
    r_load: f64,
) -> Result<f64, Error> {
    check_all(&[v_in, r_top, r_bottom, r_load], &LD, &LD_L)?;
    loaded_core(&[v_in, r_top, r_bottom, r_load])
}
forms!(
    voltage_divider_loaded_u,
    voltage_divider_loaded_propagate,
    loaded_core,
    loaded_grad,
    4,
    [v_in, r_top, r_bottom, r_load],
    LD,
    LD_L,
    "[`voltage_divider_loaded`] for measured inputs. The derivatives are those of `v b l / (a (b + l) + b l)`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, voltage_divider_loaded_u};\nlet m = Measured::exact;\nlet r = voltage_divider_loaded_u(m(9.0), m(1000.0), m(1000.0), m(1000.0)).unwrap();\nassert_eq!(r.value, 3.0);\n```",
    "[`voltage_divider_loaded`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::voltage_divider_loaded_propagate(&[9.0, 1000.0, 1000.0, 1000.0], &[0.0; 4], None).unwrap();\nassert!((p.gradient[0] - 1.0 / 3.0).abs() < 1e-15);\n```"
);

// ---- Wheatstone bridge ----------------------------------------------------------------------------------------

fn bridge_core(v: &[f64; 5]) -> Result<f64, Error> {
    result_ok(v[0] * (v[3] / (v[1] + v[3]) - v[4] / (v[2] + v[4])))
}
fn bridge_grad(v: &[f64; 5]) -> [f64; 5] {
    let (vin, r1, r2, r3, r4) = (v[0], v[1], v[2], v[3], v[4]);
    let (l, r) = ((r1 + r3) * (r1 + r3), (r2 + r4) * (r2 + r4));
    [
        r3 / (r1 + r3) - r4 / (r2 + r4),
        -vin * r3 / l,
        vin * r4 / r,
        vin * r1 / l,
        -vin * r2 / r,
    ]
}
const WV: [&str; 5] = ["v_in", "r1", "r2", "r3", "r4"];
const WV_L: [Limit; 5] = [FREE, POSITIVE, POSITIVE, POSITIVE, POSITIVE];

/// The output voltage (volt) of a Wheatstone bridge: `v_in * (r3 / (r1 + r3) - r4 / (r2 + r4))`.
///
/// The left arm has `r1` on top and `r3` below; the right arm has `r2` on top and `r4` below. The bridge is in
/// balance (output 0) when `r1 / r3 = r2 / r4`. Valid range: `v_in` finite; each resistance finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::wheatstone_voltage(10.0, 100.0, 100.0, 100.0, 100.0).unwrap(), 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#wheatstone_voltage`.
/// <!-- bib:end -->
pub fn wheatstone_voltage(v_in: f64, r1: f64, r2: f64, r3: f64, r4: f64) -> Result<f64, Error> {
    check_all(&[v_in, r1, r2, r3, r4], &WV, &WV_L)?;
    bridge_core(&[v_in, r1, r2, r3, r4])
}
forms!(
    wheatstone_voltage_u,
    wheatstone_voltage_propagate,
    bridge_core,
    bridge_grad,
    5,
    [v_in, r1, r2, r3, r4],
    WV,
    WV_L,
    "[`wheatstone_voltage`] for measured inputs.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, wheatstone_voltage_u};\nlet m = Measured::exact;\nlet r = wheatstone_voltage_u(m(10.0), m(100.0), m(100.0), m(100.0), m(100.0)).unwrap();\nassert_eq!(r.value, 0.0);\n```",
    "[`wheatstone_voltage`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::wheatstone_voltage_propagate(&[10.0, 100.0, 100.0, 100.0, 100.0], &[0.0; 5], None).unwrap();\nassert_eq!(p.gradient[0], 0.0);\n```"
);

fn unknown_core(v: &[f64; 3]) -> Result<f64, Error> {
    result_ok(v[1] * v[2] / v[0])
}
fn unknown_grad(v: &[f64; 3]) -> [f64; 3] {
    let x = v[1] * v[2] / v[0];
    [-x / v[0], x / v[1], x / v[2]]
}
const WU: [&str; 3] = ["r1", "r2", "r3"];
const WU_L: [Limit; 3] = [POSITIVE, POSITIVE, POSITIVE];

/// The unknown resistance `r4 = r2 * r3 / r1` (ohm) of a bridge in balance (same layout as [`wheatstone_voltage`]).
///
/// Valid range: each resistance finite and above 0; the result finite.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::wheatstone_unknown(100.0, 200.0, 300.0).unwrap(), 600.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.11), section 9.4. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#wheatstone_unknown`.
/// <!-- bib:end -->
pub fn wheatstone_unknown(r1: f64, r2: f64, r3: f64) -> Result<f64, Error> {
    check_all(&[r1, r2, r3], &WU, &WU_L)?;
    unknown_core(&[r1, r2, r3])
}
forms!(
    wheatstone_unknown_u,
    wheatstone_unknown_propagate,
    unknown_core,
    unknown_grad,
    3,
    [r1, r2, r3],
    WU,
    WU_L,
    "[`wheatstone_unknown`] for measured inputs. Gradient: `-x/r1`, `x/r2`, `x/r3`.\n\n# Errors\nAs the plain call, or a bad standard deviation.\n\n# Examples\n```\nuse ricemath_circuits::{Measured, wheatstone_unknown_u};\nlet m = Measured::exact;\nassert_eq!(wheatstone_unknown_u(m(100.0), m(200.0), m(300.0)).unwrap().value, 600.0);\n```",
    "[`wheatstone_unknown`] with standard deviations, an optional correlation matrix and the gradient.\n\n# Errors\nAs the `_u` form, and `BadCorrelation`.\n\n# Examples\n```\nlet p = ricemath_circuits::wheatstone_unknown_propagate(&[100.0, 200.0, 300.0], &[0.0; 3], None).unwrap();\nassert_eq!(p.gradient[0], -6.0);\n```"
);

// ---- Delta and wye --------------------------------------------------------------------------------------------

type Core3 = fn(&[f64; 3]) -> Result<[f64; 3], Error>;
type Jac3 = fn(&[f64; 3]) -> [[f64; 3]; 3];

fn multi(
    core: Core3,
    jac: Jac3,
    names: &[&'static str; 3],
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<PropagatedSet<3, 3>, UncertainError> {
    let limits = [POSITIVE; 3];
    propagate::check(std_devs, correlation, names)?;
    check_all(values, names, &limits)?;
    let out = core(values)?;
    let jacobian = jac(values);
    for row in &jacobian {
        all_finite(row)?;
    }
    let w = warning(values, std_devs, names, &limits);
    let mut outputs = [Uncertain {
        value: 0.0,
        std_dev: 0.0,
        warning: w,
    }; 3];
    for k in 0..3 {
        outputs[k].value = out[k];
        outputs[k].std_dev = propagate::std_dev(&jacobian[k], std_devs, correlation)?;
    }
    Ok(PropagatedSet { outputs, jacobian })
}

fn d2w_core(v: &[f64; 3]) -> Result<[f64; 3], Error> {
    let s = v[0] + v[1] + v[2];
    Ok([
        result_ok(v[0] * v[2] / s)?,
        result_ok(v[0] * v[1] / s)?,
        result_ok(v[1] * v[2] / s)?,
    ])
}
/// Inputs `[r_ab, r_bc, r_ca]`, outputs `[r_a, r_b, r_c]`.
fn d2w_jac(v: &[f64; 3]) -> [[f64; 3]; 3] {
    let (ab, bc, ca) = (v[0], v[1], v[2]);
    let s = ab + bc + ca;
    let s2 = s * s;
    [
        [ca * (bc + ca) / s2, -ab * ca / s2, ab * (ab + bc) / s2],
        [bc * (bc + ca) / s2, ab * (ab + ca) / s2, -ab * bc / s2],
        [-bc * ca / s2, ca * (ab + ca) / s2, bc * (ab + bc) / s2],
    ]
}
const D2W: [&str; 3] = ["r_ab", "r_bc", "r_ca"];

/// Delta to wye: the star resistances `[r_a, r_b, r_c]` (ohm) that replace the triangle `r_ab`, `r_bc`, `r_ca`.
///
/// `r_a = r_ab r_ca / S`, `r_b = r_ab r_bc / S`, `r_c = r_bc r_ca / S` with `S` the sum. Valid range: each
/// resistance finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::delta_to_wye(30.0, 30.0, 30.0).unwrap(), [10.0, 10.0, 10.0]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eqs. (10.2), (10.3), section 10.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#delta_to_wye`.
/// <!-- bib:end -->
pub fn delta_to_wye(r_ab: f64, r_bc: f64, r_ca: f64) -> Result<[f64; 3], Error> {
    check_all(&[r_ab, r_bc, r_ca], &D2W, &[POSITIVE; 3])?;
    d2w_core(&[r_ab, r_bc, r_ca])
}

/// [`delta_to_wye`] for measured inputs. The three results share the inputs, so they are correlated.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, delta_to_wye_u};
/// let m = Measured::exact;
/// assert_eq!(delta_to_wye_u(m(30.0), m(30.0), m(30.0)).unwrap()[0].value, 10.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `delta_to_wye`.
/// <!-- bib:end -->
pub fn delta_to_wye_u(
    r_ab: Measured<f64>,
    r_bc: Measured<f64>,
    r_ca: Measured<f64>,
) -> Result<[Uncertain<f64>; 3], UncertainError> {
    delta_to_wye_propagate(
        &[r_ab.value(), r_bc.value(), r_ca.value()],
        &[r_ab.std_dev(), r_bc.std_dev(), r_ca.std_dev()],
        None,
    )
    .map(|p| p.outputs)
}

/// [`delta_to_wye`] with standard deviations, an optional correlation matrix and the Jacobian.
///
/// # Errors
/// As the `_u` form, and `BadCorrelation`.
///
/// # Examples
/// ```
/// let p = ricemath_circuits::delta_to_wye_propagate(&[30.0; 3], &[0.0; 3], None).unwrap();
/// assert!((p.jacobian[0][0] - 2.0 / 9.0).abs() < 1e-15);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `delta_to_wye`.
/// <!-- bib:end -->
pub fn delta_to_wye_propagate(
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<PropagatedSet<3, 3>, UncertainError> {
    multi(d2w_core, d2w_jac, &D2W, values, std_devs, correlation)
}

fn w2d_core(v: &[f64; 3]) -> Result<[f64; 3], Error> {
    let p = v[0] * v[1] + v[1] * v[2] + v[2] * v[0];
    Ok([
        result_ok(p / v[2])?,
        result_ok(p / v[0])?,
        result_ok(p / v[1])?,
    ])
}
/// Inputs `[r_a, r_b, r_c]`, outputs `[r_ab, r_bc, r_ca]`.
fn w2d_jac(v: &[f64; 3]) -> [[f64; 3]; 3] {
    let (a, b, c) = (v[0], v[1], v[2]);
    [
        [(b + c) / c, (a + c) / c, -(a * b) / (c * c)],
        [-(b * c) / (a * a), (c + a) / a, (b + a) / a],
        [(c + b) / b, -(c * a) / (b * b), (a + b) / b],
    ]
}
const W2D: [&str; 3] = ["r_a", "r_b", "r_c"];

/// Wye to delta: the triangle resistances `[r_ab, r_bc, r_ca]` (ohm) that replace the star `r_a`, `r_b`, `r_c`.
///
/// `r_ab = P / r_c`, `r_bc = P / r_a`, `r_ca = P / r_b` with `P = r_a r_b + r_b r_c + r_c r_a`. Valid range: each
/// resistance finite and above 0.
///
/// # Errors
/// `Error::Invalid` naming the argument.
///
/// # Examples
/// ```
/// assert_eq!(ricemath_circuits::wye_to_delta(10.0, 10.0, 10.0).unwrap(), [30.0, 30.0, 30.0]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eqs. (10.2), (10.3), section 10.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/network.md#wye_to_delta`.
/// <!-- bib:end -->
pub fn wye_to_delta(r_a: f64, r_b: f64, r_c: f64) -> Result<[f64; 3], Error> {
    check_all(&[r_a, r_b, r_c], &W2D, &[POSITIVE; 3])?;
    w2d_core(&[r_a, r_b, r_c])
}

/// [`wye_to_delta`] for measured inputs. The three results share the inputs, so they are correlated.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, wye_to_delta_u};
/// let m = Measured::exact;
/// assert_eq!(wye_to_delta_u(m(10.0), m(10.0), m(10.0)).unwrap()[0].value, 30.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `wye_to_delta`.
/// <!-- bib:end -->
pub fn wye_to_delta_u(
    r_a: Measured<f64>,
    r_b: Measured<f64>,
    r_c: Measured<f64>,
) -> Result<[Uncertain<f64>; 3], UncertainError> {
    wye_to_delta_propagate(
        &[r_a.value(), r_b.value(), r_c.value()],
        &[r_a.std_dev(), r_b.std_dev(), r_c.std_dev()],
        None,
    )
    .map(|p| p.outputs)
}

/// [`wye_to_delta`] with standard deviations, an optional correlation matrix and the Jacobian.
///
/// # Errors
/// As the `_u` form, and `BadCorrelation`.
///
/// # Examples
/// ```
/// let p = ricemath_circuits::wye_to_delta_propagate(&[10.0; 3], &[0.0; 3], None).unwrap();
/// assert_eq!(p.jacobian[0][0], 2.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `wye_to_delta`.
/// <!-- bib:end -->
pub fn wye_to_delta_propagate(
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<PropagatedSet<3, 3>, UncertainError> {
    multi(w2d_core, w2d_jac, &W2D, values, std_devs, correlation)
}

#[rustfmt::skip]
#[path = "generated/network.rs"]
mod forms;
pub use forms::*;
