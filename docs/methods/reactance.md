# Methods: reactance, time constants, filters and resonance (src/reactance.rs)

Every plain function checks its arguments (each finite, with the limit named below), calls one core formula and requires
a finite result. A failure is `Error::Invalid` that names the argument. `w = 2 pi f` is the angular frequency (rad/s) and
`pi` is the constant of the standard library. The `_u` and `_propagate` forms use the same core and add the gradient;
they have no section of their own. The book `ling2016` is OpenStax University Physics Volume 2.

## reactance_capacitor

Calculates the reactance magnitude (ohm) of a capacitor C (farad) at a frequency f (hertz): `X = 1 / (2 pi f C)`.
Steps: check `frequency_hz` and `capacitance_f` finite and above 0; return `1 / (TAU * f * C)`.
Source: ling2016 eq. (15.3), section 15.2 (`X_C = 1/(w C)`).

## reactance_inductor

Calculates the reactance (ohm) of an inductor L (henry) at a frequency f (hertz): `X = 2 pi f L`.
Steps: check `frequency_hz` and `inductance_h` finite and not negative; return `TAU * f * L`.
Source: ling2016 eq. (15.8), section 15.2 (`X_L = w L`).

## impedance_rlc_series

Calculates the impedance of R, L and C in series at a frequency f as an `Impedance` with four fields:
`real = R`, `imag = w L - 1/(w C)`, `magnitude = sqrt(real^2 + imag^2)` (the code uses `hypot`), `phase_rad = atan2(imag, real)`.
Steps: check `frequency_hz` and `capacitance_f` above 0, `r` and `inductance_h` not negative, all finite; form `w`, the
reactance difference, then the polar form; each of the four values must be finite.
Source: series impedance, ling2016 eq. (15.11), section 15.3 (the magnitude). The phase is the angle of the same
complex number; the library takes the reactances from eqs. (15.3) and (15.8).

## impedance_rlc_parallel

Calculates the impedance of R, L and C in parallel (an `Impedance`, as for the series form).

