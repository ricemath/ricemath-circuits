# Written by tools/gen_perl.py from capi/include/ricemath_circuits.h. Do not edit by hand.
package Math::RiceMath::Circuits::Functions;

use strict;
use warnings;

our $VERSION = '0.001';

# name => 'inputs | outputs | argument names | result names | inputs of a propagate form | results'
our %SPEC = (
    adc_code => 'f f u | u32 | v_in v_ref bits | value | 0 | 1',
    adc_voltage => 'u f u | f | code v_ref bits | value | 0 | 1',
    adc_voltage_propagate => 'u u pv ps pc | unc g | code bits values std_devs correlation | value gradient | 1 | 1',
    adc_voltage_u => 'u m u | unc | code v_ref bits | value | 0 | 1',
    amplitude_ratio_from_db => 'f | f | db | value | 0 | 1',
    amplitude_ratio_from_db_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    amplitude_ratio_from_db_u => 'm | unc | db | value | 0 | 1',
    awg_area_mm2 => 'i | f | gauge | value | 0 | 1',
    awg_diameter_mm => 'i | f | gauge | value | 0 | 1',
    awg_from_diameter_mm => 'f | f | diameter_mm | value | 0 | 1',
    awg_from_diameter_mm_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    awg_from_diameter_mm_u => 'm | unc | diameter_mm | value | 0 | 1',
    bandwidth_hz => 'f f | f | center_hz q | value | 0 | 1',
    bandwidth_hz_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    bandwidth_hz_u => 'm m | unc | center_hz q | value | 0 | 1',
    battery_life_h => 'f f | f | capacity_ah current_a | value | 0 | 1',
    battery_life_h_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    battery_life_h_u => 'm m | unc | capacity_ah current_a | value | 0 | 1',
    capacitor_energy_j => 'f f | f | capacitance_f voltage | value | 0 | 1',
    capacitor_energy_j_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    capacitor_energy_j_u => 'm m | unc | capacitance_f voltage | value | 0 | 1',
    capacitor_from_mark => 'T | f | text_ptr | value | 0 | 1',
    capacitors_parallel => 'F | f | values | value | 0 | 1',
    capacitors_parallel_u => 'M | unc | values | value | 0 | 1',
    capacitors_series => 'F | f | values | value | 0 | 1',
    capacitors_series_u => 'M | unc | values | value | 0 | 1',
    current_divider => 'f f f | f | i_in r_branch r_other | value | 0 | 1',
    current_divider_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    current_divider_u => 'm m m | unc | i_in r_branch r_other | value | 0 | 1',
    db_from_amplitude_ratio => 'f | f | ratio | value | 0 | 1',
    db_from_amplitude_ratio_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    db_from_amplitude_ratio_u => 'm | unc | ratio | value | 0 | 1',
    db_from_power_ratio => 'f | f | ratio | value | 0 | 1',
    db_from_power_ratio_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    db_from_power_ratio_u => 'm | unc | ratio | value | 0 | 1',
    dbm_from_watt => 'f | f | watt | value | 0 | 1',
    dbm_from_watt_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    dbm_from_watt_u => 'm | unc | watt | value | 0 | 1',
    delta_to_wye => 'f f f | f | r_ab r_bc r_ca | value | 0 | 3',
    delta_to_wye_propagate => 'pv ps pc | unc j | values std_devs correlation | value jacobian | 3 | 3',
    delta_to_wye_u => 'm m m | unc | r_ab r_bc r_ca | value | 0 | 3',
    divider_best_pair => 'f i f f | f2 | ratio series total_min total_max | top,bottom | 0 | 1',
    e_series_above => 'f i | f | value series | value | 0 | 1',
    e_series_above_propagate => 'pv ps pc i | unc g | values std_devs correlation series | value gradient | 1 | 1',
    e_series_above_u => 'm i | unc | value series | value | 0 | 1',
    e_series_below => 'f i | f | value series | value | 0 | 1',
    e_series_below_propagate => 'pv ps pc i | unc g | values std_devs correlation series | value gradient | 1 | 1',
    e_series_below_u => 'm i | unc | value series | value | 0 | 1',
    e_series_values => 'i | esv | series | values | 0 | 1',
    identity => 'f | f | value | value | 0 | 1',
    impedance_rlc_parallel => 'f f f f | rec:impedance | frequency_hz r inductance_h capacitance_f | value | 0 | 4',
    impedance_rlc_parallel_propagate => 'pv ps pc | unc j | values std_devs correlation | value jacobian | 4 | 4',
    impedance_rlc_parallel_u => 'm m m m | unc | frequency_hz r inductance_h capacitance_f | value | 0 | 4',
    impedance_rlc_series => 'f f f f | rec:impedance | frequency_hz r inductance_h capacitance_f | value | 0 | 4',
    impedance_rlc_series_propagate => 'pv ps pc | unc j | values std_devs correlation | value jacobian | 4 | 4',
    impedance_rlc_series_u => 'm m m m | unc | frequency_hz r inductance_h capacitance_f | value | 0 | 4',
    inductor_energy_j => 'f f | f | inductance_h current | value | 0 | 1',
    inductor_energy_j_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    inductor_energy_j_u => 'm m | unc | inductance_h current | value | 0 | 1',
    is_e_series => 'f i | i32 | value series | value | 0 | 1',
    lc_resonance_hz => 'f f | f | inductance_h capacitance_f | value | 0 | 1',
    lc_resonance_hz_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    lc_resonance_hz_u => 'm m | unc | inductance_h capacitance_f | value | 0 | 1',
    led_resistor => 'f f f | f | v_supply v_forward current_a | value | 0 | 1',
    led_resistor_power_w => 'f f f | f | v_supply v_forward current_a | value | 0 | 1',
    led_resistor_power_w_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    led_resistor_power_w_u => 'm m m | unc | v_supply v_forward current_a | value | 0 | 1',
    led_resistor_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    led_resistor_u => 'm m m | unc | v_supply v_forward current_a | value | 0 | 1',
    nearest_e_series => 'f i | f | value series | value | 0 | 1',
    nearest_e_series_propagate => 'pv ps pc i | unc g | values std_devs correlation series | value gradient | 1 | 1',
    nearest_e_series_u => 'm i | unc | value series | value | 0 | 1',
    ohms_law_current => 'f f | f | voltage resistance | value | 0 | 1',
    ohms_law_current_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    ohms_law_current_u => 'm m | unc | voltage resistance | value | 0 | 1',
    ohms_law_resistance => 'f f | f | voltage current | value | 0 | 1',
    ohms_law_resistance_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    ohms_law_resistance_u => 'm m | unc | voltage current | value | 0 | 1',
    ohms_law_voltage => 'f f | f | current resistance | value | 0 | 1',
    ohms_law_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    ohms_law_voltage_u => 'm m | unc | current resistance | value | 0 | 1',
    opamp_bandwidth_hz => 'f f | f | gain_bandwidth_hz noise_gain | value | 0 | 1',
    opamp_bandwidth_hz_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    opamp_bandwidth_hz_u => 'm m | unc | gain_bandwidth_hz noise_gain | value | 0 | 1',
    opamp_gain_inverting => 'f f | f | r_f r_in | value | 0 | 1',
    opamp_gain_inverting_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    opamp_gain_inverting_u => 'm m | unc | r_f r_in | value | 0 | 1',
    opamp_gain_noninverting => 'f f | f | r_f r_g | value | 0 | 1',
    opamp_gain_noninverting_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    opamp_gain_noninverting_u => 'm m | unc | r_f r_g | value | 0 | 1',
    opamp_output_difference => 'f f f | f | gain v_plus v_minus | value | 0 | 1',
    opamp_output_difference_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    opamp_output_difference_u => 'm m m | unc | gain v_plus v_minus | value | 0 | 1',
    parallel => 'F | f | values | value | 0 | 1',
    parallel_exact => 'U | u64p | values | numerator,denominator | 0 | 1',
    parallel_u => 'M | unc | values | value | 0 | 1',
    power_from_current => 'f f | f | current resistance | value | 0 | 1',
    power_from_current_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    power_from_current_u => 'm m | unc | current resistance | value | 0 | 1',
    power_from_voltage => 'f f | f | voltage resistance | value | 0 | 1',
    power_from_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    power_from_voltage_u => 'm m | unc | voltage resistance | value | 0 | 1',
    power_ratio_from_db => 'f | f | db | value | 0 | 1',
    power_ratio_from_db_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    power_ratio_from_db_u => 'm | unc | db | value | 0 | 1',
    quality_factor_parallel => 'f f f | f | r inductance_h capacitance_f | value | 0 | 1',
    quality_factor_parallel_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    quality_factor_parallel_u => 'm m m | unc | r inductance_h capacitance_f | value | 0 | 1',
    quality_factor_series => 'f f f | f | r inductance_h capacitance_f | value | 0 | 1',
    quality_factor_series_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    quality_factor_series_u => 'm m m | unc | r inductance_h capacitance_f | value | 0 | 1',
    rc_charge_voltage => 'f f f f | f | v_in r c time_s | value | 0 | 1',
    rc_charge_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 4 | 1',
    rc_charge_voltage_u => 'm m m m | unc | v_in r c time_s | value | 0 | 1',
    rc_cutoff_hz => 'f f | f | r c | value | 0 | 1',
    rc_cutoff_hz_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    rc_cutoff_hz_u => 'm m | unc | r c | value | 0 | 1',
    rc_discharge_voltage => 'f f f f | f | v_start r c time_s | value | 0 | 1',
    rc_discharge_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 4 | 1',
    rc_discharge_voltage_u => 'm m m m | unc | v_start r c time_s | value | 0 | 1',
    rc_highpass_gain => 'f f f | f | frequency_hz r c | value | 0 | 1',
    rc_highpass_gain_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    rc_highpass_gain_u => 'm m m | unc | frequency_hz r c | value | 0 | 1',
    rc_highpass_phase_rad => 'f f f | f | frequency_hz r c | value | 0 | 1',
    rc_highpass_phase_rad_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    rc_highpass_phase_rad_u => 'm m m | unc | frequency_hz r c | value | 0 | 1',
    rc_lowpass_gain => 'f f f | f | frequency_hz r c | value | 0 | 1',
    rc_lowpass_gain_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    rc_lowpass_gain_u => 'm m m | unc | frequency_hz r c | value | 0 | 1',
    rc_lowpass_phase_rad => 'f f f | f | frequency_hz r c | value | 0 | 1',
    rc_lowpass_phase_rad_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    rc_lowpass_phase_rad_u => 'm m m | unc | frequency_hz r c | value | 0 | 1',
    rc_pair_for_cutoff => 'f i f f | f2 | frequency_hz series c_min_f c_max_f | r,c | 0 | 1',
    rc_time_constant => 'f f | f | r c | value | 0 | 1',
    rc_time_constant_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    rc_time_constant_u => 'm m | unc | r c | value | 0 | 1',
    rc_time_to_voltage => 'f f f f | f | v_in r c v_target | value | 0 | 1',
    rc_time_to_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 4 | 1',
    rc_time_to_voltage_u => 'm m m m | unc | v_in r c v_target | value | 0 | 1',
    reactance_capacitor => 'f f | f | frequency_hz capacitance_f | value | 0 | 1',
    reactance_capacitor_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    reactance_capacitor_u => 'm m | unc | frequency_hz capacitance_f | value | 0 | 1',
    reactance_inductor => 'f f | f | frequency_hz inductance_h | value | 0 | 1',
    reactance_inductor_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    reactance_inductor_u => 'm m | unc | frequency_hz inductance_h | value | 0 | 1',
    resistor_best_pair => 'f i | rec:pair | value series | value | 0 | 1',
    resistor_color_code => 'f f z | colors | value tolerance_percent bands | colors | 0 | 1',
    resistor_color_code_propagate => 'pv ps pc f z | colors unc g | values std_devs correlation tolerance_percent bands | colors value gradient | 1 | 1',
    resistor_color_code_u => 'm f z | colors unc | value tolerance_percent bands | colors value | 0 | 1',
    resistor_from_colors => 'B | rec:resistor_colors | bands | value | 0 | 1',
    resistor_from_mark => 'T | f | text_ptr | value | 0 | 1',
    rl_cutoff_hz => 'f f | f | r inductance_h | value | 0 | 1',
    rl_cutoff_hz_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    rl_cutoff_hz_u => 'm m | unc | r inductance_h | value | 0 | 1',
    rl_time_constant => 'f f | f | inductance_h r | value | 0 | 1',
    rl_time_constant_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    rl_time_constant_u => 'm m | unc | inductance_h r | value | 0 | 1',
    series => 'F | f | values | value | 0 | 1',
    series_tolerance_percent => 'i | f | series | value | 0 | 1',
    series_u => 'M | unc | values | value | 0 | 1',
    timer_555_astable => 'f f f | rec:astable555 | ra rb c | value | 0 | 5',
    timer_555_astable_propagate => 'pv ps pc | unc j | values std_devs correlation | value jacobian | 3 | 5',
    timer_555_astable_u => 'm m m | unc | ra rb c | value | 0 | 5',
    timer_555_monostable => 'f f | f | r c | value | 0 | 1',
    timer_555_monostable_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 2 | 1',
    timer_555_monostable_u => 'm m | unc | r c | value | 0 | 1',
    timer_555_parts => 'f f i f | f2 | frequency_hz duty series c | ra,rb | 0 | 1',
    tolerance => 'f f | rec:measured | value percent | value | 0 | 1',
    voltage_divider => 'f f f | f | v_in r_top r_bottom | value | 0 | 1',
    voltage_divider_loaded => 'f f f f | f | v_in r_top r_bottom r_load | value | 0 | 1',
    voltage_divider_loaded_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 4 | 1',
    voltage_divider_loaded_u => 'm m m m | unc | v_in r_top r_bottom r_load | value | 0 | 1',
    voltage_divider_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    voltage_divider_u => 'm m m | unc | v_in r_top r_bottom | value | 0 | 1',
    watt_from_dbm => 'f | f | dbm | value | 0 | 1',
    watt_from_dbm_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 1 | 1',
    watt_from_dbm_u => 'm | unc | dbm | value | 0 | 1',
    wheatstone_unknown => 'f f f | f | r1 r2 r3 | value | 0 | 1',
    wheatstone_unknown_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    wheatstone_unknown_u => 'm m m | unc | r1 r2 r3 | value | 0 | 1',
    wheatstone_voltage => 'f f f f f | f | v_in r1 r2 r3 r4 | value | 0 | 1',
    wheatstone_voltage_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 5 | 1',
    wheatstone_voltage_u => 'm m m m m | unc | v_in r1 r2 r3 r4 | value | 0 | 1',
    wire_resistance => 'f f f | f | length_m area_m2 resistivity_ohm_m | value | 0 | 1',
    wire_resistance_propagate => 'pv ps pc | unc g | values std_devs correlation | value gradient | 3 | 1',
    wire_resistance_u => 'm m m | unc | length_m area_m2 resistivity_ohm_m | value | 0 | 1',
    wye_to_delta => 'f f f | f | r_a r_b r_c | value | 0 | 3',
    wye_to_delta_propagate => 'pv ps pc | unc j | values std_devs correlation | value jacobian | 3 | 3',
    wye_to_delta_u => 'm m m | unc | r_a r_b r_c | value | 0 | 3',
);

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Functions - the function table and the function reference

