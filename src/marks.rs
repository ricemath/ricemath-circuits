//! Number marks of resistors and capacitors (4R7, 472, 4702, 4K7).

use crate::Error;
use crate::color::scaled;

/// Reads a mark. `letters` maps a letter to the decimal exponent of its unit step. `min_len` is the shortest mark.
fn parse(
    text: &str,
    letters: &[(u8, i32)],
    min_len: usize,
    input: &'static str,
) -> Result<f64, Error> {
    let b = text.as_bytes();
    if b.len() < min_len || b.len() > 4 {
        return Err(Error::invalid(input, "has a wrong number of characters"));
    }
    let mut letter = None;
    for (i, &c) in b.iter().enumerate() {
        if c.is_ascii_digit() {
            continue;
        }
        let m = letters
            .iter()
            .find(|(l, _)| *l == c)
            .ok_or(Error::invalid(
                input,
                "has a character that is not a digit or a mark letter",
            ))?
            .1;
        if letter.is_some() {
            return Err(Error::invalid(input, "has more than one mark letter"));
        }
        letter = Some((i, m));
    }
    let number = |digits: &[u8]| {
        digits
            .iter()
            .fold(0_u32, |n, &d| n * 10 + u32::from(d - b'0'))
    };
    match letter {
        Some((i, m)) => {
            if b.len() == 1 {
                return Err(Error::invalid(input, "has no digit"));
            }
            let after = b.len() - i - 1;
            let mut digits = [0_u8; 4];
            let mut k = 0;
            let others = b.iter().enumerate().filter(|&(j, _)| j != i);
            for (slot, (_, &c)) in digits.iter_mut().zip(others) {
                *slot = c;
                k += 1;
            }
            Ok(scaled(
                number(digits.get(..k).unwrap_or_default()),
                m - i32::try_from(after).unwrap_or(0),
            ))
        }
        None => match b.split_last() {
            Some((&last, rest)) if b.len() >= 3 => Ok(scaled(number(rest), i32::from(last - b'0'))),
            _ => Ok(scaled(number(b), 0)),
        },
    }
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The resistance in ohm of a number mark.
///
/// Three or four digits: the last digit is the power of ten of the multiplier (`472` is 4700, `4702` is 47000).
/// A letter `R`, `K` or `M` is the decimal point and the unit (ohm, kilohm, megohm): `4R7` is 4.7, `4K7` is 4700.
///
/// Units: ohm. Valid range: 3 or 4 characters, digits and at most one of `R`, `K`, `M`; `000` is 0.
///
/// # Errors
/// `Error::Invalid` naming `text`.
///
/// # Examples
/// ```
/// use ricemath_circuits::resistor_from_mark;
/// assert_eq!(resistor_from_mark("472").unwrap(), 4700.0);
/// assert_eq!(resistor_from_mark("4R7").unwrap(), 4.7);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (unknown), MIL-PRF-39017G: Resistors, fixed, film, general specification (Table VI; 1.2.1.5.1), locator missing. Read: none. Role: formula.
/// - US Department of Defense (unknown), MIL-PRF-22684F: Resistors, fixed, film, general specification (Table B-II; 6.2.2.3), locator missing. Read: none. Role: formula.
/// - US Department of Defense (unknown), MIL-PRF-49462C: Resistors, chip, fixed, film, general specification (letters K and M), locator missing. Read: none. Role: formula.
///
/// Method: `docs/methods/marks.md#resistor_from_mark`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn resistor_from_mark(text: &str) -> Result<f64, Error> {
    parse(text, &[(b'R', 0), (b'K', 3), (b'M', 6)], 3, "text")
}

// Only a paid standard; closed by the owner's decision of 2026-12-25.
/// The capacitance in picofarad of a number mark.
///
/// One or two digits are picofarad. Three or four digits: the last digit is the power of ten of the multiplier
/// (`104` is 100000 pF). A letter is the decimal point and the unit: `p` or `R` picofarad, `n` nanofarad, `u`
/// microfarad (`4n7` is 4700 pF).
///
/// Units: picofarad. Valid range: 1 to 4 characters, digits and at most one of `p`, `R`, `n`, `u`.
///
/// # Errors
/// `Error::Invalid` naming `text`.
///
/// # Examples
/// ```
/// use ricemath_circuits::capacitor_from_mark;
/// assert_eq!(capacitor_from_mark("104").unwrap(), 100_000.0);
/// assert_eq!(capacitor_from_mark("4n7").unwrap(), 4700.0);
/// ```
///
/// <!-- bib:begin -->
/// # References
///
/// - US Department of Defense (unknown), MIL-PRF-20M: Capacitors, fixed, ceramic dielectric, general specification (1.2.1.3), locator missing. Read: none. Role: formula.
/// - IIT Kharagpur Virtual Labs (unknown), Familiarisation with capacitors, theory (letter as decimal point), locator missing. Read: none. Role: formula.
/// - NIST (unknown), SI prefixes, locator missing. Read: none. Role: formula.
///
/// Method: `docs/methods/marks.md#capacitor_from_mark`.
///
/// The sources are not complete yet; see docs/missing-citations.txt.
/// <!-- bib:end -->
pub fn capacitor_from_mark(text: &str) -> Result<f64, Error> {
    parse(
        text,
        &[(b'p', 0), (b'R', 0), (b'n', 3), (b'u', 6)],
        1,
        "text",
    )
}

#[rustfmt::skip]
#[path = "generated/marks.rs"]
mod forms;
pub use forms::*;
