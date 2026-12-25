# Methods: best pairs of standard values (src/pairs.rs)

Both functions choose among values of one `Series` from 1e-12 to 1e15. Errors that differ by less than 1e-15 are equal. No `_u` form exists: the result is a step function.

## divider_best_pair

Definition: the best pair `(r_top, r_bottom)` of a divider has the smallest relative error `|r_bottom / (r_top + r_bottom) / ratio - 1|` among the pairs whose total is from `total_min` to `total_max`. The divider ratio is the one of the voltage divider (see `voltage_divider` in network.md). An equal error takes the smaller total, then the smaller `r_top`.
Steps: check `ratio` in (0, 1), `total_min` above 0, `total_max` from `total_min` to 1e15. For each series value `rb`, the ideal top is `rb (1 - ratio) / ratio`; try the series neighbours of the ideal top (limited to the range that the total allows) and the two edge values of that range; keep the best by the rule above. If no pair has a total in range, the error names `total_min`.

## resistor_best_pair

Definition: the best way to make `value` (ohm) is the choice among one part, two in series and two in parallel with the smallest relative error `|found / value - 1|`. An equal error takes fewer parts, then series before parallel, then the smaller first part, then the smaller second part.
Steps: check `value` finite, from 1e-12 to 1e15. Offer the single neighbours of `value`; for the series and parallel forms scan the series values and offer the neighbours of the part that is still needed (series: `value - x`; parallel: `value x / (x - value)`); `found` is `a`, `a + b` or `a b / (a + b)`. The first part is not above the second. The sum and the parallel formula are those of `series` and `parallel` in network.md (ling2016 eq. (10.2) and eq. (10.3)).
