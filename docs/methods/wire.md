# Methods: wire gauges and wire resistance (src/wire.rs)

The AWG rule is that the diameter of gauge 36 is 0.0050 inch, the diameter of gauge 0000 is 0.4600 inch, and the 39 steps between them have equal ratios
(nbs1966 section 2.2). The ratio is `0.4600 / 0.0050 = 92` over 39 steps, `92^(1/39) = 1.1229322`. The code writes the diameter in millimetre with
`0.0050 inch = 0.127 mm` (25.4 mm for one inch). The gauge is an integer from -3 (4/0) to 60; 1/0 is 0, 2/0 is -1, 3/0 is -2. The `_u` and `_propagate` forms have no section of their own.

## awg_diameter_mm

Calculates the diameter (mm) of gauge `n`: `d = 0.127 * 92^((36 - n) / 39)`.
Steps: check `gauge` from -3 to 60 (error names `gauge`); return `0.127 * pow(92, (36 - n) / 39)` (`libm::pow`).
Source: nbs1966 section 2.2 (the two end diameters and the 39 equal ratios).

## awg_area_mm2

Calculates the cross-section area (mm^2) of gauge `n`: `A = pi / 4 * d^2`.
Steps: get `d` from `awg_diameter_mm` (same range and error); return `PI / 4 * d * d`.

Derivation: the wire has a circular cross-section of diameter `d`; the area of a circle is `pi d^2 / 4`. The diameter is the one of nbs1966 section 2.2.

## awg_from_diameter_mm

Calculates the (fractional) gauge of a diameter (mm): `n = 36 - 39 ln(d / 0.127) / ln 92`.
Steps: check `diameter_mm` finite and from the diameter of gauge 60 to that of gauge -3 (error names `diameter_mm`); return the equation with `libm::log`.

Derivation: take the logarithm of `d = 0.127 * 92^((36 - n) / 39)` (nbs1966 section 2.2): `ln(d / 0.127) = (36 - n) / 39 * ln 92`; solve for `n`. It is the inverse of `awg_diameter_mm`.

## wire_resistance

Calculates the resistance (ohm) of a wire: `R = rho L / A` with the resistivity `rho` (ohm m), the length `L` (m) and the area `A` (m^2). The library holds no resistivity value: the caller gives it.
Steps: check `length_m` finite and not negative, `area_m2` finite and above 0, `resistivity_ohm_m` finite and not negative (each error names the argument); return `rho * L / A`; the result must be finite (else the error names `length_m`).
Source: ling2016 eq. (9.9), section 9.3.
