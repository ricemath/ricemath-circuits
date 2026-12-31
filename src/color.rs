//! Resistor colour codes (the data is in `spec/color_codes.tsv`).

use crate::{
    Error, Measured, Propagated, Unavailable, Uncertain, UncertainError, Warning, WarningKind,
};

/// A colour band of a resistor.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Color {
    /// Digit 0.
    Black,
    /// Digit 1.
    Brown,
    /// Digit 2.
    Red,
    /// Digit 3.
    Orange,
    /// Digit 4.
    Yellow,
    /// Digit 5.
    Green,
    /// Digit 6.
    Blue,
    /// Digit 7.
    Violet,
    /// Digit 8.
    Grey,
    /// Digit 9.
    White,
    /// Multiplier 0.1, tolerance 5 percent.
    Gold,
    /// Multiplier 0.01, tolerance 10 percent.
    Silver,
    /// No band: tolerance 20 percent.
    None,
}

const DIGITS: [Color; 10] = [
    Color::Black,
    Color::Brown,
    Color::Red,
    Color::Orange,
    Color::Yellow,
    Color::Green,
    Color::Blue,
    Color::Violet,
    Color::Grey,
    Color::White,
];

impl Color {
    /// The digit 0 to 9 of a colour, or `None` for gold, silver and no band.
    ///
    /// # Examples
    /// ```
    /// use ricemath_circuits::Color;
    /// assert_eq!(Color::Violet.digit(), Some(7));
    /// assert_eq!(Color::Gold.digit(), None);
    /// ```
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/color.md#colordigit`.
    /// <!-- bib:end -->
    #[must_use]
    pub fn digit(self) -> Option<u8> {
        DIGITS
            .iter()
            .zip(0_u8..)
            .find_map(|(&c, i)| (c == self).then_some(i))
    }

    /// The colour of a digit 0 to 9.
    ///
    /// # Examples
    /// ```
    /// use ricemath_circuits::Color;
    /// assert_eq!(Color::from_digit(2), Some(Color::Red));
    /// assert_eq!(Color::from_digit(10), None);
    /// ```
    ///
    /// <!-- bib:begin -->
    /// # References
    ///
    /// Method: `docs/methods/color.md#colorfrom_digit`.
    /// <!-- bib:end -->
    #[must_use]
    pub fn from_digit(digit: u8) -> Option<Self> {
        DIGITS.get(usize::from(digit)).copied()
    }

    /// The tolerance of the colour in percent, when the colour can be a tolerance band.
    fn tolerance_percent(self) -> Option<f64> {
        match self {
            Self::Brown => Some(1.0),
            Self::Red => Some(2.0),
            Self::Green => Some(0.5),
            Self::Blue => Some(0.25),
            Self::Violet => Some(1.0 / 10.0),
            Self::Gold => Some(5.0),
            Self::Silver => Some(10.0),
            Self::None => Some(20.0),
            _ => None,
        }
    }

    /// The temperature coefficient of the colour in ppm per kelvin (sixth band).
    fn temp_coeff_ppm(self) -> Option<f64> {
        match self {
            Self::Brown => Some(100.0),
            Self::Red => Some(50.0),
            Self::Orange => Some(15.0),
            Self::Yellow => Some(25.0),
            _ => None,
        }
    }

    /// The exponent of the multiplier of the colour.
    fn multiplier_exp(self) -> Option<i32> {
        match self {
            Self::Gold => Some(-1),
            Self::Silver => Some(-2),
            _ => self.digit().map(i32::from),
        }
    }
}

/// The value read from the bands of a resistor.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct ResistorColors {
    /// The resistance in ohm.
    pub value: f64,
    /// The tolerance in percent.
    pub tolerance_percent: f64,
    /// The temperature coefficient in ppm per kelvin; only a 6 band resistor has one.
    pub temp_coeff_ppm: Option<f64>,
}