=head1 DESCRIPTION

This page lists each function of L<Math::RiceMath::Circuits>. The plain form takes numbers.
The C<_u> form takes measured numbers, each as C<[value, std_dev]>.
The C<_propagate> form takes C<\@values>, C<\@std_devs> and a correlation matrix (or C<undef>).

=head1 FUNCTIONS

=over 4

=item B<adc_code>($v_in, $v_ref, $bits)

C<adc_code(v_in, v_ref, bits)>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<bits> 1 to 24; C<v_in> from 0 to C<v_ref>; no C<_u> form (a step function). C<adc_voltage(code, v_ref, bits)>: code / 2^bits v_ref, the lower edge of the code; C<adc_voltage_u(code, v_ref, bits)> takes a C<Measured> C<v_ref>; C<adc_voltage_propagate(code, bits, values, std_devs, correlation)> takes one value.

=item B<adc_voltage>($code, $v_ref, $bits)

C<adc_code(v_in, v_ref, bits)>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<bits> 1 to 24; C<v_in> from 0 to C<v_ref>; no C<_u> form (a step function). C<adc_voltage(code, v_ref, bits)>: code / 2^bits v_ref, the lower edge of the code; C<adc_voltage_u(code, v_ref, bits)> takes a C<Measured> C<v_ref>; C<adc_voltage_propagate(code, bits, values, std_devs, correlation)> takes one value.

