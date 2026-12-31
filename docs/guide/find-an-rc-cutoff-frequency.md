# Find an RC cutoff frequency

Call `rc_cutoff_hz` to find the cutoff frequency of a resistor-capacitor filter.
Give the resistance in ohms and capacitance in farads.
The result is in hertz. The same cutoff applies to the low-pass and high-pass forms.

<!-- example:begin (written by tools/oracle/guide_examples.py) -->
Rust (add `ricemath-circuits` to your Cargo dependencies):

```rust
use ricemath_circuits::rc_cutoff_hz;

fn main() {
    let value = rc_cutoff_hz(1000.0, 1e-06).unwrap();
    println!("{value:.3} Hz");
}
```

Python (install `pyrmathcircuits`):

```python
from pyrmathcircuits import rc_cutoff_hz

value = rc_cutoff_hz(1000.0, 1e-06)
print(f"{value:.3f} Hz")
```

Both programs print:

```text
159.155 Hz
```
<!-- example:end -->

## Inputs

| Name | Unit | Range | Outside the range |
|---|---|---|---|
| `r` | ohm | Finite, above 0 | Error names `r` |
| `c` | F | Finite, above 0 | Error names `c` |

## Errors

Rust returns `Error::Invalid` with the argument and reason.
Python raises `CircuitsError` with `name` and `reason`.
Correct a zero, negative or nonfinite input before you retry.
A result that is not finite is also an error.

## Pitfalls

Convert microfarads or nanofarads to farads before the call.
Use `f64`, not `f32`. Neither input can be zero.
The output is hertz, not angular frequency in radians per second.
Use `rc_lowpass_gain` or `rc_highpass_gain` for gain at a chosen frequency.
Use `rc_pair_for_cutoff` to choose standard parts for a target frequency.
Use `rc_time_constant` for the time scale in seconds.

## Related

[Filter functions](../pages/functions.md#reactance-filters-and-resonance),
[method](../methods/reactance.md#rc_cutoff_hz),
[specification](../../spec/functions/rc_cutoff_hz.yaml),
[numbers with an uncertainty](numbers-with-an-uncertainty.md), [all guides](index.md).
