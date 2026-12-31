//! Wire gauges (AWG) and the resistance of a wire.

use crate::propagate;
use crate::{Error, Measured, Propagated, Uncertain, UncertainError, Warning, WarningKind};
use core::f64::consts::PI;

const MIN_GAUGE: i32 = -3;
const MAX_GAUGE: i32 = 60;

fn check_gauge(gauge: i32) -> Result<(), Error> {
    if (MIN_GAUGE..=MAX_GAUGE).contains(&gauge) {
        Ok(())
    } else {
        Err(Error::invalid(
            "gauge",
            "must be from -3 (4/0) to 60; 1/0 is 0, 2/0 is -1, 3/0 is -2",
        ))
    }
}

fn diameter(n: f64) -> f64 {
    127.0 / 1000.0 * libm::pow(92.0, (36.0 - n) / 39.0)
}

/// The diameter in millimetre of an AWG gauge: 0.127 mm * 92^((36 - n) / 39).
///
/// The gauge is an integer; 1/0 is 0, 2/0 is -1, 3/0 is -2 and 4/0 is -3. Units: mm. Valid range: -3 to 60.
///
/// # Errors
/// `Error::Invalid` naming `gauge`.
///
/// # Examples
/// ```
/// use ricemath_circuits::awg_diameter_mm;
/// assert_eq!(awg_diameter_mm(36).unwrap(), 0.127);
/// assert!((awg_diameter_mm(-3).unwrap() - 11.684).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - National Bureau of Standards (1966), Copper Wire Tables, Handbook 100, section 2.2. Read: direct. Role: constants.
///
/// Method: `docs/methods/wire.md#awg_diameter_mm`.
/// <!-- bib:end -->
pub fn awg_diameter_mm(gauge: i32) -> Result<f64, Error> {
    check_gauge(gauge)?;
    Ok(diameter(f64::from(gauge)))
}

/// The cross-section area in square millimetre of an AWG gauge: pi/4 times the diameter squared.
///
/// Units: mm^2. Valid range: -3 to 60.
///
/// # Errors
/// `Error::Invalid` naming `gauge`.
///
/// # Examples
/// ```
/// use ricemath_circuits::awg_area_mm2;
/// assert!((awg_area_mm2(10).unwrap() - 5.26).abs() < 0.01);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - National Bureau of Standards (1966), Copper Wire Tables, Handbook 100, section 2.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/wire.md#awg_area_mm2`.
/// <!-- bib:end -->
pub fn awg_area_mm2(gauge: i32) -> Result<f64, Error> {
    let d = awg_diameter_mm(gauge)?;
    Ok(PI / 4.0 * d * d)
}

fn d_range() -> (f64, f64) {
    (
        diameter(f64::from(MAX_GAUGE)),
        diameter(f64::from(MIN_GAUGE)),
    )
}

fn gauge_of(d: f64) -> f64 {
    36.0 - 39.0 * libm::log(d / (127.0 / 1000.0)) / libm::log(92.0)
}

/// The (fractional) AWG gauge of a wire diameter in millimetre. The inverse of [`awg_diameter_mm`].
///
/// Units: mm in, gauge number out. Valid range: `diameter_mm` finite, from the diameter of gauge 60 to that of -3.
///
/// # Errors
/// `Error::Invalid` naming `diameter_mm`.
///
/// # Examples
/// ```
/// use ricemath_circuits::awg_from_diameter_mm;
/// assert!((awg_from_diameter_mm(0.127).unwrap() - 36.0).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - National Bureau of Standards (1966), Copper Wire Tables, Handbook 100, section 2.2. Read: direct. Role: see-also.
///
/// Method: `docs/methods/wire.md#awg_from_diameter_mm`.
/// <!-- bib:end -->
pub fn awg_from_diameter_mm(diameter_mm: f64) -> Result<f64, Error> {
    if !diameter_mm.is_finite() {
        return Err(Error::invalid("diameter_mm", "must be finite"));
    }
    let (lo, hi) = d_range();
    if !(lo..=hi).contains(&diameter_mm) {
        return Err(Error::invalid(
            "diameter_mm",
            "must be from the diameter of gauge 60 to that of gauge -3 (4/0)",
        ));
    }
    Ok(gauge_of(diameter_mm))
}

fn near(
    value: f64,
    sd: f64,
    lo: f64,
    hi: f64,
    open_low: bool,
    input: &'static str,
) -> Option<Warning> {
    let (a, b) = (value - 2.0 * sd, value + 2.0 * sd);
    let out = if open_low { a <= lo } else { a < lo } || b > hi;
    out.then_some(Warning {
        kind: WarningKind::NearLimit,
        input,
    })
}

/// [`awg_from_diameter_mm`] for a measured diameter. The derivative is -39 / (ln 92 * d).
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, awg_from_diameter_mm_u};
/// let r = awg_from_diameter_mm_u(Measured::exact(0.127)).unwrap();
/// assert_eq!(r.std_dev, 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `awg_from_diameter_mm`.
/// <!-- bib:end -->
pub fn awg_from_diameter_mm_u(
    diameter_mm: Measured<f64>,
) -> Result<Uncertain<f64>, UncertainError> {
    awg_from_diameter_mm_propagate(&[diameter_mm.value()], &[diameter_mm.std_dev()], None)
        .map(|p| p.output)
}

