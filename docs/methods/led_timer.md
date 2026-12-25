# Methods: LED, 555 timer, amplifier, decibel, converter and battery (src/led_timer.rs)

Every plain function checks its arguments (each finite, with the limit named below), calls one core formula and requires
a finite result. A failure is `Error::Invalid` that names the argument. The `_u` and `_propagate` forms use the same core and
add the gradient; they have no section of their own. The works are `ti2026` (the 555 data sheet) and `itur_v574` (the decibel).

## led_resistor

Calculates the series resistor (ohm) of an LED: `R = (Vs - Vf) / I`.
Steps: check the three arguments finite, `v_forward` not negative, `current_a` above 0, then `v_supply` above `v_forward`; return the quotient.

Derivation: the supply voltage `Vs` falls across the LED (`Vf`, the forward voltage) and the resistor in series. Kirchhoff's voltage law gives
`Vs = Vf + R I`. Ohm's law for the resistor, `V = R I`, gives `R = (Vs - Vf) / I`. `Vf` is a number that the caller gives.

## led_resistor_power_w

Calculates the power (watt) that the LED resistor turns into heat: `P = (Vs - Vf) I`.
Steps: the same checks as `led_resistor`; return `(v_supply - v_forward) * current_a`.

Derivation: the voltage across the resistor is `Vs - Vf` (see `led_resistor`) and its current is `I`; the power of a resistor is voltage times current.

## timer_555_astable

Calculates the times of a 555 timer in astable mode as an `Astable555` with five fields: `time_high_s = ln 2 (RA + RB) C`,
`time_low_s = ln 2 RB C`, `period_s = high + low = ln 2 (RA + 2 RB) C`, `frequency_hz = 1 / period` and `duty = high / period`.
Units: ohm, ohm, farad give second, second, second, hertz and a number from 1/2 to 1.
Steps: check `ra`, `rb`, `c` finite and above 0; form `high` and `low` with `LN_2`; then the period, frequency and duty; all five values must be finite.
Source: ti2026 section 6.3.2 gives high `0.693 (RA + RB) C`, low `0.693 RB C` and frequency `1.44 / ((RA + 2 RB) C)`. The code uses the exact `ln 2`
(0.6931...) and `1/ln 2` (1.4427...), so the data sheet numbers are the rounded form of the same equations.

Derivation: the thresholds are 1/3 and 2/3 of the supply `Vcc`. The capacitor charges through `RA + RB` toward `Vcc` from `Vcc/3`
to `2 Vcc/3`: `v = Vcc - (Vcc - Vcc/3) e^(-t/((RA+RB)C))` reaches `2 Vcc/3` when `e^(-t/tau) = 1/2`, so `t = (RA+RB) C ln 2`. It discharges
through `RB` from `2 Vcc/3` to `Vcc/3` in `RB C ln 2` by the same step. The duty `(RA+RB)/(RA+2RB)` is always above 1/2.

## timer_555_monostable

Calculates the pulse width (second) of a 555 timer in monostable mode: `T = ln 3 R C`.
Steps: check `r` and `c` finite and above 0; return `ln(3) * r * c` (`libm::log`); the result must be finite.
Source: ti2026 section 6.3.1 gives `1.1 R C`; the code uses `ln 3 = 1.0986...`, so the data sheet number is the rounded form.

Derivation: the capacitor charges from 0 toward `Vcc` through `R` and the pulse ends at the threshold `2 Vcc/3`. From `v = Vcc (1 - e^(-t/RC))`,
`1 - e^(-t/RC) = 2/3` gives `t = R C ln 3`.

## timer_555_parts

Calculates standard values `(ra, rb)` (ohm) for a wanted frequency (hertz), a duty above 1/2 and below 1, a capacitor `c` (farad) and a `Series`.
Steps: check the three numbers; `u = 1 / (ln 2 f C)`; ideal `ra = (2 D - 1) u` and `rb = (1 - D) u`; replace each with `nearest_e_series`; an ideal value outside 1e-12 to 1e15 ohm is an error naming `frequency_hz` (for `ra`) or `duty` (for `rb`).

Derivation: from the astable equations, `period = ln 2 (RA + 2 RB) C = 1/f` and `D = (RA + RB)/(RA + 2 RB)`. Then `RA + 2 RB = u` and `RA + RB = D u`,
so `RB = (1 - D) u` and `RA = (2 D - 1) u`. The rounding to the series is the rule of `nearest_e_series`. The data sheet ti2026 section 6.3.2 is the source of the astable equations.

## opamp_gain_inverting

