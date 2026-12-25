# Methods: resistor colour code (src/color.rs)

The colour data (digit, multiplier, tolerance, temperature coefficient of each colour) is in `spec/color_codes.tsv`.
Its sources are free works (MIL-STD-1285D change 3 Table II, MIL-PRF-22684F Table B-II, Colorado State University ECE103, Ohio State University); they were not read in this work (see PROVENANCE.md), so the two functions that
use the table have a gap.

## Color::digit

Definition: `digit` gives the digit 0 to 9 of the colours black, brown, red, orange, yellow, green, blue, violet, grey
and white (in this order), and `None` for every other colour.

## Color::from_digit

Definition: `from_digit` is the inverse of `Color::digit`: 0 to 9 give black to white in the order above; any other
number gives `None`.

## resistor_from_colors

Calculates the value (ohm), the tolerance (percent) and the temperature coefficient (ppm/K) of a resistor from its bands.
Steps: the band count decides the layout: 3 or 4 bands have 2 digit bands, 5 or 6 bands have 3 (other counts: error
`bands`). The digit bands must be black to white and form the number `n` (first digit most significant). The next
band is the multiplier (a digit colour, gold or silver) with exponent `e`; the value is `n * 10^e`. The next band, if
present, is the tolerance, otherwise the tolerance is 20 percent. The sixth band, if present, is the temperature
coefficient: brown 100, red 50, orange 15 or yellow 25 ppm/K. Black, green, blue, violet and grey as sixth band give `Error::NoValue`: no free source gives their value, so the library does not give it. Any other colour, or a band of the wrong kind elsewhere, gives the error `bands`.
Source: MIL-STD-1285D change 3 Table II; Colorado State University ECE103 (not read in this work; locator missing).

## resistor_color_code

Calculates the bands (3, 4 or 5) of a value (ohm) and a tolerance (percent); reading them with `resistor_from_colors`
gives the value back.
Steps: `bands` must be 3, 4 or 5 (error `bands`) and `out` must hold that many colours (error `out`); `value` must be
finite and from 0.1 to 1e12. The tolerance must be exactly one of 0.1, 0.25, 0.5, 1, 2, 5, 10 or 20 (gold, silver and
none are also tried first; error `tolerance_percent`), and a 3-band code needs 20. The number of digits is 2 (3 or 4
bands) or 3 (5 bands). For each exponent from -2 to 9 in order the code rounds `value / 10^exponent` to a whole number
`d`; if `d` has the right number of digits and `d * 10^exponent` is bit for bit the value, the digits and the
multiplier colour (gold for -1, silver for -2, else the digit colour of the exponent) are written to `out`, followed by
the tolerance colour when there are 4 or 5 bands. If no exponent fits, the error names `value`.
Source: MIL-STD-1285D change 3 Table II; Colorado State University ECE103 (not read in this work; locator missing).
