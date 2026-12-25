# Reactance, filters and resonance: what is not given

- `rc_pair_for_cutoff` has no `_u` or `_propagate` form: the result is a step function of the frequency.
- The functions have no `_with` form: this library has no settings record.
- Not in this task: RL and RLC filter gain and phase, band-pass and notch responses, and the damped-resonance
  transient. Each needs its own oracle and a decision on sign conventions.
