# Not given in the networks task

- `divider_best_pair_u`, `divider_best_pair_propagate`, `resistor_best_pair_u`, `resistor_best_pair_propagate`:
  the result is a choice of standard parts, a step function of the input. The derivative is 0 and the result is
  `Unavailable` where the choice changes within 2 standard deviations. Reason: the rule for a pair output with
  `Field` results is not fixed in `spec/uncertainty.md`; left for a follow-up task.
- `series_propagate`, `parallel_propagate`, `capacitors_*_propagate`: `spec/uncertainty.md` section 2 gives no
  `_propagate` form to a slice whose length is not known at compile time.
- `parallel_exact` takes `u64`; a wider integer type is not offered.
