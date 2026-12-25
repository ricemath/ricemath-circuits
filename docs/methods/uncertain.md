# Methods: measured numbers (src/uncertain.rs)

The rules of the uncertainty types are in `spec/uncertainty.md`. The key `jcgm100` is the GUM.

## Measured::new

Definition: a measured number is a pair (value, standard deviation) with a standard deviation that is finite and not negative.
Steps: if `std_dev` is finite and at least 0, store both numbers; else return `UncertainError::BadStdDev`. The value is not checked here: the function that receives it checks its range.

## Measured::exact

Definition: an exact number has the standard deviation 0. Steps: store `value` and 0. No error.

## Measured::value

Definition: the accessor of the value of a measured number. Steps: return the stored value. No error.

## Measured::std_dev

Definition: the accessor of the standard deviation of a measured number. Steps: return the stored standard deviation. No error.

## tolerance

Calculates a part with a tolerance as a measured number: the value, and the standard deviation `u = (percent / 100 * |value|) / sqrt(3)` (the unit of `value`).
Steps: check `value` finite and `percent` finite and not negative; the half-width is `a = percent / 100 * |value|`; `u = a / sqrt(3)` (`libm::sqrt`); `u` must be finite (error names `value`).
Source: jcgm100 clause 4.3.7, eq. (7): for bounds `+-a` and a uniform (rectangular) distribution, `u^2 = a^2 / 3`.
