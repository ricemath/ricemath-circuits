//! Ohm's law, series and parallel parts, dividers, the Wheatstone bridge and the delta and wye change.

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
type Limit = (f64, bool);
const FREE: Limit = (f64::NEG_INFINITY, false);
const POSITIVE: Limit = (0.0, true);
const NOT_NEGATIVE: Limit = (0.0, false);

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

fn check_all<const N: usize>(
    values: &[f64; N],
    names: &[&'static str; N],
    limits: &[Limit; N],
) -> Result<(), Error> {
    for i in 0..N {
        finite(names[i], values[i], limits[i])?;
    }
    Ok(())
}

fn result_ok(x: f64) -> Result<f64, Error> {
    if x.is_finite() {
        Ok(x)
    } else {
        Err(Error::invalid("result", "is not finite for these inputs"))
    }
}

fn warning<const N: usize>(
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

fn all_finite(g: &[f64]) -> Result<(), UncertainError> {
    if g.iter().all(|x| x.is_finite()) {
        Ok(())
    } else {
        Err(Error::invalid("result", "has a derivative that is not finite").into())
    }
}

/// One output with `N` inputs: the standard deviation, the gradient and the warning.
fn one<const N: usize>(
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
/// assert_eq!(ricemath_circuits::power_from_current(0.1, 100.0).unwrap(), 1.0);
/// ```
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

fn sum(values: &[f64]) -> Result<f64, Error> {
    result_ok(values.iter().sum())
}

fn reciprocal_sum(values: &[f64]) -> Result<f64, Error> {
    let total: f64 = values.iter().map(|x| 1.0 / x).sum();
    if total.is_finite() && total > 0.0 {
        result_ok(1.0 / total)
    } else {
        Err(Error::invalid("values", "give a result that is not finite"))
    }
}

/// Adds the squares of `weight * std_dev`. Independent inputs.
fn slice_u(
    values: &[Measured<f64>],
    limit: Limit,
    core: fn(&[f64]) -> Result<f64, Error>,
    weight: fn(f64, f64) -> f64,
) -> Result<Uncertain<f64>, UncertainError> {
    let mut variance = 0.0;
    let mut plain = [0.0_f64; 0].to_vec_free();
    let _ = &mut plain;
    let _ = (&mut variance, values, limit, core, weight);
    unreachable!()
}
