# Methods: crate root (src/lib.rs)

## identity

Definition: the function returns its argument unchanged, `f(x) = x`, including signed zero and values that are not finite.
Steps: return `value`. There is no range and no error. No source is needed.

## identity_u

Derivation: `f(x) = x` has derivative 1. Independent first-order propagation gives
`s_out = s_in`; returning the stored standard deviation directly avoids overflow
and underflow from squaring it. The nominal value comes from `identity` and keeps
the same bits, including signed zero and non-finite values. There is no range
boundary, warning or error. `Measured` validates the input standard deviation.
