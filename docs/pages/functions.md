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

The `_u` and `_propagate` forms of the three step functions have a derivative of 0. Within two standard deviations of a
step the result is `Unavailable`. Each function has a tested example in its doc comment (`cargo test --doc`).
