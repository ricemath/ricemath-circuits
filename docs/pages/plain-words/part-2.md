# In plain words, part 2

The website shows each text on the page of its function. The formulas, units and limits are in
[functions.md](../functions.md).

### delta_to_wye

**In plain words:** Gives the three resistors of a star layout that act like three resistors joined in a triangle. Use it to simplify a bridge of resistors before you work out the current.

### wye_to_delta

**In plain words:** Gives the three resistors of a triangle layout that act like three resistors joined in a star. Use it for the reverse step, when a star of resistors is easier to handle as a triangle.

### divider_best_pair

**In plain words:** Finds the two standard resistors that split a voltage closest to the share you want. Use it when you need a given output voltage and the total resistance must stay in a range you choose.

### resistor_best_pair

**In plain words:** Finds the best way to build one wanted resistance from standard values: one part, two in a row, or two side by side. Use it when the shop does not sell the exact value you need.

### reactance_capacitor

**In plain words:** Tells you how strongly a capacitor resists an alternating current of a given frequency. Use it to see how much a capacitor in a filter holds back a hum or a tone.

### reactance_inductor

**In plain words:** Tells you how strongly a coil resists an alternating current of a given frequency. It grows with frequency, so a coil in a radio circuit blocks fast signals more than slow ones.

### impedance_rlc_series

**In plain words:** Gives the total opposition to alternating current of a resistor, a coil and a capacitor joined in a row. Use it to find the current that a tuned circuit in a radio draws.

### impedance_rlc_parallel

**In plain words:** Gives the total opposition to alternating current of a resistor, a coil and a capacitor joined side by side. Use it for a tuned circuit where all three parts share the same supply.

### rc_time_constant

**In plain words:** Tells you how long a resistor and a capacitor need to charge up a good part of the way. Use it to judge how fast a camera flash or a timer circuit reacts.

### rl_time_constant

**In plain words:** Tells you how long the current in a coil and a resistor needs to build up a good part of its final value. Use it for a relay coil that is slow to pull in.

### rc_charge_voltage

**In plain words:** Tells you the voltage on a capacitor at a chosen moment while it charges through a resistor. Use it to know how full a timing capacitor is after a few seconds.

### rc_discharge_voltage

**In plain words:** Tells you the voltage left on a capacitor at a chosen moment while it empties through a resistor. Use it to know how long a charged part stays dangerous after you switch off.

### rc_time_to_voltage

**In plain words:** Finds how long a capacitor needs to charge through a resistor until it reaches a target voltage. Use it to set the delay of a timer that must switch at a given level.

### rc_cutoff_hz

**In plain words:** Gives the frequency where a resistor and a capacitor start to cut a signal. Use it to choose the parts of a simple filter that removes hiss from a sensor.

### rl_cutoff_hz

**In plain words:** Gives the frequency where a coil and a resistor start to cut a signal. Use it to choose the parts of a simple filter that lets slow currents pass and blocks fast noise.

### rc_lowpass_gain

**In plain words:** Tells you what share of the signal a resistor and capacitor filter lets through at a given frequency, when it passes low tones. Use it to check how much treble a tone control removes.

### rc_highpass_gain

**In plain words:** Tells you what share of the signal a resistor and capacitor filter lets through at a given frequency, when it passes high tones. Use it to check how much bass a coupling capacitor removes.

### rc_lowpass_phase_rad

**In plain words:** Tells you how far the output wave of a low tone filter is late compared with its input, at a given frequency. Use it when the timing of a signal matters, as in audio mixing.

### rc_highpass_phase_rad

**In plain words:** Tells you how far the output wave of a high tone filter runs ahead of its input, at a given frequency. Use it when you join filter stages and the timing of the waves must match.

### lc_resonance_hz

**In plain words:** Gives the frequency at which a coil and a capacitor swing together most easily. Use it to tune a radio circuit to a station, or to find the note that a circuit favours.

### quality_factor_series

**In plain words:** Tells you how sharp the tuning of a resistor, coil and capacitor circuit in a row is. A high answer means a narrow, selective response, as a radio needs to pick one station.

### quality_factor_parallel

**In plain words:** Tells you how sharp the tuning of a resistor, coil and capacitor circuit side by side is. Use it to compare a parallel tuned circuit with a series one for the same parts.

### bandwidth_hz

**In plain words:** Gives the width of the band of frequencies that a tuned circuit lets through, from its centre frequency and its sharpness. Use it to see how many neighbouring radio stations a receiver also hears.

### capacitor_energy_j

**In plain words:** Tells you how much energy a charged capacitor stores, in joules. Use it to size the capacitor of a camera flash, or to know how big a spark a charged part can give.

### inductor_energy_j

**In plain words:** Tells you how much energy a coil stores while a current flows in it, in joules. Use it to size a coil in a power supply, or to know what a relay coil releases when you switch it off.

### rc_pair_for_cutoff

**In plain words:** Finds the standard resistor and capacitor whose filter cutoff is nearest to the frequency you want. Use it when you must build a filter from parts of one standard series and a range of capacitors.

### e_series_values

**In plain words:** Gives the list of base numbers of a standard series of part values, such as the values of resistors. Use it to see which values a shop can sell before you design a circuit.

### e_series_below

**In plain words:** Finds the largest standard value that is not above the number you give. Use it when a resistor must not exceed a limit, for example when a shop sells only standard parts.

### e_series_above

**In plain words:** Finds the smallest standard value that is not below the number you give. Use it when a resistor must be at least a given size, for example to keep a current safe.

### nearest_e_series

**In plain words:** Finds the standard value that lies closest to the number you give, on either side. Use it when you want the best match from the shop and do not mind if it is a little over or under.

### is_e_series

**In plain words:** Answers yes or no: is this number a value of the chosen standard series? Use it to check a list of part values for a mistake before you order the parts.

### series_tolerance_percent

**In plain words:** Gives the usual tolerance of a standard series, as a percent of the value. Use it to know how far a real part from that series can be from its printed value.

### tolerance

**In plain words:** Turns a part value and its tolerance in percent into a number that also carries its uncertainty. Use it so that later results show how far a real resistor can be from its printed value.

### led_resistor_from_e_series

**In plain words:** Picks the standard resistor for a row of LEDs and tells you what really happens with it. Use it to build a lamp from parts of the shop, and see the true current and heat.

### divider_from_e_series

**In plain words:** Picks two standard resistors that divide a supply voltage to the output you want, and reports the real output, its error and the current. Use it to make a reference level for a sensor.

### wire_voltage_drop

**In plain words:** Tells you how much voltage a cable loses on its way to the load, and how much power it wastes as heat. Use it to check that a long cable to a pump or a lamp is thick enough.

### awg_diameter_mm

**In plain words:** Gives the diameter in millimetres of a wire of a given American gauge number. Use it when a wire is sold by gauge and you must know how thick it is, for example to pick a terminal.

### awg_area_mm2

**In plain words:** Gives the cross-section area in square millimetres of a wire of a given American gauge number. Use it to compare a gauge with the size in a cable table, which is often given in area.

### awg_from_diameter_mm

**In plain words:** Finds the American gauge number of a wire from its measured thickness in millimetres. The answer can have a fraction. Use it when you measure a wire with a caliper and want the gauge name.

### wire_resistance

**In plain words:** Gives the electrical resistance of a wire from its length, its cross-section area and the resistivity of its metal, which you supply. Use it to find how much a long cable holds back current.
