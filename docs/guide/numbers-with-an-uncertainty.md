# Numbers with an uncertainty

Call a function with plain numbers and you get a plain number:

```rust
let plain = parallel(&[1000.0, 2200.0]).unwrap();
```

prints `687.500`.

## Without uncertainty nothing changes

Every function has a plain call. It takes `f64` numbers and gives an `f64` number. It has no standard deviation and no
warning. The `_u` call gives the same value, bit for bit, and adds a standard deviation. When every input is exact, the
standard deviation is 0 and the `_u` call gives the plain result.

## When to use it

Use the `_u` call when an input is not known exactly. A resistor of 1000 ohm with a 5 percent tolerance can be
anywhere from 950 to 1050 ohm. The `_u` call tells you how much the result can move because of that.

## What std_dev means

`std_dev` is the standard deviation of a number: a one-sigma spread. About 68 percent of the likely values are within
one `std_dev` of the value when the spread is normal. A result is `value +/- std_dev`.

`tolerance(value, percent)` makes a part from a tolerance. It treats the tolerance as the half-width of a uniform
spread, so the standard deviation is `percent / 100 * value / sqrt(3)`. A 5 percent part of 1000 ohm has a `std_dev`
of 28.8675 ohm.

A `std_dev` of 0 marks an exact number. `Measured::exact(value)` makes one.

## Example: two resistors in parallel

Two parts of 1000 ohm and 2200 ohm, 5 percent each. The plain call and the call with uncertainty, side by side.

Rust:

```rust
let r1 = tolerance(1000.0, 5.0).unwrap();
let r2 = tolerance(2200.0, 5.0).unwrap();
let plain = parallel(&[1000.0, 2200.0]).unwrap();
let uncertain = parallel_u(&[r1, r2]).unwrap();
```

prints `687.500` and then `687.500 +/- 14.988`.

Python (`pyrmathcircuits`; a part is a pair `(value, std_dev)`, the result is `[value, std_dev, warning]`):

```python
r1 = tolerance(1000.0, 5.0)
r2 = tolerance(2200.0, 5.0)
plain = parallel([1000.0, 2200.0])
value, std_dev, warning = parallel_u([tuple(r1), tuple(r2)])
```

prints `687.500` and then `687.500 +/- 14.988`.

JavaScript (`@ricemath/circuits`; a part is `{ value, stdDev }`):

```js
const r1 = tolerance(1000, 5);
const r2 = tolerance(2200, 5);
const plain = parallel([1000, 2200]);
const u = parallelU([r1, r2]);
```

prints `687.500` and then `687.500 +/- 14.988`.

The C interface (`rm_circuits_parallel_u`) and the Fortran module have the same call.

## A warning and an unavailable output

A result can carry a warning. `near_limit` means the value plus or minus two standard deviations leaves the range of
an input. You still get the full result, and the warning names the input:

```rust
let warn = ohms_law_voltage_u(Measured::exact(0.02), Measured::new(10.0, 6.0).unwrap()).unwrap();
```

prints `0.20 +/- 0.12 (warning: near_limit: resistance)`.

`outside_calibration` means an input is outside the range of a fitted relation. The plain call has no place for a
warning, so use the `_u` call when you want the check.

An output is unavailable when a standard deviation would be wrong. Colour bands are a step function. When the value is
close to a change of the colours, the call returns an error that names the reason:

```rust
let refused = resistor_color_code_u(part, 5.0, 4, &mut bands).unwrap_err();
```

prints `unavailable: value is within 2 standard deviations of a change of the colours`.

## Linked inputs

The `_propagate` call takes the values, the standard deviations and an optional correlation matrix. It also gives the
derivative of the result for each input. With no matrix the inputs are independent. A matrix of ones links two inputs
fully: both move together. The matrix must be symmetric, have 1 on the diagonal and be positive semidefinite, or the
call returns an error.

```rust
let apart = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], None).unwrap();
let linked = [[1.0, 1.0], [1.0, 1.0]];
let both = ohms_law_voltage_propagate(&[0.02, 100.0], &[0.001, 5.0], Some(&linked)).unwrap();
```

prints `0.1414` for independent inputs and `0.2000` for linked inputs.

The method is first order: the library takes the slope of the result at the given values and combines it with the
standard deviations. It is good when the spread is small against the size of the value. It does not follow a strong
bend of the function across the spread.

## Which constants and settings are exact

This library has no settings record and no measured constant. Every constant in it is exact: an integer, a fraction, a
number that a standard defines, or a mathematical constant. So the only measured numbers are the ones you give. Call
`std_dev()` on a `Measured` number, or read `std_dev` of a result, to see it: 0 is exact, above 0 is measured.

## What exact means here

A fraction stays two integers until the one rounding to a 64-bit number. `parallel_exact(&[2, 3])` gives `(6, 5)`:
the fraction 6/5, in lowest terms, with no rounding. The result itself is a number rounded to 64 bits with a standard
deviation of 0. The rules are in `spec/exact.md`.

## One type for all ricemath libraries

The `Measured` type is shared by the ricemath libraries (it comes from the shared number crate). A `Measured` value made by another ricemath library goes into a `_u` function of this library with no conversion. `Measured::new` gives the error of the shared crate; use `?` in a function that returns `UncertainError` of this library and the text stays the same.