Derivation: parallel elements have equal voltage and their currents add (Kirchhoff's current law), so the admittances
add. With `g = 1/R`, the capacitor admittance `j w C` and the inductor admittance `1/(j w L) = -j/(w L)`:
`Y = g + j b` with `b = w C - 1/(w L)`. The impedance is `Z = 1/Y = (g - j b) / (g^2 + b^2)`.
Steps: check all four values finite and above 0; `d = g^2 + b^2`; `real = g/d`; `imag = -b/d`; `magnitude = hypot(real, imag)`;
`phase_rad = atan2(imag, real)`; each value must be finite.

## rc_time_constant

Calculates the time constant (second) of a resistor R (ohm) and a capacitor C (farad): `tau = R C`.
Steps: check `r`, `c` finite and above 0; return `r * c`.
Source: ling2016 eq. (10.9), section 10.5.

## rl_time_constant

Calculates the time constant (second) of an inductor L (henry) with a resistor R (ohm): `tau = L / R`.
Steps: check `inductance_h`, `r` finite and above 0; return `L / R`.
Source: ling2016 eq. (14.25), section 14.4.

## rc_charge_voltage

Calculates the voltage (volt) on a capacitor that charges through R from a source `v_in` after the time t (second): `v = v_in (1 - exp(-t / (R C)))`.
Steps: check `v_in` finite, `r` and `c` above 0, `time_s` not negative; return `-v_in * expm1(-t / (R C))`. `expm1`
(libm) keeps the digits when `t / (R C)` is small. Source: ling2016 eq. (10.8), section 10.5.

## rc_discharge_voltage

Calculates the voltage (volt) on a capacitor that discharges through R from `v_start` after the time t: `v = v_start exp(-t / (R C))`.
Steps: the same checks as `rc_charge_voltage`; return `v_start * exp(-t / (R C))`. Source: ling2016 eq. (10.11), section 10.5.

## rc_time_to_voltage

Calculates the time (second) that a capacitor needs to reach `v_target` when it charges through R from `v_in`: `t = -R C ln(1 - v_target / v_in)`.

Derivation: start from the charge equation `v = v_in (1 - exp(-t/(R C)))` (ling2016 eq. (10.8)). Then
`v / v_in = 1 - exp(-t/(R C))`, so `exp(-t/(R C)) = 1 - v/v_in`; take the logarithm and multiply by `-R C`.
Steps: check `v_in` and `v_target` finite, `r` and `c` above 0; if `v_in` is 0 error `v_in`; `q = v_target / v_in`; if q is not in
`[0, 1)` error `v_target`; return `-R C log1p(-q)` (`log1p` of libm keeps the digits for small q).

## rc_cutoff_hz

Calculates the cutoff frequency (hertz) of an RC filter: `f_c = 1 / (2 pi R C)`.

Derivation: the filter gain is `1 / sqrt(1 + x^2)` with `x = 2 pi f R C` (see `rc_lowpass_gain`). The cutoff is where the
gain is `1/sqrt(2)` (half power), that is `x = 1`, so `f_c = 1 / (2 pi R C)`; this is `1/(2 pi tau)` with `tau` of eq. (10.9).
Steps: check `r`, `c` finite and above 0; return `1 / (TAU * R * C)`.

## rl_cutoff_hz

Calculates the cutoff frequency (hertz) of an RL filter: `f_c = R / (2 pi L)`.

Derivation: for an RL filter the gain has the same form with `x = w L / R`, and the half-power point is `x = 1`, so
`w = R / L` and `f_c = R / (2 pi L)`; this is `1/(2 pi tau)` with `tau = L/R` of eq. (14.25).
Steps: check `r`, `inductance_h` finite and above 0; return `R / (TAU * L)`.

## rc_lowpass_gain

Calculates the gain (ratio of output to input magnitude) of an RC low-pass filter: `1 / sqrt(1 + x^2)` with `x = 2 pi f R C`.

Derivation: the output is taken on the capacitor, a divider of `Z_C = 1/(j w C)` and R (Kirchhoff's laws, Ohm's law).
`H = Z_C / (R + Z_C) = 1 / (1 + j x)`, and `|H| = 1 / sqrt(1 + x^2)`.
Steps: check `frequency_hz` finite and not negative, `r` and `c` above 0; `x = TAU f R C` must be finite; return `1 / sqrt(1 + x^2)`.

## rc_highpass_gain

Calculates the gain of an RC high-pass filter: `x / sqrt(1 + x^2)` with `x = 2 pi f R C`.

Derivation: the output is taken on R: `H = R / (R + Z_C) = j x / (1 + j x)`, so `|H| = x / sqrt(1 + x^2)`.
Steps: the same checks as the low-pass; if `x` is infinite the code returns 1.

## rc_lowpass_phase_rad

Calculates the phase (radian) of the RC low-pass output relative to the input: `-atan(x)`, `x = 2 pi f R C`.
Derivation: the argument of `H = 1 / (1 + j x)` (see `rc_lowpass_gain`) is `-atan(x)`.
Steps: the same checks as the gain; return `-atan(x)`.

## rc_highpass_phase_rad

Calculates the phase (radian) of the RC high-pass output: `pi/2 - atan(x)`.
Derivation: the argument of `H = j x / (1 + j x)` is `pi/2 - atan(x)` (the argument of `j` is `pi/2`).
Steps: the same checks as the gain; return `FRAC_PI_2 - atan(x)`.

## lc_resonance_hz

Calculates the resonance frequency (hertz) of an inductor L and a capacitor C: `f0 = 1 / (2 pi sqrt(L C))`.
Steps: check `inductance_h` and `capacitance_f` finite and above 0; return `1 / (TAU * sqrt(L C))`.
Source: ling2016 eq. (15.17), section 15.5 gives the angular form `w0 = 1/sqrt(L C)`; the code divides by `2 pi`
to give hertz (a unit change, `f = w / (2 pi)`).

## quality_factor_series

Calculates the quality factor of a series RLC circuit: `Q = sqrt(L / C) / R`.
Steps: check `r`, `inductance_h`, `capacitance_f` finite and above 0; return `sqrt(L / C) / R`.
Source: ling2016 eq. (15.19), section 15.5 (`Q = w0 L / R`); with `w0 = 1/sqrt(L C)` it is `sqrt(L/C)/R`.

## quality_factor_parallel

Calculates the quality factor of a parallel RLC circuit: `Q = R sqrt(C / L)`.

Derivation: for the parallel circuit the quality factor is the ratio of the resistor current to the reactive current at
resonance. At `w0 = 1/sqrt(L C)` the inductor reactance is `w0 L = sqrt(L/C)`, and for the same voltage the reactive
current is `V / sqrt(L/C)`. The resistor current is `V / R`. The ratio is `R / sqrt(L/C) = R sqrt(C/L)`. This is the
inverse of the series form with `R` replaced by `1/R` (the dual circuit).
Steps: check the three values finite and above 0; return `R * sqrt(C / L)`.

## bandwidth_hz

Calculates the bandwidth (hertz) of a resonance from its centre frequency and quality factor: `B = f0 / Q`.
Steps: check `center_hz` and `q` finite and above 0; return `center_hz / q`.
Source: ling2016 eq. (15.18), section 15.5 (`Q = w0 / bandwidth`; the ratio is the same in hertz).

## capacitor_energy_j

Calculates the energy (joule) in a capacitor C (farad) at a voltage V (volt): `U = C V^2 / 2`.
Steps: check `capacitance_f` finite and not negative, `voltage` finite; return `0.5 * C * V * V`.
Source: ling2016 eq. (8.10), section 8.3.

## inductor_energy_j

Calculates the energy (joule) in an inductor L (henry) at a current I (ampere): `U = L I^2 / 2`.
Steps: check `inductance_h` finite and not negative, `current` finite; return `0.5 * L * I * I`.
Source: ling2016 eq. (14.20), section 14.3.

## rc_pair_for_cutoff

Finds the resistor and capacitor of a series (E-series) that give a cutoff frequency nearest to a wanted one; returns `(r, c)`.
Steps: check `frequency_hz` finite and above 0, `c_min_f` finite and above 0, `c_max_f` finite, at least `c_min_f`
and within the series limit. Then for each series value `c` from `c_min_f` to `c_max_f`: the ideal resistance is
`1 / (2 pi f c)`; if it is finite, the neighbouring series values of the ideal resistance (clamped to the series limits)
are the candidates `r`. The error of a pair is `|1 / (2 pi r c f) - 1|`. The pair with the smallest error wins; within a
fixed small difference the pair with the smaller `(c, r)` wins. If no capacitor is in the range, error `c_min_f`.
The search is a plain scan over the series; no published method is used.