/// [`awg_from_diameter_mm`] with a standard deviation, a correlation matrix (1 by 1) and the gradient.
///
/// # Errors
/// As [`awg_from_diameter_mm_u`], and `BadCorrelation`.
///
/// # Examples
/// ```
/// use ricemath_circuits::awg_from_diameter_mm_propagate;
/// let p = awg_from_diameter_mm_propagate(&[0.127], &[0.001], None).unwrap();
/// assert!(p.gradient[0] < 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `awg_from_diameter_mm`.
/// <!-- bib:end -->
pub fn awg_from_diameter_mm_propagate(
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
) -> Result<Propagated<f64, 1>, UncertainError> {
    propagate::check(std_devs, correlation, &["diameter_mm"])?;
    let value = awg_from_diameter_mm(values[0])?;
    let gradient = [-39.0 / (libm::log(92.0) * values[0])];
    let std_dev = propagate::std_dev(&gradient, std_devs, correlation)?;
    let (lo, hi) = d_range();
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev,
            warning: near(values[0], std_devs[0], lo, hi, false, "diameter_mm"),
        },
        gradient,
    })
}

/// The resistance in ohm of a wire: `resistivity_ohm_m * length_m / area_m2`.
///
/// The library has no resistivity value: the caller gives it. Units: m, m^2, ohm m. Valid range: `length_m` finite
/// and not negative, `area_m2` finite and above 0, `resistivity_ohm_m` finite and not negative.
///
/// # Errors
/// `Error::Invalid` naming the argument, or `length_m` when the result is not finite.
///
/// # Examples
/// ```
/// use ricemath_circuits::wire_resistance;
/// let r = wire_resistance(100.0, 1e-6, 1.7e-8).unwrap();
/// assert!((r - 1.7).abs() < 1e-12);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - Ling et al. (2016), University Physics Volume 2, eq. (9.9), section 9.3. Read: direct. Role: formula.
///
/// Method: `docs/methods/wire.md#wire_resistance`.
/// <!-- bib:end -->
pub fn wire_resistance(length_m: f64, area_m2: f64, resistivity_ohm_m: f64) -> Result<f64, Error> {
    if !length_m.is_finite() || length_m < 0.0 {
        return Err(Error::invalid(
            "length_m",
            "must be finite and not negative",
        ));
    }
    if !area_m2.is_finite() || area_m2 <= 0.0 {
        return Err(Error::invalid("area_m2", "must be finite and above 0"));
    }
    if !resistivity_ohm_m.is_finite() || resistivity_ohm_m < 0.0 {
        return Err(Error::invalid(
            "resistivity_ohm_m",
            "must be finite and not negative",
        ));
    }
    let r = resistivity_ohm_m * length_m / area_m2;
    if r.is_finite() {
        Ok(r)
    } else {
        Err(Error::invalid(
            "length_m",
            "gives a resistance that is not finite",
        ))
    }
}

/// [`wire_resistance`] for measured inputs.
///
/// # Errors
/// As the plain call, or a bad standard deviation.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Measured, wire_resistance_u};
/// let e = Measured::exact;
/// let r = wire_resistance_u(e(100.0), e(1e-6), e(1.7e-8)).unwrap();
/// assert_eq!(r.std_dev, 0.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `wire_resistance`.
/// <!-- bib:end -->
pub fn wire_resistance_u(
    length_m: Measured<f64>,
    area_m2: Measured<f64>,
    resistivity_ohm_m: Measured<f64>,
) -> Result<Uncertain<f64>, UncertainError> {
    wire_resistance_propagate(
        &[length_m.value(), area_m2.value(), resistivity_ohm_m.value()],
        &[
            length_m.std_dev(),
            area_m2.std_dev(),
            resistivity_ohm_m.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

/// [`wire_resistance`] with standard deviations, a correlation matrix and the gradient (R/L, -R/A, R/rho).
///
/// # Errors
/// As [`wire_resistance_u`], and `BadCorrelation`.
///
/// # Examples
/// ```
/// use ricemath_circuits::wire_resistance_propagate;
/// let p = wire_resistance_propagate(&[2.0, 4.0, 8.0], &[0.0; 3], None).unwrap();
/// assert_eq!(p.output.value, 4.0);
/// assert_eq!(p.gradient, [2.0, -1.0, 0.5]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `wire_resistance`.
/// <!-- bib:end -->
pub fn wire_resistance_propagate(
    values: &[f64; 3],
    std_devs: &[f64; 3],
    correlation: Option<&[[f64; 3]; 3]>,
) -> Result<Propagated<f64, 3>, UncertainError> {
    propagate::check(
        std_devs,
        correlation,
        &["length_m", "area_m2", "resistivity_ohm_m"],
    )?;
    let value = wire_resistance(values[0], values[1], values[2])?;
    let gradient = [
        values[2] / values[1],
        -value / values[1],
        values[0] / values[1],
    ];
    let std_dev = propagate::std_dev(&gradient, std_devs, correlation)?;
    let warning = near(
        values[0],
        std_devs[0],
        0.0,
        f64::INFINITY,
        false,
        "length_m",
    )
    .or_else(|| near(values[1], std_devs[1], 0.0, f64::INFINITY, true, "area_m2"))
    .or_else(|| {
        near(
            values[2],
            std_devs[2],
            0.0,
            f64::INFINITY,
            false,
            "resistivity_ohm_m",
        )
    });
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev,
            warning,
        },
        gradient,
    })
}

#[rustfmt::skip]
#[path = "generated/wire.rs"]
mod forms;
pub use forms::*;