=item B<adc_voltage_propagate>($code, $bits, \@values, \@std_devs, \@correlation or undef)

C<adc_code(v_in, v_ref, bits)>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<bits> 1 to 24; C<v_in> from 0 to C<v_ref>; no C<_u> form (a step function). C<adc_voltage(code, v_ref, bits)>: code / 2^bits v_ref, the lower edge of the code; C<adc_voltage_u(code, v_ref, bits)> takes a C<Measured> C<v_ref>; C<adc_voltage_propagate(code, bits, values, std_devs, correlation)> takes one value.

=item B<adc_voltage_u>($code, $v_ref, $bits)

C<adc_code(v_in, v_ref, bits)>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<bits> 1 to 24; C<v_in> from 0 to C<v_ref>; no C<_u> form (a step function). C<adc_voltage(code, v_ref, bits)>: code / 2^bits v_ref, the lower edge of the code; C<adc_voltage_u(code, v_ref, bits)> takes a C<Measured> C<v_ref>; C<adc_voltage_propagate(code, bits, values, std_devs, correlation)> takes one value.

=item B<amplitude_ratio_from_db>($db)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<amplitude_ratio_from_db_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<amplitude_ratio_from_db_u>($db)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<awg_area_mm2>($gauge)

C<awg_diameter_mm(gauge)>, C<awg_area_mm2(gauge)>: gauge -3 (4/0) to 60; 1/0 is 0. Errors: C<gauge>.

