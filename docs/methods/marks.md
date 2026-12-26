# Methods: number marks (src/marks.rs)

Both functions use one reader. The rules of the marks come from free sources (MIL-PRF-39017G, MIL-PRF-22684F, MIL-PRF-49462C for resistors; MIL-PRF-20M, IIT Kharagpur Virtual Labs and the NIST prefix page for capacitors) that were not read in this work; the
rules below are what the code does, and the functions are in the gap list with the reason "source not read".

## resistor_from_mark

Calculates the resistance (ohm) of a mark of 3 or 4 characters.
Steps: a mark with no letter: the digits before the last one are the number `n`, the last digit is the exponent `k`, result `n * 10^k` (`472` is 4700, `4702` is 47000, `000` is 0).
A mark with one letter of `R`, `K`, `M`: the letter is the decimal point and the unit step 10^0, 10^3, 10^6; the digits before it count as the integer part, so the exponent is the step minus the number of digits after the letter (`4R7` is 4.7, `4K7` is 4700).
An error names `text` for a wrong length, a character that is not a digit or letter, or two letters. The value is made by `scaled` (one rounding).
Source: MIL-PRF-39017G 1.2.1.5.1, MIL-PRF-22684F 6.2.2.3, MIL-PRF-49462C (letters K and M); not read in this work.

## capacitor_from_mark

Calculates the capacitance (picofarad) of a mark of 1 to 4 characters.
Steps: 1 or 2 digits are picofarad; 3 or 4 digits: the last digit is the exponent (`104` is 100000 pF); a letter `p` or `R` (step 10^0), `n` (10^3) or `u` (10^6) is the decimal point and the unit (`4n7` is 4700 pF). Errors are as for `resistor_from_mark`.
Source: MIL-PRF-20M 1.2.1.3; IIT Kharagpur Virtual Labs; NIST SI prefixes; not read in this work.
