# Whole-task functions

Each function here gives the complete answer of a common task as one record. Each field is the result of a simpler function of the library.

## led_resistor_from_e_series

Calculates the resistor of `n` LEDs in series and the real operating point, as a `LedResistorChoice` with seven fields.
With `v_total = n * v_forward`: `exact_ohm = (v_supply - v_total) / current_a` (see `led_resistor`); `resistor_ohm` is the smallest value
of the series that is at least `exact_ohm` (see `e_series_above`; a series value within 1e-12 of `exact_ohm` is taken), so the real current
is not above the wanted one; `real_current_a = (v_supply - v_total) / resistor_ohm`; `resistor_power_w = (v_supply - v_total) * real_current_a`
(see `led_resistor_power_w`); `led_power_w = v_total * real_current_a`; `supply_power_w = v_supply * real_current_a`; `efficiency = v_total / v_supply`.
Units: volt, volt, ampere, count give ohm, ohm, ampere, watt, watt, watt and a ratio.
Steps: check `leds_in_series` from 1 to 1000; check the three numbers; check that `v_total` is below `v_supply`; then the values above.
Take a resistor with a power rating of at least two times `resistor_power_w`: this is a habit, not a number from a source.

Derivation: Ohm's law gives the current of the series circuit as the voltage across the resistor over its resistance; the power of a part is its voltage times the current; the LEDs in series share one current, so their voltages add.

## divider_from_e_series

Calculates the two resistors of a voltage divider from an E series and the real result, as a `DividerChoice` with eight fields.
`divider_best_pair(v_out / v_in, series, total_min, total_max)` selects `r_top` (input to output) and `r_bottom` (output to ground).
`real_v_out = v_in r_bottom / (r_top + r_bottom)` (see `voltage_divider`); `error_percent = 100 (real_v_out / v_out - 1)`; `current_a = v_in / (r_top + r_bottom)`;
`power_top_w = current_a^2 r_top` and `power_bottom_w = current_a^2 r_bottom` (see `power_from_current`); `source_resistance_ohm = r_top r_bottom / (r_top + r_bottom)` (see `parallel`): the resistance that a load sees.
Units: volt, volt, series, ohm, ohm give ohm, ohm, volt, percent, ampere, watt, watt, ohm.
Steps: check `v_in` above 0 and `v_out` above 0 and below `v_in`; select the pair (the error names `total_min` when no pair has a total in the range); then the values above.
The result is without a load. A load of ten times `source_resistance_ohm` lowers the output by about 9 %; use `voltage_divider_loaded` for the exact value. A divider is not a power supply.
There is no `_u` form, because the pair is a step function of the ratio. For a measured input use `voltage_divider_u` with the selected resistors and the standard deviation of their tolerance (see `tolerance`).

Derivation: the same current flows through both resistors, so the output is the share of `r_bottom` in the total; the load sees the two resistors in parallel from the output node.

## wire_voltage_drop

Calculates the drop of a cable as a `WireVoltageDrop` with five fields. `resistance_ohm = resistivity_ohm_m * length_m / (area_mm2 * 1e-6)` for one conductor (see `wire_resistance`);
`drop_v = k I R` with `k = 2` for `TwoWire` (go and return) or `k = sqrt(3)` for `ThreePhase` (balanced, resistive load, `v_supply` between the lines); `drop_percent = 100 drop_v / v_supply`;
`load_voltage_v = v_supply - drop_v`; `loss_w = 2 I^2 R` or `3 I^2 R`.
Units: ampere, metre (one way), square millimetre, ohm metre, volt give ohm, volt, percent, volt, watt.
Steps: check the five numbers; calculate the resistance; the drop must be less than `v_supply`, else the error names `length_m`.
There is no reactance and no temperature rise; the caller gives the resistivity for the metal and the temperature.

Derivation: Ohm's law gives the voltage across a conductor as `I R`. In a two-wire circuit the current goes through two conductors. In a balanced three-phase circuit the voltage between two lines drops by `sqrt(3) I R`, and the three conductors lose `3 I^2 R`.