=item B<awg_diameter_mm>($gauge)

C<awg_diameter_mm(gauge)>, C<awg_area_mm2(gauge)>: gauge -3 (4/0) to 60; 1/0 is 0. Errors: C<gauge>.

=item B<awg_from_diameter_mm>($diameter_mm)

C<awg_from_diameter_mm(diameter_mm)>: the fractional gauge. Forms: C<_u>, C<_propagate> (derivative -39 / (ln 92 * d)). Errors: C<diameter_mm>.

=item B<awg_from_diameter_mm_propagate>(\@values, \@std_devs, \@correlation or undef)

C<awg_from_diameter_mm(diameter_mm)>: the fractional gauge. Forms: C<_u>, C<_propagate> (derivative -39 / (ln 92 * d)). Errors: C<diameter_mm>.

=item B<awg_from_diameter_mm_u>($diameter_mm)

C<awg_from_diameter_mm(diameter_mm)>: the fractional gauge. Forms: C<_u>, C<_propagate> (derivative -39 / (ln 92 * d)). Errors: C<diameter_mm>.

=item B<bandwidth_hz>($center_hz, $q)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<bandwidth_hz_propagate>(\@values, \@std_devs, \@correlation or undef)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<bandwidth_hz_u>($center_hz, $q)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<battery_life_h>($capacity_ah, $current_a)

C<battery_life_h(capacity_ah, current_a)>: capacity_ah / current_a in hour, an ideal value.

=item B<battery_life_h_propagate>(\@values, \@std_devs, \@correlation or undef)

C<battery_life_h(capacity_ah, current_a)>: capacity_ah / current_a in hour, an ideal value.

=item B<battery_life_h_u>($capacity_ah, $current_a)

C<battery_life_h(capacity_ah, current_a)>: capacity_ah / current_a in hour, an ideal value.

=item B<capacitor_energy_j>($capacitance_f, $voltage)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<capacitor_energy_j_propagate>(\@values, \@std_devs, \@correlation or undef)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<capacitor_energy_j_u>($capacitance_f, $voltage)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<capacitor_from_mark>($text_ptr)

C<capacitor_from_mark(text)>: picofarad from C<47>, C<104>, C<4n7>, C<4p7>, C<4u7>. Errors: C<text>.

=item B<capacitors_parallel>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<capacitors_parallel_u>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<capacitors_series>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<capacitors_series_u>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<current_divider>($i_in, $r_branch, $r_other)

C<current_divider(i_in, r_branch, r_other)>: the current in C<r_branch>: i_in r_other / (r_branch + r_other).

=item B<current_divider_propagate>(\@values, \@std_devs, \@correlation or undef)