pub(crate) fn pow10(k: u32) -> f64 {
    let mut x = 1.0;
    for _ in 0..k {
        x *= 10.0;
    }
    x
}

/// `n * 10^exp` with one rounding.
pub(crate) fn scaled(n: u32, exp: i32) -> f64 {
    if exp >= 0 {
        f64::from(n) * pow10(exp.unsigned_abs())
    } else {
        f64::from(n) / pow10(exp.unsigned_abs())
    }
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The resistance, tolerance and temperature coefficient of a resistor from its bands.
///
/// With 3 bands: two digits and a multiplier (tolerance 20 percent). With 4: two digits, a multiplier and a
/// tolerance. With 5: three digits, a multiplier and a tolerance. With 6: as 5, and a temperature coefficient.
///
/// Units: ohm, percent, ppm per kelvin. Valid range: 3 to 6 bands of the allowed colours for each place.
///
/// # Errors
/// `Error::Invalid` naming `bands` for a wrong count or a colour that does not fit its place.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Color::*, resistor_from_colors};
/// let r = resistor_from_colors(&[Yellow, Violet, Red, Gold]).unwrap();
/// assert_eq!((r.value, r.tolerance_percent), (4700.0, 5.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2019), MIL-STD-1285D change 3: Marking of electrical and electronic parts (Table II), locator missing. Read: none. Role: constants.
/// - Colorado State University (unknown), Standard Resistor color code, ECE103, locator missing. Read: none. Role: constants.
/// - Ohio State University (unknown), Resistor colour code sheet, locator missing. Read: none. Role: constants.
///
/// Method: `docs/methods/color.md#resistor_from_colors`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn resistor_from_colors(bands: &[Color]) -> Result<ResistorColors, Error> {
    let n_digits = match bands.len() {
        3 | 4 => 2,
        5 | 6 => 3,
        _ => return Err(Error::invalid("bands", "must have 3, 4, 5 or 6 colours")),
    };
    let mut n = 0_u32;
    let mut remaining = bands.iter();
    for &c in remaining.by_ref().take(n_digits) {
        let d = c.digit().ok_or(Error::invalid(
            "bands",
            "has a digit band that is not black to white",
        ))?;
        n = n * 10 + u32::from(d);
    }
    let exp = remaining
        .next()
        .and_then(|c| c.multiplier_exp())
        .ok_or(Error::invalid(
            "bands",
            "has a multiplier band that is not a digit colour, gold or silver",
        ))?;
    let tolerance_percent = match bands.get(n_digits + 1) {
        None => 20.0,
        Some(c) => c.tolerance_percent().ok_or(Error::invalid(
            "bands",
            "has a tolerance band that is not a tolerance colour",
        ))?,
    };
    let temp_coeff_ppm = match bands.get(n_digits + 2) {
        None => None,
        Some(c) => Some(match c.temp_coeff_ppm() {
            Some(t) => t,
            // Owner decision of 2026-12-25: no free source gives this value, so the library does not give it.
            // Do not add it from memory or from a paid standard. It can come back only with a free source that
            // was read.
            None if matches!(
                c,
                Color::Black | Color::Green | Color::Blue | Color::Violet | Color::Grey
            ) =>
            {
                return Err(Error::NoValue { input: "bands" });
            }
            None => {
                return Err(Error::invalid(
                    "bands",
                    "has a temperature band that is not a temperature colour",
                ));
            }
        }),
    };
    Ok(ResistorColors {
        value: scaled(n, exp),
        tolerance_percent,
        temp_coeff_ppm,
    })
}

const MIN_VALUE: f64 = 1.0 / 10.0;
const MAX_VALUE: f64 = 1e12;

const TOLERANCE_COLORS: [Color; 5] = [
    Color::Brown,
    Color::Red,
    Color::Green,
    Color::Blue,
    Color::Violet,
];

