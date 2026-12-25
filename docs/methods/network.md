# Methods: networks (src/network.rs)

Every plain function checks its arguments first (each argument finite; the limit of each is named below), then calls one
core formula, and the result must be finite. A failure is `Error::Invalid` that names the argument.
The `_u` and `_propagate` forms use the same core and add the gradient; they have no section of their own.

## ohms_law_voltage

Calculates the voltage V (volt) across a resistance R (ohm) that carries a current I (ampere): `V = I R`.
Steps: check `current` finite and `resistance` finite and not negative; return `current * resistance`.
Range: the result must be finite. Errors: `current`, `resistance`.
Source: Ohm's law, ling2016 eq. (9.11), section 9.4.

## ohms_law_current

Calculates the current I (ampere) from the voltage V (volt) and the resistance R (ohm): `I = V / R`.
Steps: check `voltage` finite and `resistance` finite and above 0; return `voltage / resistance`.
Range: the result must be finite. Errors: `voltage`, `resistance`.
Source: Ohm's law, ling2016 eq. (9.11), section 9.4.

## ohms_law_resistance

Calculates the resistance R (ohm) from the voltage V (volt) and the current I (ampere): `R = V / I`.
Steps: check `voltage` finite and `current` finite and above 0; return `voltage / current`.
Range: the result must be finite. Errors: `voltage`, `current`.
Source: Ohm's law, ling2016 eq. (9.11), section 9.4.

## power_from_voltage

Calculates the power P (watt) that a resistance R (ohm) uses at a voltage V (volt): `P = V^2 / R`.
Steps: check `voltage` finite and `resistance` finite and above 0; return `voltage * voltage / resistance`.
Range: the result must be finite. Errors: `voltage`, `resistance`.
Source: ling2016 eq. (9.13), section 9.5 (`V^2 / R`).

## power_from_current

Calculates the power P (watt) that a resistance R (ohm) uses at a current I (ampere): `P = I^2 R`.
Steps: check `current` finite and `resistance` finite and not negative; return `current * current * resistance`.
Range: the result must be finite. Errors: `current`, `resistance`.
Source: ling2016 eq. (9.13), section 9.5 (`I^2 R`).

## series

Calculates the resistance (ohm) of resistors in series: `R = R1 + R2 + ... + Rn`.
Steps: reject an empty list (`values`); check each value finite and not negative; add the values in order; the sum must be finite.
Source: ling2016 eq. (10.2), section 10.2.

## parallel

Calculates the resistance (ohm) of resistors in parallel: `1/R = 1/R1 + 1/R2 + ... + 1/Rn`.
Steps: reject an empty list; check each value finite and above 0; add the reciprocals in order; if the sum is
finite and above 0 return its reciprocal, else error `values`.
Source: ling2016 eq. (10.3), section 10.2.

## capacitors_series

Calculates the capacitance (farad) of capacitors in series: `1/C = 1/C1 + ... + 1/Cn`.
The code calls `parallel`, because the equation has the same form (the values must be above 0).
Source: ling2016 eq. (8.7), section 8.2.

## capacitors_parallel

Calculates the capacitance (farad) of capacitors in parallel: `C = C1 + ... + Cn`.
The code calls `series` (values finite and not negative, list not empty).
Source: ling2016 eq. (8.8), section 8.2.

## parallel_exact

Calculates the parallel resistance of whole-number resistances exactly, as a fraction of two `u64` numbers.
The result is `(a, b)` with `R = a / b`, where `a` and `b` have no common factor.

