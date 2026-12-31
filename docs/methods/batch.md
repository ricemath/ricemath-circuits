# Batch calls

Each batch calls the named scalar function in input order. It introduces no new formula,
constant, range or approximation. The scalar method and references define every row.
Lengths are checked before any write; errors in rows are recorded while remaining rows run.

## ohms_law_voltage_batch

Uses `ohms_law_voltage` unchanged; see [its method](network.md#ohms_law_voltage).

## voltage_divider_batch

Uses `voltage_divider` unchanged; see [its method](network.md#voltage_divider).

## rc_cutoff_hz_batch

Uses `rc_cutoff_hz` unchanged; see [its method](reactance.md#rc_cutoff_hz).

## lc_resonance_hz_batch

Uses `lc_resonance_hz` unchanged; see [its method](reactance.md#lc_resonance_hz).

## led_resistor_batch

Uses `led_resistor` unchanged; see [its method](led_timer.md#led_resistor).

## db_from_power_ratio_batch

Uses `db_from_power_ratio` unchanged; see [its method](led_timer.md#db_from_power_ratio).