C<current_divider(i_in, r_branch, r_other)>: the current in C<r_branch>: i_in r_other / (r_branch + r_other).

=item B<current_divider_u>($i_in, $r_branch, $r_other)

C<current_divider(i_in, r_branch, r_other)>: the current in C<r_branch>: i_in r_other / (r_branch + r_other).

=item B<db_from_amplitude_ratio>($ratio)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<db_from_amplitude_ratio_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<db_from_amplitude_ratio_u>($ratio)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<db_from_power_ratio>($ratio)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<db_from_power_ratio_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<db_from_power_ratio_u>($ratio)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<dbm_from_watt>($watt)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<dbm_from_watt_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<dbm_from_watt_u>($watt)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<delta_to_wye>($r_ab, $r_bc, $r_ca)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=item B<delta_to_wye_propagate>(\@values, \@std_devs, \@correlation or undef)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=item B<delta_to_wye_u>($r_ab, $r_bc, $r_ca)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=item B<divider_best_pair>($ratio, $series, $total_min, $total_max)

C<divider_best_pair(ratio, series, total_min, total_max)>: C<(r_top, r_bottom)> of the series with the smallest relative error of C<r_bottom / (r_top + r_bottom)> and a total in range; an equal error takes the smaller total. No C<_u> or C<_propagate> form (a step function; see C<docs/expansion/networks.md>).

=item B<e_series_above>($value, $series)

C<e_series_above(value, series)>: the smallest series value at least C<value>. Forms: C<e_series_above_u>, C<e_series_above_propagate>.

=item B<e_series_above_propagate>(\@values, \@std_devs, \@correlation or undef, $series)

C<e_series_above(value, series)>: the smallest series value at least C<value>. Forms: C<e_series_above_u>, C<e_series_above_propagate>.

=item B<e_series_above_u>($value, $series)

C<e_series_above(value, series)>: the smallest series value at least C<value>. Forms: C<e_series_above_u>, C<e_series_above_propagate>.

=item B<e_series_below>($value, $series)

C<e_series_below(value, series)>: the largest series value at most C<value>. Forms: C<e_series_below_u>, C<e_series_below_propagate>.

=item B<e_series_below_propagate>(\@values, \@std_devs, \@correlation or undef, $series)

C<e_series_below(value, series)>: the largest series value at most C<value>. Forms: C<e_series_below_u>, C<e_series_below_propagate>.

=item B<e_series_below_u>($value, $series)

C<e_series_below(value, series)>: the largest series value at most C<value>. Forms: C<e_series_below_u>, C<e_series_below_propagate>.

=item B<e_series_values>($series)

C<e_series_values(series)>: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.

=item B<identity>($value)

C<identity(value)>: gives the number back. It tests the call path.

=item B<impedance_rlc_parallel>($frequency_hz, $r, $inductance_h, $capacitance_f)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<impedance_rlc_parallel_propagate>(\@values, \@std_devs, \@correlation or undef)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<impedance_rlc_parallel_u>($frequency_hz, $r, $inductance_h, $capacitance_f)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<impedance_rlc_series>($frequency_hz, $r, $inductance_h, $capacitance_f)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<impedance_rlc_series_propagate>(\@values, \@std_devs, \@correlation or undef)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<impedance_rlc_series_u>($frequency_hz, $r, $inductance_h, $capacitance_f)

C<impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f)> and C<impedance_rlc_parallel(...)>: an C<Impedance> with C<real>, C<imag>, C<magnitude> (ohm) and C<phase_rad>. At resonance the series impedance is C<r>. The C<_u> forms give four C<Uncertain> numbers (real, imag, magnitude, phase); the C<_propagate> forms give a C<PropagatedSet> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

=item B<inductor_energy_j>($inductance_h, $current)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<inductor_energy_j_propagate>(\@values, \@std_devs, \@correlation or undef)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<inductor_energy_j_u>($inductance_h, $current)

C<capacitor_energy_j(capacitance_f, voltage)>: C V^2 / 2. C<inductor_energy_j(inductance_h, current)>: L I^2 / 2.

=item B<is_e_series>($value, $series)

C<is_e_series(value, series)>: true when C<value> is a series value in some decade.