const BAND_COLORS: [Color; 3] = [Color::Gold, Color::Silver, Color::None];

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The bands of a resistor of `value` ohm with a tolerance, written into `out`.
///
/// `bands` is 3 (value, tolerance 20 percent only), 4 or 5. The value must be exactly digits times a multiplier:
/// two digits for 3 or 4 bands, three digits for 5 bands, so that reading the bands gives the same value back.
///
/// Units: ohm, percent. Valid range: `value` from 0.1 ohm to 1e12 ohm (finite); `tolerance_percent` one of 0.1,
/// 0.25, 0.5, 1, 2, 5, 10, 20; `out` holds at least `bands` colours.
///
/// # Errors
/// `Error::Invalid` naming `value`, `tolerance_percent`, `bands` or `out`.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Color, resistor_color_code};
/// let mut out = [Color::None; 4];
/// resistor_color_code(4700.0, 5.0, 4, &mut out).unwrap();
/// assert_eq!(out, [Color::Yellow, Color::Violet, Color::Red, Color::Gold]);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (2019), MIL-STD-1285D change 3: Marking of electrical and electronic parts (Table II), locator missing. Read: none. Role: constants.
/// - Colorado State University (unknown), Standard Resistor color code, ECE103, locator missing. Read: none. Role: constants.
/// - Ohio State University (unknown), Resistor colour code sheet, locator missing. Read: none. Role: constants.
///
/// Method: `docs/methods/color.md#resistor_color_code`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn resistor_color_code(
    value: f64,
    tolerance_percent: f64,
    bands: usize,
    out: &mut [Color],
) -> Result<(), Error> {
    let n_digits = match bands {
        3 | 4 => 2_usize,
        5 => 3,
        _ => return Err(Error::invalid("bands", "must be 3, 4 or 5")),
    };
    if out.len() < bands {
        return Err(Error::invalid("out", "must hold at least `bands` colours"));
    }
    if !value.is_finite() {
        return Err(Error::invalid("value", "must be finite"));
    }
    if !(MIN_VALUE..=MAX_VALUE).contains(&value) {
        return Err(Error::invalid("value", "must be from 0.1 to 1e12"));
    }
    let tol = BAND_COLORS
        .iter()
        .chain(TOLERANCE_COLORS.iter())
        .find(|c| {
            c.tolerance_percent()
                .is_some_and(|t| t.to_bits() == tolerance_percent.to_bits())
        })
        .copied()
        .ok_or(Error::invalid(
            "tolerance_percent",
            "must be 0.1, 0.25, 0.5, 1, 2, 5, 10 or 20",
        ))?;
    if bands == 3 && tol != Color::None {
        return Err(Error::invalid(
            "tolerance_percent",
            "must be 20 for 3 bands",
        ));
    }
    let low = if n_digits == 2 { 10_u32 } else { 100 };
    let high = low * 10;
    for exp in -2_i32..=9 {
        let d = libm::round(if exp >= 0 {
            value / pow10(exp.unsigned_abs())
        } else {
            value * pow10(exp.unsigned_abs())
        });
        if d < f64::from(low) || d >= f64::from(high) {
            continue;
        }
        let Some(digits) =
            (low..high).find(|&candidate| f64::from(candidate).to_bits() == d.to_bits())
        else {
            continue;
        };
        if scaled(digits, exp).to_bits() != value.to_bits() {
            continue;
        }
        let mut rest = digits;
        for band in out.iter_mut().take(n_digits).rev() {
            *band = Color::from_digit(u8::try_from(rest % 10).unwrap_or(0)).unwrap_or(Color::Black);
            rest /= 10;
        }
        let multiplier = match exp {
            -1 => Color::Gold,
            -2 => Color::Silver,
            e => Color::from_digit(u8::try_from(e).unwrap_or(0)).unwrap_or(Color::Black),
        };
        if let Some(band) = out.get_mut(n_digits) {
            *band = multiplier;
        }
        if bands > 3 {
            if let Some(band) = out.get_mut(n_digits + 1) {
                *band = tol;
            }
        }
        return Ok(());
    }
    Err(Error::invalid(
        "value",
        "is not exactly digits times a multiplier for this number of bands",
    ))
}

