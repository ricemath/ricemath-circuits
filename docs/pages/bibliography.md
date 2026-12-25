# Bibliography

Each work that the functions cite, the functions that use it, and whether the author read it.

## iec60062

IEC (unknown), IEC 60062: Marking codes for resistors and capacitors.

- Read state: not read.
- Checked: no.
- Used by: `capacitor_from_mark`, `resistor_color_code`, `resistor_from_colors`, `resistor_from_mark`.

## iec60063

IEC (unknown), IEC 60063: Preferred number series for resistors and capacitors.

- Read state: not read.
- Checked: no.
- Used by: `e_series_above`, `e_series_below`, `e_series_values`, `is_e_series`, `nearest_e_series`, `series_tolerance_percent`.

## itur_v574

ITU-R (2015), Recommendation ITU-R V.574-5: Use of the decibel and the neper in telecommunications.

- Read state: read directly.
- Checked: read directly, section 1.2, 2026-12-25.
- Used by: `amplitude_ratio_from_db`, `db_from_amplitude_ratio`, `db_from_power_ratio`, `dbm_from_watt`, `power_ratio_from_db`, `watt_from_dbm`.

## jcgm100

JCGM (2008), JCGM 100:2008, Evaluation of measurement data: Guide to the expression of uncertainty in measurement (GUM). https://www.bipm.org/documents/20126/2071204/JCGM_100_2008_E.pdf

- Read state: read directly.
- Checked: read directly, clause 4.3.7, 2026-12-25.
- Used by: `tolerance`.

## ling2016

Ling, S. J., Moebs, W., Sanny, J. (2016), University Physics Volume 2. https://openstax.org/details/books/university-physics-volume-2

- Read state: read directly.
- Checked: read directly in the web edition (no page numbers), 2026-12-25.
- Used by: `bandwidth_hz`, `capacitor_energy_j`, `capacitors_parallel`, `capacitors_series`, `current_divider`, `delta_to_wye`, `impedance_rlc_parallel`, `impedance_rlc_series`, `inductor_energy_j`, `lc_resonance_hz`, `ohms_law_current`, `ohms_law_resistance`, `ohms_law_voltage`, `parallel`, `parallel_exact`, `power_from_current`, `power_from_voltage`, `quality_factor_parallel`, `quality_factor_series`, `rc_charge_voltage`, `rc_cutoff_hz`, `rc_discharge_voltage`, `rc_highpass_gain`, `rc_highpass_phase_rad`, `rc_lowpass_gain`, `rc_lowpass_phase_rad`, `rc_time_constant`, `rc_time_to_voltage`, `reactance_capacitor`, `reactance_inductor`, `resistor_best_pair`, `rl_cutoff_hz`, `rl_time_constant`, `series`, `voltage_divider`, `voltage_divider_loaded`, `wheatstone_unknown`, `wheatstone_voltage`, `wire_resistance`, `wye_to_delta`.

## nbs1966

National Bureau of Standards (1966), Copper Wire Tables, Handbook 100.

- Read state: read directly.
- Checked: read directly, section 2.2, 2026-12-25.
- Used by: `awg_area_mm2`, `awg_diameter_mm`, `awg_from_diameter_mm`.

## ti2026

Texas Instruments (2026), xx555 Precision Timers, data sheet SLFS022K.

- Read state: read directly.
- Checked: read directly, sections 6.3.1 and 6.3.2, 2026-12-25.
- Used by: `timer_555_astable`, `timer_555_monostable`, `timer_555_parts`.
