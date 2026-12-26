# Methods: E series (src/series.rs)

The series digits come from the free sources `mil10509j` (E192, E96) and `milprf39017g` (E96, E24, E12), listed in PROVENANCE.md (read none in this work). The digits are data in `spec/e_series.tsv`, made by
`tools/oracle/e_series.py`; the code does not compute them. So these functions are in the gap list with the reason "standard not read".
A digit list is the mantissa times 100 (`470` is 4.7). Valid values are 1e-12 to 1e15; `scale(d, exp)` is `d / 100 * 10^exp` with one rounding.
The `_u` and `_propagate` forms use one step routine and have no section of their own: they call the plain function, then check the plain function at
`value - 2 sd` and `value + 2 sd`; they always give a standard deviation of 0 and gradient 0, a `NearLimit` warning when an end leaves the range
or the two results differ by at most `sd / 100`, and an `Unavailable` error when the two results differ by more.

## e_series_values

Returns the digit list of a series (a static table), from 100 up: E3 3, E6 6, E12 12, E24 24, E48 48, E96 96, E192 192 values. No range, no error.
Source: MIL-R-10509J and MIL-PRF-39017G (not read in this work; locator missing).

## e_series_below

Calculates the largest value of the series that is at most `value`.
Steps: check `value` finite from 1e-12 to 1e15 (error names `value`); find the decade, the largest exponent whose first value is at most `value`;
scan the digits of that decade and keep the last one that is at most `value`.
Definition: the values of a series are `d x 10^k` for the digit list `d` of `e_series_values` (sorted, from 100 to the last digit, scaled by 1/100) and whole `k`. `e_series_below(v)` is the largest of these values with `d x 10^k <= v`. In the decade `k` of `v` the first digit is at most `v`, so the scan always finds one value and a value equal to a member returns that member. Edge cases: `v` NaN, infinite, below 1e-12 or above 1e15 gives `Error::Invalid` naming `value`.

## e_series_above

Calculates the smallest value of the series that is at least `value`.
Steps: the same check and decade; return the first digit of the decade that is at least `value`; if none, the first value of the next decade (`scale(100, exp + 1)`).
Definition: the values of a series are `d x 10^k` for the sorted digit list `d` and whole `k`. `e_series_above(v)` is the smallest of these values with `d x 10^k >= v`. The scan takes the first digit of the decade of `v` that is at least `v`; when `v` is above the last digit of its decade, the next decade starts with the first digit, so the result is `scale(100, k + 1)`. A value equal to a member returns that member. Edge cases: `v` NaN, infinite, below 1e-12 or above 1e15 gives `Error::Invalid` naming `value`.

## nearest_e_series

Calculates the series value nearest to `value` by ratio. With `b` the value below and `a` the value above, the result is `b` when `value / b <= a / value`, else `a`; a tie gives the lower value.
Steps: check `value` as above; find `b` and `a` as in the two functions above; compare the ratios.
Definition: with `b = e_series_below(v)` and `a = e_series_above(v)`, the result is `b` when `v / b <= a / v`, else `a`. The test `v / b <= a / v` is the same as `v^2 <= a b`, and so the same as `ln v - ln b <= ln a - ln v`: the nearest value by the distance of the logarithms. The limit between the two is `sqrt(a b)` (the geometric mean). A tie (`v / b == a / v`) gives the lower value `b`. When `v` is a member, `b == a == v` and the result is `v`. Range errors are as for `e_series_below`.

## is_e_series

Definition: `value` is a member when it passes the range check (finite, from 1e-12 to 1e15) and `e_series_below(value)` has the same bits as `value`; the largest member at most `value` is `value` itself only for a member. No error: a value that is not finite or is out of range gives false.

## series_tolerance_percent

Returns the usual tolerance in percent of a series: E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5 (data in `spec/e_series.tsv`). E3 gives `Error::NoValue`: no free source gives its tolerance, so the library does not give it.
Source: University of Notre Dame, EIA Standard Resistor Values (E6 to E96); MIL-R-10509J Table III (E192). Not read in this work; locator missing.