Derivation: start from `1/R = 1/R1 + ... + 1/Rn` (ling2016 eq. (10.3)). Let the partial sum `n/d` be the sum of the first
k reciprocals, with `n/d = 0/1` at k = 0. Adding `1/x` gives `(n x + d) / (d x)`. After each step the code divides
numerator and denominator by their greatest common factor (Euclid's algorithm on `u128`), so the fraction stays reduced
and small. At the end `1/R = n/d`, so `R = d/n`; the function returns `(d, n)`.
Range and errors: the list must not be empty and each value must be above 0; if a product or sum does not fit in `u128`,
or the final `d` or `n` does not fit in `u64`, the error names `values`.

## voltage_divider

Calculates the output voltage (volt) of a divider with `r_top` above and `r_bottom` below the output node: `V = v_in * r_bottom / (r_top + r_bottom)`.

Derivation: the same current `I` flows in both resistors (Kirchhoff's current law, no load). The sum of the voltages
round the loop is `v_in` (Kirchhoff's voltage law), so `v_in = I (r_top + r_bottom)` by Ohm's law (ling2016 eq. (9.11)),
and `I = v_in / (r_top + r_bottom)`. The output is the voltage across `r_bottom`, `I r_bottom`.
Steps: check `v_in` finite and both resistances finite and not negative; if `r_top + r_bottom` is 0 error `r_bottom`;
return `v_in * r_bottom / (r_top + r_bottom)`.

## current_divider

Calculates the current (ampere) in `r_branch` when `i_in` splits between `r_branch` and `r_other` in parallel: `I = i_in * r_other / (r_branch + r_other)`.

Derivation: both resistors have the same voltage `V` (Kirchhoff's voltage law). By Kirchhoff's current law
`i_in = V/r_branch + V/r_other`, so `V = i_in r_branch r_other / (r_branch + r_other)`. By Ohm's law the branch current is
`V / r_branch = i_in r_other / (r_branch + r_other)`.
Steps: the same check and the same core as `voltage_divider` (with `r_branch` in the place of `r_top`); if the sum is 0
the error names `r_other`.

## voltage_divider_loaded

Calculates the output voltage (volt) of a divider whose output has a load `r_load` in parallel with `r_bottom`:
`V = v_in * n / (r_top (r_bottom + r_load) + n)` with `n = r_bottom r_load`.

Derivation: the load is in parallel with `r_bottom`, so their resistance is `r_p = n / (r_bottom + r_load)`
(ling2016 eq. (10.3) for two resistors). The unloaded divider equation gives `V = v_in r_p / (r_top + r_p)`. Multiply
numerator and denominator by `r_bottom + r_load` to get the form that the code calculates.
Steps: check `v_in` finite, `r_top` finite and not negative, `r_bottom` and `r_load` finite and above 0; calculate as above.

## wheatstone_voltage

Calculates the bridge voltage (volt) `V = v_in (r3/(r1 + r3) - r4/(r2 + r4))`: the difference of two unloaded dividers
with `r1` over `r3` on one side and `r2` over `r4` on the other (the node voltage of the first side minus the second).

Derivation: each side is a voltage divider across `v_in` (see `voltage_divider`), so the node voltages are
`v_in r3/(r1 + r3)` and `v_in r4/(r2 + r4)`. The meter has no load, so the bridge voltage is the difference.
Steps: check `v_in` finite and the four resistances finite and above 0; evaluate the formula.

## wheatstone_unknown

Calculates the fourth bridge resistance (ohm) at balance: `r4 = r2 r3 / r1`.

Derivation: the bridge is balanced when `wheatstone_voltage` is 0, that is `r3/(r1 + r3) = r4/(r2 + r4)`. Cross
multiplying gives `r3 r2 + r3 r4 = r4 r1 + r4 r3`, so `r3 r2 = r4 r1`.
Steps: check the three values finite and above 0; return `r2 * r3 / r1`.

## delta_to_wye

Calculates the three wye resistances (ohm) `[r_a, r_b, r_c]` that replace a delta of `r_ab`, `r_bc`, `r_ca`, with `S = r_ab + r_bc + r_ca`:
`r_a = r_ab r_ca / S`, `r_b = r_ab r_bc / S`, `r_c = r_bc r_ca / S` (`r_a` is the wye leg at terminal a, and so on).

Derivation: two networks are equal when the resistance between each pair of terminals is equal with the third terminal
open. In the delta, terminals a and b see `r_ab` in parallel with `r_bc + r_ca` (ling2016 eqs. (10.2), (10.3)):
`r_a + r_b = r_ab (r_bc + r_ca) / S`. Likewise `r_b + r_c = r_bc (r_ab + r_ca) / S` and `r_c + r_a = r_ca (r_ab + r_bc) / S`.
Then `r_a = ((r_a + r_b) + (r_c + r_a) - (r_b + r_c)) / 2`; the terms `r_ab r_bc` and `r_bc r_ca` cancel and what is left is
`r_ab r_ca / S`. The other two follow by the same step.
Steps: check the three values finite and above 0; calculate the three products and divide each by `S`; each result must be finite.

## wye_to_delta

Calculates the three delta resistances (ohm) `[r_ab, r_bc, r_ca]` that replace a wye of `r_a`, `r_b`, `r_c`, with
`P = r_a r_b + r_b r_c + r_c r_a`: `r_ab = P / r_c`, `r_bc = P / r_a`, `r_ca = P / r_b`.

Derivation: use the results of `delta_to_wye`. With `S = r_ab + r_bc + r_ca` and `Q = r_ab r_bc r_ca`:
`r_a r_b + r_b r_c + r_c r_a = Q (r_ab + r_bc + r_ca) / S^2 = Q / S`, and `r_c = r_bc r_ca / S`. So `P / r_c = Q / (r_bc r_ca) = r_ab`.
The other two follow in the same way.
Steps: check the three values finite and above 0; calculate `P`; divide by each wye resistance; each result must be finite.
