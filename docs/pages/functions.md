# Functions

Each line: the plain call first, then the forms with uncertainty (`_u`, `_propagate`). Units of a value: any unit of the
part (ohm, farad, henry); valid values are 1e-12 to 1e15. This library has no settings record, so there is no `_with` form.

- `tolerance(value, percent)`: a part with a tolerance as a `Measured` number. Rule: uniform distribution, standard deviation `percent / 100 * |value| / sqrt(3)`. Errors: `value` or `percent` not finite, `percent` negative.
- `e_series_values(series)`: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.
- `nearest_e_series(value, series)`: the series value nearest by ratio. Forms: `nearest_e_series_u`, `nearest_e_series_propagate`. Errors: `value` out of range.
- `e_series_below(value, series)`: the largest series value at most `value`. Forms: `e_series_below_u`, `e_series_below_propagate`.
- `e_series_above(value, series)`: the smallest series value at least `value`. Forms: `e_series_above_u`, `e_series_above_propagate`.
- `is_e_series(value, series)`: true when `value` is a series value in some decade.
- `series_tolerance_percent(series)`: usual tolerance in percent (E3 40, E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; data in `spec/e_series.tsv`).
- `resistor_from_colors(bands)`: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in `spec/color_codes.tsv`. Errors: `bands`.
- `resistor_color_code(value, tolerance_percent, bands, out)`: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: `_u`, `_propagate` (a step function: derivative 0, `Unavailable` when the colours change within 2 standard deviations). Errors: `value`, `tolerance_percent`, `bands`, `out`. Not given: 6 bands (no temperature argument).
- `resistor_from_mark(text)`: ohm from `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`.
- `capacitor_from_mark(text)`: picofarad from `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`.
- `awg_diameter_mm(gauge)`, `awg_area_mm2(gauge)`: gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`.
- `awg_from_diameter_mm(diameter_mm)`: the fractional gauge. Forms: `_u`, `_propagate` (derivative -39 / (ln 92 * d)). Errors: `diameter_mm`.
- `wire_resistance(length_m, area_m2, resistivity_ohm_m)`: rho L / A, the resistivity is an argument. Forms: `_u`, `_propagate` (gradient R/L, -R/A, R/rho). Errors: each argument.

The `_u` and `_propagate` forms of the three step functions have a derivative of 0. Within two standard deviations of a
step the result is `Unavailable`. Each function has a tested example in its doc comment (`cargo test --doc`).
