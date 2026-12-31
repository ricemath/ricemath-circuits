# Calculate a divider voltage

Call `voltage_divider` to find the voltage across the bottom resistor.
Give the input voltage in volts and both resistances in ohms.
The result is the unloaded output voltage in volts.

<!-- example:begin (written by tools/oracle/guide_examples.py) -->
Rust (add `ricemath-circuits` to your Cargo dependencies):

```rust
use ricemath_circuits::voltage_divider;

fn main() {
    let value = voltage_divider(5.0, 10000.0, 10000.0).unwrap();
    println!("{value:.3} V");
}
```

Python (install `pyrmathcircuits`):

```python
from pyrmathcircuits import voltage_divider

value = voltage_divider(5.0, 10000.0, 10000.0)
print(f"{value:.3f} V")
```

Both programs print:

```text
2.500 V
```
<!-- example:end -->

## Inputs

| Name | Unit | Range | Outside the range |
|---|---|---|---|
| `v_in` | V | Any finite value | Error names `v_in` |
| `r_top` | ohm | Finite, at least 0; not both resistors 0 | Error |
| `r_bottom` | ohm | Finite, at least 0; not both resistors 0 | Error |

## Errors

Rust returns `Error::Invalid` with the argument and reason.
Python raises `CircuitsError` with `name` and `reason`.
Correct negative or nonfinite inputs. Do not set both resistors to zero.
An intermediate or final result that is not finite is also an error.

## Pitfalls

Use ohms for both resistors. Use `f64`, not `f32`.
The bottom resistor joins the output to the reference node.
A zero bottom resistance gives zero output when the top resistance is positive.
A zero top resistance gives the input voltage when the bottom resistance is positive.
A negative input voltage is valid.
Use `voltage_divider_loaded` when the output drives a finite load resistance.

## Related

[Divider functions](../pages/functions.md#networks-dividers-and-the-best-pair),
[method](../methods/network.md#voltage_divider),
[specification](../../spec/functions/voltage_divider.yaml),
[numbers with an uncertainty](numbers-with-an-uncertainty.md), [all guides](index.md).
