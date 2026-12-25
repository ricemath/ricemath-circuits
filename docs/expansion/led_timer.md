# LED, timer, amplifier and decibel: what is not given

- `timer_555_parts` and `adc_code` have no `_u` or `_propagate` form: the result is a step function of the input.
- `adc_voltage` has `_u` and `_propagate` for `v_ref` only; `code` and `bits` are whole numbers.
- The functions have no `_with` form: this library has no settings record.
- `opamp_output_difference` is `gain (v_plus - v_minus)`: the result is not limited to the supply voltage.
- Not in this task: finite open-loop gain, input offset, slew rate and LED colour tables.