=item B<lc_resonance_hz>($inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<lc_resonance_hz_propagate>(\@values, \@std_devs, \@correlation or undef)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<lc_resonance_hz_u>($inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<led_resistor>($v_supply, $v_forward, $current_a)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<led_resistor_power_w>($v_supply, $v_forward, $current_a)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<led_resistor_power_w_propagate>(\@values, \@std_devs, \@correlation or undef)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<led_resistor_power_w_u>($v_supply, $v_forward, $current_a)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<led_resistor_propagate>(\@values, \@std_devs, \@correlation or undef)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<led_resistor_u>($v_supply, $v_forward, $current_a)

C<led_resistor(v_supply, v_forward, current_a)>: (v_supply - v_forward) / current_a, in ohm. Example: C<led_resistor(5.0, 2.0, 0.02)> is 150. C<led_resistor_power_w(...)>: the heat in the resistor, in watt. Errors: C<v_supply> not above C<v_forward>, C<current_a> not above 0.

=item B<nearest_e_series>($value, $series)

C<nearest_e_series(value, series)>: the series value nearest by ratio. Forms: C<nearest_e_series_u>, C<nearest_e_series_propagate>. Errors: C<value> out of range.

=item B<nearest_e_series_propagate>(\@values, \@std_devs, \@correlation or undef, $series)

C<nearest_e_series(value, series)>: the series value nearest by ratio. Forms: C<nearest_e_series_u>, C<nearest_e_series_propagate>. Errors: C<value> out of range.

=item B<nearest_e_series_u>($value, $series)

C<nearest_e_series(value, series)>: the series value nearest by ratio. Forms: C<nearest_e_series_u>, C<nearest_e_series_propagate>. Errors: C<value> out of range.

=item B<ohms_law_current>($voltage, $resistance)

C<ohms_law_current(voltage, resistance)>: V / R (A). Errors: C<resistance> above 0.

=item B<ohms_law_current_propagate>(\@values, \@std_devs, \@correlation or undef)

C<ohms_law_current(voltage, resistance)>: V / R (A). Errors: C<resistance> above 0.

=item B<ohms_law_current_u>($voltage, $resistance)

C<ohms_law_current(voltage, resistance)>: V / R (A). Errors: C<resistance> above 0.

=item B<ohms_law_resistance>($voltage, $current)

C<ohms_law_resistance(voltage, current)>: V / I (ohm). Errors: C<current> above 0.

=item B<ohms_law_resistance_propagate>(\@values, \@std_devs, \@correlation or undef)

C<ohms_law_resistance(voltage, current)>: V / I (ohm). Errors: C<current> above 0.

=item B<ohms_law_resistance_u>($voltage, $current)

C<ohms_law_resistance(voltage, current)>: V / I (ohm). Errors: C<current> above 0.

=item B<ohms_law_voltage>($current, $resistance)

C<ohms_law_voltage(current, resistance)>: I R (V). Errors: C<current>, C<resistance> (not negative).

=item B<ohms_law_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<ohms_law_voltage(current, resistance)>: I R (V). Errors: C<current>, C<resistance> (not negative).

=item B<ohms_law_voltage_u>($current, $resistance)

C<ohms_law_voltage(current, resistance)>: I R (V). Errors: C<current>, C<resistance> (not negative).

=item B<opamp_bandwidth_hz>($gain_bandwidth_hz, $noise_gain)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_bandwidth_hz_propagate>(\@values, \@std_devs, \@correlation or undef)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_bandwidth_hz_u>($gain_bandwidth_hz, $noise_gain)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_inverting>($r_f, $r_in)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_inverting_propagate>(\@values, \@std_devs, \@correlation or undef)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_inverting_u>($r_f, $r_in)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_noninverting>($r_f, $r_g)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_noninverting_propagate>(\@values, \@std_devs, \@correlation or undef)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_gain_noninverting_u>($r_f, $r_g)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_output_difference>($gain, $v_plus, $v_minus)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_output_difference_propagate>(\@values, \@std_devs, \@correlation or undef)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<opamp_output_difference_u>($gain, $v_plus, $v_minus)

C<opamp_gain_inverting(r_f, r_in)>: -r_f / r_in. C<opamp_gain_noninverting(r_f, r_g)>: 1 + r_f / r_g. C<opamp_output_difference(gain, v_plus, v_minus)>: gain (v_plus - v_minus), not clipped to the supply. C<opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain)>: gain_bandwidth_hz / noise_gain.

=item B<parallel>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<parallel_exact>(\@values)

C<parallel_exact(values)>: integers in, the exact parallel value as C<(numerator, denominator)> in lowest terms; an error on 0, an empty slice or an overflow of C<u64>. Example: C<[2, 3]> gives C<(6, 5)>.

=item B<parallel_u>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<power_from_current>($current, $resistance)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_from_current_propagate>(\@values, \@std_devs, \@correlation or undef)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_from_current_u>($current, $resistance)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_from_voltage>($voltage, $resistance)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_from_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_from_voltage_u>($voltage, $resistance)

C<power_from_voltage(voltage, resistance)>: V^2 / R (W). C<power_from_current(current, resistance)>: I^2 R (W).

=item B<power_ratio_from_db>($db)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<power_ratio_from_db_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<power_ratio_from_db_u>($db)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<quality_factor_parallel>($r, $inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<quality_factor_parallel_propagate>(\@values, \@std_devs, \@correlation or undef)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<quality_factor_parallel_u>($r, $inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<quality_factor_series>($r, $inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<quality_factor_series_propagate>(\@values, \@std_devs, \@correlation or undef)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<quality_factor_series_u>($r, $inductance_h, $capacitance_f)

C<lc_resonance_hz(inductance_h, capacitance_f)>: 1 / (2 pi sqrt(L C)). C<quality_factor_series(r, inductance_h, capacitance_f)>: sqrt(L / C) / R. C<quality_factor_parallel(...)>: R sqrt(C / L). C<bandwidth_hz(center_hz, q)>: center_hz / q.

=item B<rc_charge_voltage>($v_in, $r, $c, $time_s)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_charge_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_charge_voltage_u>($v_in, $r, $c, $time_s)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_cutoff_hz>($r, $c)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rc_cutoff_hz_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rc_cutoff_hz_u>($r, $c)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rc_discharge_voltage>($v_start, $r, $c, $time_s)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_discharge_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_discharge_voltage_u>($v_start, $r, $c, $time_s)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_highpass_gain>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_highpass_gain_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_highpass_gain_u>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_highpass_phase_rad>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_highpass_phase_rad_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_highpass_phase_rad_u>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_gain>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_gain_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_gain_u>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_phase_rad>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_phase_rad_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_lowpass_phase_rad_u>($frequency_hz, $r, $c)

C<rc_lowpass_gain(frequency_hz, r, c)> and C<rc_highpass_gain(...)>: the gain, 1 / sqrt(2) at the cutoff. C<rc_lowpass_phase_rad(...)> (0 to -pi/2) and C<rc_highpass_phase_rad(...)> (pi/2 to 0).

=item B<rc_pair_for_cutoff>($frequency_hz, $series, $c_min_f, $c_max_f)

C<rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f)>: C<(r, c)> of the series with the smallest relative error of the cutoff and C<c> in range; an equal error takes the smaller C<c>, then the smaller C<r>. No C<_u> or C<_propagate> form (a step function; see C<docs/expansion/reactance.md>).

=item B<rc_time_constant>($r, $c)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<rc_time_constant_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<rc_time_constant_u>($r, $c)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<rc_time_to_voltage>($v_in, $r, $c, $v_target)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_time_to_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<rc_time_to_voltage_u>($v_in, $r, $c, $v_target)

C<rc_charge_voltage(v_in, r, c, time_s)>: v_in (1 - exp(-t / (R C))). C<rc_discharge_voltage(v_start, r, c, time_s)>: v_start exp(-t / (R C)). C<rc_time_to_voltage(v_in, r, c, v_target)>: the time to charge from 0 V to C<v_target>, -R C ln(1 - v_target / v_in); C<v_target> must be below C<v_in> in magnitude.

=item B<reactance_capacitor>($frequency_hz, $capacitance_f)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<reactance_capacitor_propagate>(\@values, \@std_devs, \@correlation or undef)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<reactance_capacitor_u>($frequency_hz, $capacitance_f)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<reactance_inductor>($frequency_hz, $inductance_h)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<reactance_inductor_propagate>(\@values, \@std_devs, \@correlation or undef)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<reactance_inductor_u>($frequency_hz, $inductance_h)

C<reactance_capacitor(frequency_hz, capacitance_f)>: 1 / (2 pi f C) in ohm. C<reactance_inductor(frequency_hz, inductance_h)>: 2 pi f L in ohm.

=item B<resistor_best_pair>($value, $series)

C<resistor_best_pair(value, series)>: one part, two in series or two in parallel; the result is a C<ResistorPair> (C<kind>, C<first>, C<second>, C<value>). An equal error takes fewer parts. No C<_u> or C<_propagate> form.

=item B<resistor_color_code>($value, $tolerance_percent, $bands)

C<resistor_color_code(value, tolerance_percent, bands, out)>: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: C<_u>, C<_propagate> (a step function: derivative 0, C<Unavailable> when the colours change within 2 standard deviations). Errors: C<value>, C<tolerance_percent>, C<bands>, C<out>. Not given: 6 bands (no temperature argument).

=item B<resistor_color_code_propagate>(\@values, \@std_devs, \@correlation or undef, $tolerance_percent, $bands)

C<resistor_color_code(value, tolerance_percent, bands, out)>: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: C<_u>, C<_propagate> (a step function: derivative 0, C<Unavailable> when the colours change within 2 standard deviations). Errors: C<value>, C<tolerance_percent>, C<bands>, C<out>. Not given: 6 bands (no temperature argument).

=item B<resistor_color_code_u>($value, $tolerance_percent, $bands)

C<resistor_color_code(value, tolerance_percent, bands, out)>: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: C<_u>, C<_propagate> (a step function: derivative 0, C<Unavailable> when the colours change within 2 standard deviations). Errors: C<value>, C<tolerance_percent>, C<bands>, C<out>. Not given: 6 bands (no temperature argument).

=item B<resistor_from_colors>(\@bands)

C<resistor_from_colors(bands)>: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in C<spec/color_codes.tsv>. Errors: C<bands>.

=item B<resistor_from_mark>($text_ptr)

C<resistor_from_mark(text)>: ohm from C<472>, C<4702>, C<4R7>, C<4K7>, C<4M7>. Errors: C<text>.

=item B<rl_cutoff_hz>($r, $inductance_h)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rl_cutoff_hz_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rl_cutoff_hz_u>($r, $inductance_h)

C<rc_cutoff_hz(r, c)>: 1 / (2 pi R C). C<rl_cutoff_hz(r, inductance_h)>: R / (2 pi L).

=item B<rl_time_constant>($inductance_h, $r)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<rl_time_constant_propagate>(\@values, \@std_devs, \@correlation or undef)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<rl_time_constant_u>($inductance_h, $r)

C<rc_time_constant(r, c)>: R C in second. C<rl_time_constant(inductance_h, r)>: L / R.

=item B<series>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<series_tolerance_percent>($series)

C<series_tolerance_percent(series)>: usual tolerance in percent (E3 40, E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; data in C<spec/e_series.tsv>).

=item B<series_u>(\@values)

C<series(values)>, C<parallel(values)>, C<capacitors_series(values)>, C<capacitors_parallel(values)>: sum, or one over the sum of the reciprocals. A slice has a C<_u> form (independent inputs) and no C<_propagate> form (C<spec/uncertainty.md> section 2). Errors: C<values>.

=item B<timer_555_astable>($ra, $rb, $c)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_astable_propagate>(\@values, \@std_devs, \@correlation or undef)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_astable_u>($ra, $rb, $c)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_monostable>($r, $c)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_monostable_propagate>(\@values, \@std_devs, \@correlation or undef)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_monostable_u>($r, $c)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<timer_555_parts>($frequency_hz, $duty, $series, $c)

C<timer_555_astable(ra, rb, c)>: C<Astable555> with C<time_high_s> ln 2 (ra + rb) c, C<time_low_s> ln 2 rb c, C<period_s> (the sum), C<frequency_hz> and C<duty> (above 1/2). C<_u> and C<_propagate> give five results. C<timer_555_monostable(r, c)>: ln 3 r c. C<timer_555_parts(frequency_hz, duty, series, c)>: C<(ra, rb)> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<_u> form (a step function).

=item B<tolerance>($value, $percent)

C<tolerance(value, percent)>: a part with a tolerance as a C<Measured> number. Rule: uniform distribution, standard deviation C<percent / 100 * |value| / sqrt(3)>. Errors: C<value> or C<percent> not finite, C<percent> negative.

=item B<voltage_divider>($v_in, $r_top, $r_bottom)

C<voltage_divider(v_in, r_top, r_bottom)>: v_in r_bottom / (r_top + r_bottom).

=item B<voltage_divider_loaded>($v_in, $r_top, $r_bottom, $r_load)

C<voltage_divider_loaded(v_in, r_top, r_bottom, r_load)>: the divider with a load across C<r_bottom>.

=item B<voltage_divider_loaded_propagate>(\@values, \@std_devs, \@correlation or undef)

C<voltage_divider_loaded(v_in, r_top, r_bottom, r_load)>: the divider with a load across C<r_bottom>.

=item B<voltage_divider_loaded_u>($v_in, $r_top, $r_bottom, $r_load)

C<voltage_divider_loaded(v_in, r_top, r_bottom, r_load)>: the divider with a load across C<r_bottom>.

=item B<voltage_divider_propagate>(\@values, \@std_devs, \@correlation or undef)

C<voltage_divider(v_in, r_top, r_bottom)>: v_in r_bottom / (r_top + r_bottom).

=item B<voltage_divider_u>($v_in, $r_top, $r_bottom)

C<voltage_divider(v_in, r_top, r_bottom)>: v_in r_bottom / (r_top + r_bottom).

=item B<watt_from_dbm>($dbm)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<watt_from_dbm_propagate>(\@values, \@std_devs, \@correlation or undef)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<watt_from_dbm_u>($dbm)

C<db_from_power_ratio(ratio)>: 10 log10. C<db_from_amplitude_ratio(ratio)>: 20 log10. C<power_ratio_from_db(db)> and C<amplitude_ratio_from_db(db)>: the inverses. C<dbm_from_watt(watt)> (0 dBm is 1 mW) and C<watt_from_dbm(dbm)>. A ratio must be above 0.

=item B<wheatstone_unknown>($r1, $r2, $r3)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wheatstone_unknown_propagate>(\@values, \@std_devs, \@correlation or undef)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wheatstone_unknown_u>($r1, $r2, $r3)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wheatstone_voltage>($v_in, $r1, $r2, $r3, $r4)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wheatstone_voltage_propagate>(\@values, \@std_devs, \@correlation or undef)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wheatstone_voltage_u>($v_in, $r1, $r2, $r3, $r4)

C<wheatstone_voltage(v_in, r1, r2, r3, r4)>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<wheatstone_unknown(r1, r2, r3)>: r2 r3 / r1.

=item B<wire_resistance>($length_m, $area_m2, $resistivity_ohm_m)

C<wire_resistance(length_m, area_m2, resistivity_ohm_m)>: rho L / A, the resistivity is an argument. Forms: C<_u>, C<_propagate> (gradient R/L, -R/A, R/rho). Errors: each argument.

=item B<wire_resistance_propagate>(\@values, \@std_devs, \@correlation or undef)

C<wire_resistance(length_m, area_m2, resistivity_ohm_m)>: rho L / A, the resistivity is an argument. Forms: C<_u>, C<_propagate> (gradient R/L, -R/A, R/rho). Errors: each argument.

=item B<wire_resistance_u>($length_m, $area_m2, $resistivity_ohm_m)

C<wire_resistance(length_m, area_m2, resistivity_ohm_m)>: rho L / A, the resistivity is an argument. Forms: C<_u>, C<_propagate> (gradient R/L, -R/A, R/rho). Errors: each argument.

=item B<wye_to_delta>($r_a, $r_b, $r_c)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=item B<wye_to_delta_propagate>(\@values, \@std_devs, \@correlation or undef)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=item B<wye_to_delta_u>($r_a, $r_b, $r_c)

C<delta_to_wye(r_ab, r_bc, r_ca)> and C<wye_to_delta(r_a, r_b, r_c)>: three results. The C<_u> forms give three C<Uncertain> numbers; the C<_propagate> forms give a C<PropagatedSet> with the Jacobian (the results are correlated).

=back

=head1 LICENSE

MIT OR Apache-2.0.

=cut
