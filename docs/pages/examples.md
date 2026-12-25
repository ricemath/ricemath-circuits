# Examples

Each example below is run by `tests/examples_pages.rs`. The text after `prints` is the exact output.

## 1. A resistor for an LED

A 5 V supply, an LED of 2 V and 20 mA.

```rust
use ricemath_circuits::*;
let ohm = led_resistor(5.0, 2.0, 0.02).unwrap();
let standard = nearest_e_series(ohm, Series::E12).unwrap();
println!("{ohm} {standard}");
```

prints `150 150`

## 2. A 555 timer

Parts: 1 kohm, 10 kohm and 100 nF.

```rust
use ricemath_circuits::*;
let t = timer_555_astable(1000.0, 10000.0, 1e-7).unwrap();
println!("{:.3} {:.4}", t.frequency_hz, t.duty);
```

prints `686.998 0.5238`

## 3. A divider and a tolerance

Two 10 kohm parts divide 5 V. A 1 kohm part of 5 % has a standard deviation of 28.8675 ohm.

```rust
use ricemath_circuits::*;
let v = voltage_divider(5.0, 10000.0, 10000.0).unwrap();
let part = tolerance(1000.0, 5.0).unwrap();
println!("{v} {:.4}", part.std_dev());
```

prints `2.5 28.8675`
