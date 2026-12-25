# Provenance

No external mathematics source was read for the identity function.
Before using a source, record its licence, use and citation here.
Every citation needs a source, locator and read value (`direct`, `via` or `none`).
Write `missing` for a locator that was not read.

## E series of standard values

- IEC 60063 (preferred number series for resistors and capacitors): source IEC 60063, locator missing, read none.
  Used for the names of the series and the usual tolerance of each (`spec/e_series.tsv`). The E24 table and the rule
  for E192 (10^(i/192) rounded to three digits, 9.19 as 9.20) come from the task text; the generator is `tools/oracle/e_series.py`.
- Uniform (rectangular) distribution, standard deviation a/sqrt(3): JCGM 100:2008 (GUM), locator missing, read none.

## Colour codes, number marks and wire gauges

- IEC 60062 (marking codes for resistors and capacitors): source IEC 60062, locator missing, read none. Used for the
  colours, digits, multipliers, tolerances and temperature coefficients in `spec/color_codes.tsv`. The tolerances and
  the digits come from the task text; the temperature coefficients (ppm/K) are the usual band values and must be
  checked against the standard when it is read.
- Number marks (4R7, 472, 4702, 4K7): the rule is in the task text; locator missing, read none.
- AWG diameter 0.127 mm * 92^((36 - n) / 39): from the task text; source ASTM B258, locator missing, read none.
- Resistance of a wire R = rho * L / A: textbook formula, no source read.
