# Functions

**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)

## In plain words

This library helps you choose electronic parts and calculate how a [circuit](https://en.wikipedia.org/wiki/Electrical_network) behaves.
It also carries the spread in measured inputs, called [uncertainty](https://en.wikipedia.org/wiki/Measurement_uncertainty), into results.

**What you can do with it:**

- Choose a [standard part](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers) with [`nearest_e_series`](#nearest_e_series) or a pair with [`resistor_best_pair`](#resistor_best_pair).
- Read [part markings](https://en.wikipedia.org/wiki/Electronic_color_code) with [`resistor_from_colors`](#resistor_from_colors) and [`capacitor_from_mark`](#capacitor_from_mark).
- Check a [voltage split](https://en.wikipedia.org/wiki/Voltage_divider) with [`voltage_divider_loaded`](#voltage_divider_loaded).
- Plan a [filter](https://en.wikipedia.org/wiki/Electronic_filter) with [`rc_pair_for_cutoff`](#rc_pair_for_cutoff) and check it with [`rc_lowpass_gain`](#rc_lowpass_gain).
- Choose a [light-emitting diode](https://en.wikipedia.org/wiki/Light-emitting_diode)'s [resistor](https://en.wikipedia.org/wiki/Resistor) with [`led_resistor`](#led_resistor).
- Choose [timer](https://en.wikipedia.org/wiki/555_timer_IC) parts with [`timer_555_parts`](#timer_555_parts) and check them with [`timer_555_astable`](#timer_555_astable).
- Convert a signal ratio to [decibels](https://en.wikipedia.org/wiki/Decibel) with [`db_from_amplitude_ratio`](#db_from_amplitude_ratio).

**Who uses it:**

- Electronics engineers choose parts for a [sensor](https://en.wikipedia.org/wiki/Sensor) input circuit.
- Repair technicians read resistor bands and check replacement values.
- Test engineers estimate how part [tolerances](https://en.wikipedia.org/wiki/Engineering_tolerance) affect a measured output.
- Electronics teachers compare calculated values with standard parts.

**Main topics:**

- [Electronic components](https://en.wikipedia.org/wiki/Electronic_component): read markings and choose available part values.
- [Resistor circuits](https://en.wikipedia.org/wiki/Resistor): combine parts and split voltage or current.
- [Electronic filters](https://en.wikipedia.org/wiki/Electronic_filter): check which changing signals pass through a circuit.
- [Resonance](https://en.wikipedia.org/wiki/Electrical_resonance): find where stored electric and magnetic energy exchange.
- [Timer circuits](https://en.wikipedia.org/wiki/555_timer_IC): choose parts for repeated pulses or a single pulse.
- [Amplifiers](https://en.wikipedia.org/wiki/Operational_amplifier): calculate signal gain and bandwidth.
- [Signal measurement](https://en.wikipedia.org/wiki/Decibel): convert ratios and power levels for comparison.
- [Wire sizes](https://en.wikipedia.org/wiki/American_wire_gauge): convert gauge to wire dimensions and calculate resistance.
- [Analog-to-digital conversion](https://en.wikipedia.org/wiki/Analog-to-digital_converter): relate input voltage to a converter code.
- [Batteries](https://en.wikipedia.org/wiki/Electric_battery): estimate ideal duration from charge capacity and current.
- [Measurement uncertainty](https://en.wikipedia.org/wiki/Measurement_uncertainty): track the spread in results from uncertain inputs.

## Words to know

The links here are reading aids.
The existing function entries below give the formulas, limits and sources.

- [Circuit](https://en.wikipedia.org/wiki/Electrical_network): connected electrical parts carry or control current.
- [Voltage](https://en.wikipedia.org/wiki/Voltage): a difference in electric potential drives current.
- [Current](https://en.wikipedia.org/wiki/Electric_current): electric charge flows through a part.
- [Resistance](https://en.wikipedia.org/wiki/Electrical_resistance_and_conductance): a part opposes current and turns electrical energy into heat.
- [Resistor](https://en.wikipedia.org/wiki/Resistor): a part provides a chosen resistance.
- [Capacitance](https://en.wikipedia.org/wiki/Capacitance): charge stored per voltage difference describes a capacitor.
- [Inductance](https://en.wikipedia.org/wiki/Inductance): changing current produces a voltage through a magnetic field.
- [Units](https://en.wikipedia.org/wiki/International_System_of_Units): ohm, volt, ampere, watt, farad and henry measure resistance, voltage, current, power, capacitance and inductance.
- [Power](https://en.wikipedia.org/wiki/Electric_power): electrical energy transfers per unit time.
- [Energy](https://en.wikipedia.org/wiki/Energy): a system can store an amount that it later transfers as work or heat.
- [Tolerance](https://en.wikipedia.org/wiki/Engineering_tolerance): a part's stated value allows a specified amount of variation.
- [Uncertainty](https://en.wikipedia.org/wiki/Measurement_uncertainty): a result has a spread because its inputs are not known exactly.
- [Standard deviation](https://en.wikipedia.org/wiki/Standard_deviation): a number describes the spread around a mean value.
- [Uniform distribution](https://en.wikipedia.org/wiki/Continuous_uniform_distribution): equal-width intervals within the allowed range have equal probability.
- [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers): a set spaces preferred part values across each factor of ten.
- [Mantissa](https://en.wikipedia.org/wiki/Scientific_notation): the significant digits combine with a power of ten to give a value.
- [Decade](https://en.wikipedia.org/wiki/Decade_(log_scale)): a range spans a factor of ten.
- [Colour code](https://en.wikipedia.org/wiki/Electronic_color_code): coloured bands identify a part's value and other properties.
- [Temperature coefficient](https://en.wikipedia.org/wiki/Temperature_coefficient): a quantity changes with temperature at a stated rate.
- [ppm](https://en.wikipedia.org/wiki/Parts-per_notation): parts per million expresses a small proportion.
- [Kelvin](https://en.wikipedia.org/wiki/Kelvin): the symbol K denotes the unit of thermodynamic temperature.
- [American wire gauge](https://en.wikipedia.org/wiki/American_wire_gauge): a gauge number describes a wire's diameter.
- [Resistivity](https://en.wikipedia.org/wiki/Electrical_resistivity_and_conductivity): a material property relates wire resistance to length and area.
- [Series and parallel](https://en.wikipedia.org/wiki/Series_and_parallel_circuits): parts share a current path or connect across the same nodes.
- [Voltage divider](https://en.wikipedia.org/wiki/Voltage_divider): connected parts split an input voltage.
- [Current divider](https://en.wikipedia.org/wiki/Current_divider): connected branches split an input current.
- [Load](https://en.wikipedia.org/wiki/Electrical_load): a connected circuit draws current from an output.
- [Reactance](https://en.wikipedia.org/wiki/Electrical_reactance): capacitors and inductors oppose changing current while storing energy.
- [Impedance](https://en.wikipedia.org/wiki/Electrical_impedance): resistance and reactance together describe opposition to a changing signal.
- [Real and imaginary parts](https://en.wikipedia.org/wiki/Complex_number): two coordinates describe a complex value such as impedance.
- [Magnitude](https://en.wikipedia.org/wiki/Absolute_value): the size of a complex value ignores its direction.
- [Frequency](https://en.wikipedia.org/wiki/Frequency): a repeating signal completes cycles at a rate measured in hertz.
- [Phase](https://en.wikipedia.org/wiki/Phase_(waves)): a position within a signal's cycle describes its timing relative to another signal.
- [Radian](https://en.wikipedia.org/wiki/Radian): an angle unit expresses phase without degrees.
- [Time constant](https://en.wikipedia.org/wiki/Time_constant): a time scale describes how quickly a circuit settles.
- [Cutoff frequency](https://en.wikipedia.org/wiki/Cutoff_frequency): a frequency marks a filter's pass-band boundary.
- [Low-pass filter](https://en.wikipedia.org/wiki/Low-pass_filter): a circuit passes slower changes more readily than faster changes.
- [High-pass filter](https://en.wikipedia.org/wiki/High-pass_filter): a circuit passes faster changes more readily than slower changes.
- [Resonance](https://en.wikipedia.org/wiki/Electrical_resonance): stored electric and magnetic energy exchange at a characteristic frequency.
- [Quality factor](https://en.wikipedia.org/wiki/Q_factor): a number describes how sharply a circuit resonates.
- [Bandwidth](https://en.wikipedia.org/wiki/Bandwidth_(signal_processing)): a frequency interval describes the useful span of a response.
- [Gain](https://en.wikipedia.org/wiki/Gain_(electronics)): an output signal size divided by its input size describes amplification.
- [Operational amplifier](https://en.wikipedia.org/wiki/Operational_amplifier): an amplifier responds to the voltage difference between its inputs.
- [LED](https://en.wikipedia.org/wiki/Light-emitting_diode): a diode emits light when current flows through it.
- [555 timer](https://en.wikipedia.org/wiki/555_timer_IC): a timer circuit makes repeated pulses in astable mode or one pulse in monostable mode.
- [Duty cycle](https://en.wikipedia.org/wiki/Duty_cycle): a fraction of each period describes how long a pulse stays high.
- [Decibel](https://en.wikipedia.org/wiki/Decibel): a logarithmic unit expresses a ratio of powers or signal amplitudes.
- [dBm](https://en.wikipedia.org/wiki/DBm): a power level uses a milliwatt as its reference.
- [Analog-to-digital converter](https://en.wikipedia.org/wiki/Analog-to-digital_converter): a converter assigns a discrete code to an input voltage.
- [Bit](https://en.wikipedia.org/wiki/Bit): a binary digit contributes to a converter's code range.
- [Battery capacity](https://en.wikipedia.org/wiki/Ampere-hour): charge capacity is often stated in ampere-hours.
- [Derivative](https://en.wikipedia.org/wiki/Derivative): a rate describes how an output changes with one input.
- [Gradient](https://en.wikipedia.org/wiki/Gradient): the derivatives of one output are collected for all its inputs.
- [Jacobian](https://en.wikipedia.org/wiki/Jacobian_matrix_and_determinant): a table collects derivatives for several outputs and inputs.
- [Correlation](https://en.wikipedia.org/wiki/Correlation): quantities vary together rather than independently.
- [Step function](https://en.wikipedia.org/wiki/Step_function): an output jumps between discrete values.
- [Logarithm](https://en.wikipedia.org/wiki/Logarithm): an inverse of exponentiation describes ratios on an additive scale.
- [Exponential function](https://en.wikipedia.org/wiki/Exponential_function): a quantity changes at a rate proportional to its current value.
- [Period](https://en.wikipedia.org/wiki/Periodic_function): a time interval separates successive repetitions of a signal.
- [Forward voltage](https://en.wikipedia.org/wiki/Diode): a conducting diode has a voltage drop across it.
- [Noise gain](https://en.wikipedia.org/wiki/Operational_amplifier): an amplifier circuit's gain for input voltage noise sets the bandwidth estimate used here.
- [Inverting amplifier](https://en.wikipedia.org/wiki/Operational_amplifier): an amplifier reverses the sign of a signal in the inverting connection and preserves it in the noninverting connection.
- [SI prefixes](https://en.wikipedia.org/wiki/Metric_prefix): prefixes such as pico, nano, micro and milli scale a unit by powers of ten.
- [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty): input spreads and derivatives determine an output spread.
- [Independent inputs](https://en.wikipedia.org/wiki/Independence_(probability_theory)): knowing one input does not change the probability distribution of another.
- [Overflow](https://en.wikipedia.org/wiki/Arithmetic_overflow): a calculation exceeds the number range its representation can hold.
- [Clipping](https://en.wikipedia.org/wiki/Clipping_(signal_processing)): an output stops following its calculated value when it reaches a limit.
- [Square root](https://en.wikipedia.org/wiki/Square_root): `sqrt` finds a nonnegative value whose square gives its nonnegative argument.
- [Pi](https://en.wikipedia.org/wiki/Pi): the circle constant relates a circumference to its diameter.
- [Fraction](https://en.wikipedia.org/wiki/Fraction): a numerator divided by a denominator represents a ratio exactly.
- [Reciprocal](https://en.wikipedia.org/wiki/Multiplicative_inverse): the inverse of a nonzero value multiplies it to give unity.
- [Relative error](https://en.wikipedia.org/wiki/Approximation_error): an error is compared with the size of the target value.

## How the parts fit together

- **Choose parts:** calculate an ideal value with [`led_resistor`](#led_resistor), then choose an available value with [`e_series_above`](#e_series_above) or [`nearest_e_series`](#nearest_e_series).
- **Read parts:** use [`resistor_from_colors`](#resistor_from_colors) or [`resistor_from_mark`](#resistor_from_mark), then pass the resistance to [`series`](#series) or [`parallel`](#parallel).
- **Track variation:** turn a part value into a measured number with [`tolerance`](#tolerance), then use the receiving function's `_u` form.
- **Check a divider:** choose parts with [`divider_best_pair`](#divider_best_pair), check [`voltage_divider`](#voltage_divider), then use [`voltage_divider_loaded`](#voltage_divider_loaded) when a load draws current.
- **Check wire:** convert gauge with [`awg_area_mm2`](#awg_area_mm2), convert the area to square metres, then call [`wire_resistance`](#wire_resistance).
- **Plan a filter:** choose parts with [`rc_pair_for_cutoff`](#rc_pair_for_cutoff), check [`rc_cutoff_hz`](#rc_cutoff_hz), then calculate [`rc_lowpass_gain`](#rc_lowpass_gain) and [`rc_lowpass_phase_rad`](#rc_lowpass_phase_rad).
- **Check resonance:** find [`lc_resonance_hz`](#lc_resonance_hz), calculate the appropriate [`quality_factor_series`](#quality_factor_series) or [`quality_factor_parallel`](#quality_factor_parallel), then pass frequency and quality factor to [`bandwidth_hz`](#bandwidth_hz).
- **Plan pulses:** choose resistors with [`timer_555_parts`](#timer_555_parts), then check them with [`timer_555_astable`](#timer_555_astable); use [`timer_555_monostable`](#timer_555_monostable) for a single pulse.
- **Measure signals:** choose [`opamp_gain_noninverting`](#opamp_gain_noninverting) or [`opamp_gain_inverting`](#opamp_gain_inverting) for a resistor-set gain; use [`db_from_amplitude_ratio`](#db_from_amplitude_ratio) to express a gain's magnitude in decibels.
- **Convert and estimate:** use [`adc_code`](#adc_code) to model a converter and [`adc_voltage`](#adc_voltage) to read the lower edge of a code; use [`battery_life_h`](#battery_life_h) for an ideal duration from capacity and current.

![Call map: choose resistor or filter parts, check their circuit values, then calculate power or filter response](../images/circuits-call-map.svg)

## Parts, markings and wire

Each line: the plain call first, then the forms with uncertainty (`_u`, `_propagate`). Units of a value: any unit of the
part (ohm, farad, henry); valid values are 1e-12 to 1e15. This library has no settings record, so there is no `_with` form.
See [numbers with an uncertainty](../guide/numbers-with-an-uncertainty.md) for the meaning of these forms.

## Number types

Each function `name` takes `f64`; `name_f32` takes `f32` and rounds one time; `name_u` takes measured numbers; and `name_ratio` takes integers and exact ratios. A ratio result is exact when its calculation fits the exact fraction type. A 64-bit integer that `f64` cannot hold is an error. The full list is in `docs/number-forms.tsv`. For example, `led_resistor(5.0, 2.0, 0.02)` gives `150`, `led_resistor_f32(5.0, 2.0, 0.02)` gives `150`, `led_resistor_u(...)` gives an uncertain result, and `led_resistor_ratio(5, 2, (2, 100))` gives `150/1`.

### `identity`

<a id="identity_u"></a>

- `identity(value)`: returns the input unchanged, including signed zero and non-finite values. `identity_u(value)` returns the measured input with the same standard deviation (derivative 1), with no warning or error. Its Rust documentation has a tested example.

**How it fits:** Use this to pass a value through unchanged. Use [`tolerance`](#tolerance) to give a part a standard deviation under the [uniform distribution](https://en.wikipedia.org/wiki/Continuous_uniform_distribution) model.

### `tolerance`

- `tolerance(value, percent)`: a part with a tolerance as a `Measured` number. Rule: uniform distribution, standard deviation `percent / 100 * |value| / sqrt(3)`. Errors: `value` or `percent` not finite, `percent` negative.

**How it fits:** Use this before a receiving function's `_u` form, such as `voltage_divider_u` beside [`voltage_divider`](#voltage_divider). The [uniform distribution](https://en.wikipedia.org/wiki/Continuous_uniform_distribution) model turns a tolerance into a standard deviation.

### `e_series_values`

- `e_series_values(series)`: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.

**How it fits:** Use these preferred digits when inspecting a series; use [`nearest_e_series`](#nearest_e_series) to choose a scaled part value. The [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers) groups the choices.

### `nearest_e_series`

- `nearest_e_series(value, series)`: the series value nearest by ratio. Forms: `nearest_e_series_u`, `nearest_e_series_propagate`. Errors: `value` out of range.

**How it fits:** Use this after [`led_resistor`](#led_resistor) to choose a nearby part. Use [`e_series_above`](#e_series_above) or [`e_series_below`](#e_series_below) when the direction matters; these use [preferred numbers](https://en.wikipedia.org/wiki/Preferred_number).

### `e_series_below`

- `e_series_below(value, series)`: the largest series value at most `value`. Forms: `e_series_below_u`, `e_series_below_propagate`.

**How it fits:** Use this instead of [`nearest_e_series`](#nearest_e_series) when the chosen value must not exceed the target. Use [`e_series_above`](#e_series_above) for the other direction in the [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers).

### `e_series_above`

- `e_series_above(value, series)`: the smallest series value at least `value`. Forms: `e_series_above_u`, `e_series_above_propagate`.

**How it fits:** Use this after [`led_resistor`](#led_resistor) when rounding must not reduce the calculated resistance. Check power with [`power_from_voltage`](#power_from_voltage) using the chosen value; the [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers) supplies the candidates.

### `is_e_series`

- `is_e_series(value, series)`: true when `value` is a series value in some decade.

**How it fits:** Use this to check a candidate before choosing it with [`nearest_e_series`](#nearest_e_series). It checks membership in the [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers).

### `series_tolerance_percent`

- `series_tolerance_percent(series)`: usual tolerance in percent (E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; E3 gives an error because no free source gives its value; data in `spec/e_series.tsv`).

**How it fits:** Pass the returned percentage and a part value to [`tolerance`](#tolerance). This connects the [E series](https://en.wikipedia.org/wiki/E_series_of_preferred_numbers) with the uncertainty model.

### `resistor_from_colors`

- `resistor_from_colors(bands)`: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in `spec/color_codes.tsv`. The sixth band black, green, blue, violet or grey gives an error (no free source gives its value). Errors: `bands`.

**How it fits:** Read the resistance before calling [`voltage_divider`](#voltage_divider), and pass its tolerance to [`tolerance`](#tolerance). Use [`resistor_color_code`](#resistor_color_code) for the reverse [colour-code](https://en.wikipedia.org/wiki/Electronic_color_code) operation.

### `resistor_color_code`

- `resistor_color_code(value, tolerance_percent, bands, out)`: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: `_u`, `_propagate` (a step function: derivative 0, `Unavailable` when the colours change within 2 standard deviations). Errors: `value`, `tolerance_percent`, `bands`, `out`. Not given: 6 bands (no temperature argument).

**How it fits:** Use this after choosing a value with [`nearest_e_series`](#nearest_e_series), when that value has the requested band representation. Check the [colour code](https://en.wikipedia.org/wiki/Electronic_color_code) with [`resistor_from_colors`](#resistor_from_colors).

### `resistor_from_mark`

- `resistor_from_mark(text)`: ohm from `472`, `4702`, `4R7`, `4K7`, `4M7`. Errors: `text`.

**How it fits:** Pass the resistance to [`series`](#series), [`parallel`](#parallel) or a divider. Use [`resistor_from_colors`](#resistor_from_colors) instead when the part uses a [colour code](https://en.wikipedia.org/wiki/Electronic_color_code).

### `capacitor_from_mark`

- `capacitor_from_mark(text)`: picofarad from `47`, `104`, `4n7`, `4p7`, `4u7`. Errors: `text`.

**How it fits:** Convert the result from picofarads to farads before [`rc_cutoff_hz`](#rc_cutoff_hz) or [`capacitor_energy_j`](#capacitor_energy_j). The marking describes a [capacitor](https://en.wikipedia.org/wiki/Capacitor).

### `awg_diameter_mm`

<a id="awg_area_mm2"></a>

- `awg_diameter_mm(gauge)`, `awg_area_mm2(gauge)`: gauge -3 (4/0) to 60; 1/0 is 0. Errors: `gauge`.

**How it fits:** Use the area for [`wire_resistance`](#wire_resistance) after converting square millimetres to square metres. Use [`awg_from_diameter_mm`](#awg_from_diameter_mm) for the reverse [American wire gauge](https://en.wikipedia.org/wiki/American_wire_gauge) conversion.

### `awg_from_diameter_mm`

- `awg_from_diameter_mm(diameter_mm)`: the fractional gauge. Forms: `_u`, `_propagate` (derivative -39 / (ln 92 * d)). Errors: `diameter_mm`.

**How it fits:** Use this when a measured diameter must be expressed as [American wire gauge](https://en.wikipedia.org/wiki/American_wire_gauge). Use [`awg_diameter_mm`](#awg_diameter_mm) for the reverse conversion.

### `wire_resistance`

- `wire_resistance(length_m, area_m2, resistivity_ohm_m)`: rho L / A, the resistivity is an argument. Forms: `_u`, `_propagate` (gradient R/L, -R/A, R/rho). Errors: each argument.

**How it fits:** Use this after [`awg_area_mm2`](#awg_area_mm2), with the area converted to square metres. Pass the resistance to [`ohms_law_voltage`](#ohms_law_voltage) to check the wire's voltage drop using [Ohm's law](https://en.wikipedia.org/wiki/Ohm%27s_law).

The `_u` and `_propagate` forms of the three step functions have a derivative of 0. Within two standard deviations of a
step the result is `Unavailable`. Each function has a tested example in its doc comment (`cargo test --doc`).

## Networks, dividers and the best pair

Units: ohm, volt, ampere, watt, farad. Each function with a real input has `name`, `name_u` and `name_propagate`,
except where a line says otherwise. All forms refuse a value that is not finite and name the argument; each doc
comment has a tested example.


### `ohms_law_voltage`

- `ohms_law_voltage(current, resistance)`: I R (V). Errors: `current`, `resistance` (not negative).

**How it fits:** Use this after [`wire_resistance`](#wire_resistance) to calculate voltage drop. Use [`ohms_law_current`](#ohms_law_current) or [`ohms_law_resistance`](#ohms_law_resistance) to solve [Ohm's law](https://en.wikipedia.org/wiki/Ohm%27s_law) for a different quantity.

### `ohms_law_current`

- `ohms_law_current(voltage, resistance)`: V / R (A). Errors: `resistance` above 0.

**How it fits:** Use this after finding an equivalent resistance with [`series`](#series) or [`parallel`](#parallel). Use [`ohms_law_voltage`](#ohms_law_voltage) when voltage is the unknown in [Ohm's law](https://en.wikipedia.org/wiki/Ohm%27s_law).

### `ohms_law_resistance`

- `ohms_law_resistance(voltage, current)`: V / I (ohm). Errors: `current` above 0.

**How it fits:** Use this to infer resistance from voltage and current before choosing a value with [`nearest_e_series`](#nearest_e_series). Use [`ohms_law_current`](#ohms_law_current) to solve [Ohm's law](https://en.wikipedia.org/wiki/Ohm%27s_law) for current instead.

### `power_from_voltage`

<a id="power_from_current"></a>

- `power_from_voltage(voltage, resistance)`: V^2 / R (W). `power_from_current(current, resistance)`: I^2 R (W).

**How it fits:** Use either form after [`series`](#series) or [`parallel`](#parallel), with the voltage across or current through that equivalent resistance. Choose the form matching the known quantity when calculating [electric power](https://en.wikipedia.org/wiki/Electric_power).

### `series`

<a id="parallel"></a>

<a id="capacitors_series"></a>

<a id="capacitors_parallel"></a>

- `series(values)`, `parallel(values)`, `capacitors_series(values)`, `capacitors_parallel(values)`: sum, or one over the sum of the reciprocals. A slice has a `_u` form (independent inputs) and no `_propagate` form (`spec/uncertainty.md` section 2). Errors: `values`.

**How it fits:** Pass an equivalent resistance to [`ohms_law_current`](#ohms_law_current), or an equivalent capacitance to [`rc_time_constant`](#rc_time_constant). Choose the function matching the part type and its [series or parallel connection](https://en.wikipedia.org/wiki/Series_and_parallel_circuits).

### `parallel_exact`

- `parallel_exact(values)`: integers in, the exact parallel value as `(numerator, denominator)` in lowest terms; an error on 0, an empty slice or an overflow of `u64`. Example: `[2, 3]` gives `(6, 5)`.

**How it fits:** Use this instead of [`parallel`](#parallel) when integer inputs and an exact [fraction](https://en.wikipedia.org/wiki/Fraction) are needed. Use [`parallel`](#parallel) for real-valued inputs.

### `voltage_divider`

- `voltage_divider(v_in, r_top, r_bottom)`: v_in r_bottom / (r_top + r_bottom).

**How it fits:** Use this after [`divider_best_pair`](#divider_best_pair) to check the chosen parts. Use [`voltage_divider_loaded`](#voltage_divider_loaded) when a load changes the [voltage divider](https://en.wikipedia.org/wiki/Voltage_divider).

### `voltage_divider_loaded`

- `voltage_divider_loaded(v_in, r_top, r_bottom, r_load)`: the divider with a load across `r_bottom`.

**How it fits:** Use this in place of [`voltage_divider`](#voltage_divider) when the output drives a load. Its [voltage divider](https://en.wikipedia.org/wiki/Voltage_divider) includes the load in parallel with the bottom resistor, as in [`parallel`](#parallel).

### `current_divider`

- `current_divider(i_in, r_branch, r_other)`: the current in `r_branch`: i_in r_other / (r_branch + r_other).

**How it fits:** Use [`parallel`](#parallel) to find the branches' equivalent resistance when checking the whole circuit. Use [`voltage_divider`](#voltage_divider) when splitting voltage rather than using a [current divider](https://en.wikipedia.org/wiki/Current_divider).

### `divider_best_pair`

- `divider_best_pair(ratio, series, total_min, total_max)`: `(r_top, r_bottom)` of the series with the smallest relative error of `r_bottom / (r_top + r_bottom)` and a total in range; an equal error takes the smaller total. No `_u` or `_propagate` form (a step function; see `docs/expansion/networks.md`).

**How it fits:** Pass the returned top and bottom resistors to [`voltage_divider`](#voltage_divider). Then check [`voltage_divider_loaded`](#voltage_divider_loaded) if the [voltage divider](https://en.wikipedia.org/wiki/Voltage_divider) drives a load.

### `resistor_best_pair`

- `resistor_best_pair(value, series)`: one part, two in series or two in parallel; the result is a `ResistorPair` (`kind`, `first`, `second`, `value`). An equal error takes fewer parts. No `_u` or `_propagate` form.

**How it fits:** Use this instead of [`nearest_e_series`](#nearest_e_series) when a pair may improve the match. Check the returned connection with [`series`](#series) or [`parallel`](#parallel), following [series and parallel circuits](https://en.wikipedia.org/wiki/Series_and_parallel_circuits).

### `wheatstone_voltage`

<a id="wheatstone_unknown"></a>

- `wheatstone_voltage(v_in, r1, r2, r3, r4)`: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. `wheatstone_unknown(r1, r2, r3)`: r2 r3 / r1.

**How it fits:** Use `wheatstone_unknown` to find a balancing resistance, then check it with `wheatstone_voltage`. Each side acts as a [`voltage_divider`](#voltage_divider) in a [bridge circuit](https://en.wikipedia.org/wiki/Bridge_circuit).

### `delta_to_wye`

<a id="wye_to_delta"></a>

- `delta_to_wye(r_ab, r_bc, r_ca)` and `wye_to_delta(r_a, r_b, r_c)`: three results. The `_u` forms give three `Uncertain` numbers; the `_propagate` forms give a `PropagatedSet` with the Jacobian (the results are correlated).

**How it fits:** Use either direction to simplify a [Y–Δ network](https://en.wikipedia.org/wiki/Y%E2%80%93%CE%94_transform) before combining resistors with [`series`](#series) or [`parallel`](#parallel). Use the other direction when the opposite connection is easier to reduce.

### `reactance_capacitor`

<a id="reactance_inductor"></a>

- `reactance_capacitor(frequency_hz, capacitance_f)`: 1 / (2 pi f C) in ohm. `reactance_inductor(frequency_hz, inductance_h)`: 2 pi f L in ohm.

**How it fits:** Use these to inspect the separate [reactances](https://en.wikipedia.org/wiki/Electrical_reactance). Use [`impedance_rlc_series`](#impedance_rlc_series) or [`impedance_rlc_parallel`](#impedance_rlc_parallel) for the combined circuit.

### `impedance_rlc_series`

<a id="impedance_rlc_parallel"></a>

- `impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)` and `impedance_rlc_parallel(...)`: an `Impedance` with `real`, `imag`, `magnitude` (ohm) and `phase_rad`. At resonance the series impedance is `r`. The `_u` forms give four `Uncertain` numbers (real, imag, magnitude, phase); the `_propagate` forms give a `PropagatedSet` with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

**How it fits:** Use [`lc_resonance_hz`](#lc_resonance_hz) to choose a frequency of interest, then call the function matching the connection. These return [impedance](https://en.wikipedia.org/wiki/Electrical_impedance), including magnitude and phase, rather than only a reactance.

### `rc_time_constant`

<a id="rl_time_constant"></a>

- `rc_time_constant(r, c)`: R C in second. `rl_time_constant(inductance_h, r)`: L / R.

**How it fits:** Use the RC result to understand the time scale of [`rc_charge_voltage`](#rc_charge_voltage) or [`rc_discharge_voltage`](#rc_discharge_voltage). Use the RL form for an inductor and resistor; both describe a [time constant](https://en.wikipedia.org/wiki/Time_constant).

### `rc_charge_voltage`

<a id="rc_discharge_voltage"></a>

<a id="rc_time_to_voltage"></a>

- `rc_charge_voltage(v_in, r, c, time_s)`: v_in (1 - exp(-t / (R C))). `rc_discharge_voltage(v_start, r, c, time_s)`: v_start exp(-t / (R C)). `rc_time_to_voltage(v_in, r, c, v_target)`: the time to charge from 0 V to `v_target`, -R C ln(1 - v_target / v_in); `v_target` must be below `v_in` in magnitude.

**How it fits:** Use [`rc_time_constant`](#rc_time_constant) to inspect the settling time scale before calculating a voltage. Use `rc_time_to_voltage` instead when the target voltage is known; these are [RC circuit](https://en.wikipedia.org/wiki/RC_circuit) calculations.

### `rc_cutoff_hz`

<a id="rl_cutoff_hz"></a>

- `rc_cutoff_hz(r, c)`: 1 / (2 pi R C). `rl_cutoff_hz(r, inductance_h)`: R / (2 pi L).

**How it fits:** Use [`rc_pair_for_cutoff`](#rc_pair_for_cutoff) first when selecting parts, then check the RC cutoff here. Follow with [`rc_lowpass_gain`](#rc_lowpass_gain) or [`rc_highpass_gain`](#rc_highpass_gain) to inspect the response around the [cutoff frequency](https://en.wikipedia.org/wiki/Cutoff_frequency).

### `rc_lowpass_gain`

<a id="rc_highpass_gain"></a>

<a id="rc_lowpass_phase_rad"></a>

<a id="rc_highpass_phase_rad"></a>

- `rc_lowpass_gain(frequency_hz, r, c)` and `rc_highpass_gain(...)`: the gain, 1 / sqrt(2) at the cutoff. `rc_lowpass_phase_rad(...)` (0 to -pi/2) and `rc_highpass_phase_rad(...)` (pi/2 to 0).

**How it fits:** Use these after [`rc_cutoff_hz`](#rc_cutoff_hz) to inspect gain and phase at a chosen frequency. Choose the [low-pass](https://en.wikipedia.org/wiki/Low-pass_filter) or [high-pass](https://en.wikipedia.org/wiki/High-pass_filter) response for the output connection.

### `lc_resonance_hz`

<a id="quality_factor_series"></a>

<a id="quality_factor_parallel"></a>

<a id="bandwidth_hz"></a>

- `lc_resonance_hz(inductance_h, capacitance_f)`: 1 / (2 pi sqrt(L C)). `quality_factor_series(r, inductance_h, capacitance_f)`: sqrt(L / C) / R. `quality_factor_parallel(...)`: R sqrt(C / L). `bandwidth_hz(center_hz, q)`: center_hz / q.

**How it fits:** Pass the resonant frequency and the chosen connection's quality factor to `bandwidth_hz`. Use [`impedance_rlc_series`](#impedance_rlc_series) or [`impedance_rlc_parallel`](#impedance_rlc_parallel) to inspect the [resonance](https://en.wikipedia.org/wiki/Electrical_resonance).

### `capacitor_energy_j`

<a id="inductor_energy_j"></a>

- `capacitor_energy_j(capacitance_f, voltage)`: C V^2 / 2. `inductor_energy_j(inductance_h, current)`: L I^2 / 2.

**How it fits:** Use the capacitor form after [`rc_charge_voltage`](#rc_charge_voltage) when the voltage is known. Use the inductor form when current is known; both calculate [stored energy](https://en.wikipedia.org/wiki/Energy).

### `rc_pair_for_cutoff`

- `rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f)`: `(r, c)` of the series with the smallest relative error of the cutoff and `c` in range; an equal error takes the smaller `c`, then the smaller `r`. No `_u` or `_propagate` form (a step function; see `docs/expansion/reactance.md`).

**How it fits:** Pass the returned parts to [`rc_cutoff_hz`](#rc_cutoff_hz) to check their actual cutoff. Then use [`rc_lowpass_gain`](#rc_lowpass_gain) or [`rc_highpass_gain`](#rc_highpass_gain) to check the [filter](https://en.wikipedia.org/wiki/Electronic_filter) response.

### `led_resistor`

<a id="led_resistor_power_w"></a>

- `led_resistor(v_supply, v_forward, current_a)`: (v_supply - v_forward) / current_a, in ohm. Example: `led_resistor(5.0, 2.0, 0.02)` is 150. `led_resistor_power_w(...)`: the heat in the resistor, in watt. Errors: `v_supply` not above `v_forward`, `current_a` not above 0.

**How it fits:** Choose an available resistance with [`e_series_above`](#e_series_above) after calculating the ideal value. `led_resistor_power_w` checks heat for the supplied voltage drop and current; use [`power_from_voltage`](#power_from_voltage) with the chosen resistance to recalculate [electric power](https://en.wikipedia.org/wiki/Electric_power).

### `timer_555_astable`

<a id="timer_555_monostable"></a>

<a id="timer_555_parts"></a>

- `timer_555_astable(ra, rb, c)`: `Astable555` with `time_high_s` ln 2 (ra + rb) c, `time_low_s` ln 2 rb c, `period_s` (the sum), `frequency_hz` and `duty` (above 1/2). `_u` and `_propagate` give five results. `timer_555_monostable(r, c)`: ln 3 r c. `timer_555_parts(frequency_hz, duty, series, c)`: `(ra, rb)` of the series nearest to the ideal values, for a duty above 1/2 and below 1; no `_u` form (a step function).

**How it fits:** Pass the resistors from [`timer_555_parts`](#timer_555_parts) to [`timer_555_astable`](#timer_555_astable) to check the resulting pulses. Use [`timer_555_monostable`](#timer_555_monostable) instead for a single pulse from a [555 timer](https://en.wikipedia.org/wiki/555_timer_IC).

### `opamp_gain_inverting`

<a id="opamp_gain_noninverting"></a>

<a id="opamp_output_difference"></a>

<a id="opamp_bandwidth_hz"></a>

- `opamp_gain_inverting(r_f, r_in)`: -r_f / r_in. `opamp_gain_noninverting(r_f, r_g)`: 1 + r_f / r_g. `opamp_output_difference(gain, v_plus, v_minus)`: gain (v_plus - v_minus), not clipped to the supply. `opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)`: gain_bandwidth_hz / noise_gain.

**How it fits:** Choose the inverting or noninverting form for a resistor-set gain. Use `opamp_output_difference` when the supplied gain relates differential input voltage to output voltage. Use `opamp_bandwidth_hz` with the circuit's noise gain, or [`db_from_amplitude_ratio`](#db_from_amplitude_ratio) to express a gain magnitude in [decibels](https://en.wikipedia.org/wiki/Decibel).

### `db_from_power_ratio`

<a id="db_from_amplitude_ratio"></a>

<a id="power_ratio_from_db"></a>

<a id="amplitude_ratio_from_db"></a>

<a id="dbm_from_watt"></a>

<a id="watt_from_dbm"></a>

- `db_from_power_ratio(ratio)`: 10 log10. `db_from_amplitude_ratio(ratio)`: 20 log10. `power_ratio_from_db(db)` and `amplitude_ratio_from_db(db)`: the inverses. `dbm_from_watt(watt)` (0 dBm is 1 mW) and `watt_from_dbm(dbm)`. A ratio must be above 0.

**How it fits:** Use the amplitude form for a gain magnitude from [`opamp_gain_inverting`](#opamp_gain_inverting) or [`opamp_gain_noninverting`](#opamp_gain_noninverting). Choose the power form for a power ratio; use each inverse to return from [decibels](https://en.wikipedia.org/wiki/Decibel) to a linear value.

### `adc_code`

<a id="adc_voltage"></a>

<a id="adc_voltage_u"></a>

<a id="adc_voltage_propagate"></a>

- `adc_code(v_in, v_ref, bits)`: floor(v_in / v_ref 2^bits), at most 2^bits - 1; `bits` 1 to 24; `v_in` from 0 to `v_ref`; no `_u` form (a step function). `adc_voltage(code, v_ref, bits)`: code / 2^bits v_ref, the lower edge of the code; `adc_voltage_u(code, v_ref, bits)` takes a `Measured` `v_ref`; `adc_voltage_propagate(code, bits, values, std_devs, correlation)` takes one value.

**How it fits:** Use `adc_code` after [`voltage_divider_loaded`](#voltage_divider_loaded) to model a sensor voltage at a converter. Use `adc_voltage` to recover the code's lower edge; an [analog-to-digital converter](https://en.wikipedia.org/wiki/Analog-to-digital_converter) does not preserve every input voltage.

### `battery_life_h`

- `battery_life_h(capacity_ah, current_a)`: capacity_ah / current_a in hour, an ideal value.

**How it fits:** Use this after estimating current with [`ohms_law_current`](#ohms_law_current). It divides charge capacity by current for an ideal duration; actual [battery](https://en.wikipedia.org/wiki/Electric_battery) behaviour needs more information.

## Shared measured-value types

`Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable` and `Field` are the types of the shared number crate (`ricemath_core::measured`), the same in every ricemath library. `Fraction` is exported, so `Measured::from_fraction` gives an exact input. `Measured::new` gives the shared error; `UncertainError` of this library has `From` for it.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.

<!-- user-page -->