Calculates the gain `-Rf / Rin` (no unit) of an inverting amplifier.
Steps: check `r_f` finite and not negative, `r_in` finite and above 0; return `-r_f / r_in`.

Derivation: for an ideal amplifier with negative feedback the inverting input is at the voltage of the grounded non-inverting input (0 V) and takes no current. The input current `Vin/Rin` then
flows through `Rf`, so `Vout = -Rf Vin / Rin`.

## opamp_gain_noninverting

Calculates the gain `1 + Rf / Rg` (no unit) of a non-inverting amplifier.
Steps: check `r_f` finite and not negative, `r_g` finite and above 0; return `1 + r_f / r_g`.

Derivation: for an ideal amplifier both inputs have the voltage `Vin`. The divider `Rg`, `Rf` gives `Vin = Vout Rg / (Rg + Rf)`, so `Vout / Vin = 1 + Rf / Rg`.

## opamp_output_difference

Definition: the output voltage (volt) of an amplifier of gain `A` is `A (V+ - V-)`, the gain times the voltage between the inputs.
Steps: check the three arguments finite; return `gain * (v_plus - v_minus)`; the result must be finite. The function does not clip the result to the supply.

## opamp_bandwidth_hz

Definition: the closed-loop bandwidth (hertz) is the gain-bandwidth product divided by the noise gain, `f = GBW / G`.
Steps: check both arguments finite and above 0; return `gain_bandwidth_hz / noise_gain`. The model has one pole; a real amplifier has other limits that the function does not treat.

## db_from_power_ratio

Calculates the level (decibel) of a power ratio: `L = 10 lg(P2/P1)`.
Steps: check `ratio` finite and above 0; return `10 * log10(ratio)` (`libm::log10`).
Source: itur_v574 section 1.2 (10 lg of a power ratio).

## db_from_amplitude_ratio

Calculates the level (decibel) of a field quantity ratio (voltage or current): `L = 20 lg(F2/F1)`.
Steps: check `ratio` finite and above 0; return `20 * log10(ratio)`.
Source: itur_v574 section 1.2 (factor 20 for a field quantity).

## power_ratio_from_db

Calculates the power ratio of a level in decibel: `P2/P1 = 10^(L/10)`.
Steps: check `db` finite; return `pow(10, db / 10)` (`libm::pow`); the result must be finite.
Source: itur_v574 section 1.2; the equation is the inverse of the one for `db_from_power_ratio`.

## amplitude_ratio_from_db

Calculates the ratio of a field quantity from a level in decibel: `F2/F1 = 10^(L/20)`.
Steps: check `db` finite; return `pow(10, db / 20)`; the result must be finite.
Source: itur_v574 section 1.2; the inverse of `db_from_amplitude_ratio`.

## dbm_from_watt

Calculates the level (dBm) of a power in watt: `L = 10 lg(P / 1 mW)`.
Steps: check `watt` finite and above 0; return `10 * (log10(watt) + 3)`.

Derivation: dBm is the decibel level of a power ratio to the reference 1 mW (itur_v574 section 1.2, `10 lg` of a power ratio). With `P` in watt, `P / 1 mW = P * 10^3`, so `L = 10 (lg P + 3)`.

## watt_from_dbm

Calculates the power (watt) of a level in dBm: `P = 1 mW * 10^(L/10)`.
Steps: check `dbm` finite; return `pow(10, dbm / 10) / 1e3`; the result must be finite.

Derivation: the inverse of `dbm_from_watt`: `P / 1 mW = 10^(L/10)` (itur_v574 section 1.2), then multiply by 1 mW = 1e-3 W.

## adc_code

Definition: the code of an ideal converter with `bits` bits and a reference `Vref` is `floor(Vin / Vref * 2^bits)`, at most `2^bits - 1`. The code is a whole number; it is a step function of `Vin`.
Steps: check `bits` from 1 to 24 and `v_ref` finite above 0; check `v_in` finite from 0 to `v_ref`; `code = floor(v_in / v_ref * 2^bits)`; replace `2^bits` by `2^bits - 1` for `v_in = v_ref`.

## adc_voltage

Definition: the voltage (volt) at the lower edge of a converter code is `code / 2^bits * Vref`.
Steps: check `bits` from 1 to 24, `v_ref` finite above 0 and `code` below `2^bits`; return `code / 2^bits * v_ref`. The gradient for `v_ref` is `code / 2^bits`.

## battery_life_h

Definition: the run time (hour) of a battery of capacity `Q` (ampere hour) at a constant current `I` (ampere) is `t = Q / I`; the capacity is the current integrated over time.
Steps: check both arguments finite and above 0; return `capacity_ah / current_a`. The value is ideal: it ignores the loss of capacity at high current.
