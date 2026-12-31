# Combine parallel resistors

Call `parallel` to find the resistance of resistors connected across the same nodes.
Give a nonempty list of resistances in ohms. The result is in ohms.

<!-- example:begin (written by tools/oracle/guide_examples.py) -->
Rust (add `ricemath-circuits` to your Cargo dependencies):

```rust
use ricemath_circuits::parallel;

fn main() {
    let value = parallel(&[1000.0, 2200.0]).unwrap();
    println!("{value:.3} ohm");
}
```

Python (install `pyrmathcircuits`):

```python
from pyrmathcircuits import parallel

value = parallel([1000.0, 2200.0])
print(f"{value:.3f} ohm")
```

Both programs print:

```text
687.500 ohm
```
<!-- example:end -->

## Inputs

| Name | Unit | Range | Outside the range |
|---|---|---|---|
| `values` | ohm for each part | Nonempty; every value finite and above 0 | Error names `values` |

## Errors

Rust returns `Error::Invalid` with the argument and reason.
Python raises `CircuitsError` with `name` and `reason`.
Supply at least one positive resistance. Remove NaN and infinite values.
Extreme values can make the sum of reciprocals nonfinite or zero.
Use less extreme inputs if the error says the result is not finite.

## Pitfalls

Convert all values to ohms. Use `f64`, not `f32`.
Zero is refused; it does not represent a short circuit in this call.
Infinity is refused; omit a disconnected branch instead.
A single resistor gives its resistance, subject to floating-point rounding.
`series` adds resistors in series. Capacitors follow different connection rules.
Use `parallel_u` for independent measured resistances.
Use `parallel_exact` for an exact fraction from integer resistances.

## Related

[Network functions](../pages/functions.md#networks-dividers-and-the-best-pair),
[method](../methods/network.md#parallel),
[specification](../../spec/functions/parallel.yaml),
[numbers with an uncertainty](numbers-with-an-uncertainty.md), [all guides](index.md).
