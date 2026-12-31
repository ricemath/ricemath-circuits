# Choose an LED resistor

Call `led_resistor` to find the series resistance for a chosen LED current.
Give the supply voltage and the LED forward voltage in volts.
Give the current in amperes. The result is in ohms.

<!-- example:begin (written by tools/oracle/guide_examples.py) -->
Rust (add `ricemath-circuits` to your Cargo dependencies):

```rust
use ricemath_circuits::led_resistor;

fn main() {
    let value = led_resistor(5.0, 2.0, 0.02).unwrap();
    println!("{value:.3} ohm");
}
```

Python (install `pyrmathcircuits`):

```python
from pyrmathcircuits import led_resistor

value = led_resistor(5.0, 2.0, 0.02)
print(f"{value:.3f} ohm")
```

Both programs print:

```text
150.000 ohm
```
<!-- example:end -->

## Inputs

| Name | Unit | Range | Outside the range |
|---|---|---|---|
| `v_supply` | V | Finite, above `v_forward` | Error names `v_supply` |
| `v_forward` | V | Finite, at least 0 | Error names `v_forward` |
| `current_a` | A | Finite, above 0 | Error names `current_a` |

## Errors

Rust returns `Error::Invalid` with the argument and reason.
Python raises `CircuitsError` with `name` and `reason`.
Correct that input before you retry. A result that is not finite is also an error.

## Pitfalls

Convert milliamperes to amperes before the call. Use `f64`, not `f32`.
A supply equal to the forward voltage is an error, even for zero current.
The answer is an ideal resistance, not a stock part or a power rating.
Use `led_resistor_from_e_series` to choose a stock part.
Use `led_resistor_power_w` to calculate the heat in the resistor.

## Related

[Function list](../pages/functions.md#led-555-timer-op-amp-decibels-and-converters),
[method and units](../methods/led_timer.md#led_resistor),
[specification](../../spec/functions/led_resistor.yaml),
[numbers with an uncertainty](numbers-with-an-uncertainty.md), [all guides](index.md).
