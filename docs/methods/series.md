# Methods: E series (src/series.rs)

The series are named in IEC 60063, which nobody read for this work (`iec60063`, read none). The digits are data in `spec/e_series.tsv`, made by
`tools/oracle/e_series.py`; the code does not compute them. So these functions are in the gap list with the reason "standard not read".
A digit list is the mantissa times 100 (`470` is 4.7). Valid values are 1e-12 to 1e15; `scale(d, exp)` is `d / 100 * 10^exp` with one rounding.
The `_u` and `_propagate` forms use one step routine and have no section of their own: they call the plain function, then check the plain function at
`value - 2 sd` and `value + 2 sd`; they always give a standard deviation of 0 and gradient 0, a `NearLimit` warning when an end leaves the range
or the two results differ by at most `sd / 100`, and an `Unavailable` error when the two results differ by more.

## e_series_values

Returns the digit list of a series (a static table), from 100 up: E3 3, E6 6, E12 12, E24 24, E48 48, E96 96, E192 192 values. No range, no error.
Source: IEC 60063, not read (locator missing).

## e_series_below

Calculates the largest value of the series that is at most `value`.
Steps: check `value` finite from 1e-12 to 1e15 (error names `value`); find the decade, the largest exponent whose first value is at most `value`;
scan the digits of that decade and keep the last one that is at most `value`.
Source: IEC 60063, not read (locator missing).

## e_series_above

Calculates the smallest value of the series that is at least `value`.
Steps: the same check and decade; return the first digit of the decade that is at least `value`; if none, the first value of the next decade (`scale(100, exp + 1)`).
Source: IEC 60063, not read (locator missing).

## nearest_e_series

Calculates the series value nearest to `value` by ratio. With `b` the value below and `a` the value above, the result is `b` when `value / b <= a / value`, else `a`; a tie gives the lower value.
Steps: check `value` as above; find `b` and `a` as in the two functions above; compare the ratios.
Source: IEC 60063, not read (locator missing).

## is_e_series

Tells whether `value` is a value of the series: true when `value` passes the range check and `e_series_below(value)` has the same bits as `value`. No error: a value that is not finite or is out of range gives false.
Source: IEC 60063, not read (locator missing).

## series_tolerance_percent

Returns the usual tolerance in percent of a series: E3 40, E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5 (data in `spec/e_series.tsv`). No range, no error.
Source: IEC 60063, not read (locator missing).