type Plain = fn(f64, f64, usize, &mut [Color]) -> Result<(), Error>;

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// `resistor_color_code` for a measured value. The colours are a step function: no standard deviation is given
/// when the value, within 2 standard deviations, gives other colours.
///
/// # Errors
/// As the plain call, a bad standard deviation, or `Unavailable` when the colours change within 2 standard deviations.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Color, Measured, resistor_color_code_u};
/// let mut out = [Color::None; 4];
/// let r = resistor_color_code_u(Measured::exact(4700.0), 5.0, 4, &mut out).unwrap();
/// assert_eq!((r.value, r.std_dev), (4700.0, 0.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `resistor_color_code`.
/// <!-- bib:end -->
pub fn resistor_color_code_u(
    value: Measured<f64>,
    tolerance_percent: f64,
    bands: usize,
    out: &mut [Color],
) -> Result<Uncertain<f64>, UncertainError> {
    let p = step(
        resistor_color_code,
        value.value(),
        value.std_dev(),
        tolerance_percent,
        bands,
        out,
    )?;
    Ok(p.output)
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// `resistor_color_code` with a standard deviation, a correlation matrix (1 by 1) and the gradient (always 0).
///
/// # Errors
/// As [`resistor_color_code_u`], and `BadCorrelation` when the diagonal is not 1.
///
/// # Examples
/// ```
/// use ricemath_circuits::{Color, resistor_color_code_propagate};
/// let mut out = [Color::None; 4];
/// let p = resistor_color_code_propagate(&[4700.0], &[0.0], None, 5.0, 4, &mut out).unwrap();
/// assert_eq!((p.output.value, p.gradient[0]), (4700.0, 0.0));
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// Same method and sources as `resistor_color_code`.
/// <!-- bib:end -->
pub fn resistor_color_code_propagate(
    values: &[f64; 1],
    std_devs: &[f64; 1],
    correlation: Option<&[[f64; 1]; 1]>,
    tolerance_percent: f64,
    bands: usize,
    out: &mut [Color],
) -> Result<Propagated<f64, 1>, UncertainError> {
    crate::propagate::check(std_devs, correlation, &["value"])?;
    let [value] = *values;
    let [std_dev] = *std_devs;
    step(
        resistor_color_code,
        value,
        std_dev,
        tolerance_percent,
        bands,
        out,
    )
}

fn step(
    plain: Plain,
    value: f64,
    sd: f64,
    tolerance_percent: f64,
    bands: usize,
    out: &mut [Color],
) -> Result<Propagated<f64, 1>, UncertainError> {
    if !(sd.is_finite() && sd >= 0.0) {
        return Err(UncertainError::BadStdDev { input: "value" });
    }
    plain(value, tolerance_percent, bands, out)?;
    let mut warning = None;
    if sd > 0.0 {
        let (lo, hi) = (value - 2.0 * sd, value + 2.0 * sd);
        if lo < MIN_VALUE || hi > MAX_VALUE {
            warning = Some(Warning {
                kind: WarningKind::NearLimit,
                input: "value",
            });
        }
        let mut a = [Color::None; 6];
        let mut b = [Color::None; 6];
        let ok_lo = plain(lo.max(MIN_VALUE), tolerance_percent, bands, &mut a).is_ok();
        let ok_hi = plain(hi.min(MAX_VALUE), tolerance_percent, bands, &mut b).is_ok();
        if !(ok_lo && ok_hi && a == b) {
            return Err(UncertainError::Unavailable(Unavailable {
                reason: "value is within 2 standard deviations of a change of the colours",
            }));
        }
    }
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev: 0.0,
            warning,
        },
        gradient: [0.0],
    })
}

#[rustfmt::skip]
#[path = "generated/color.rs"]
mod forms;
pub use forms::*;
