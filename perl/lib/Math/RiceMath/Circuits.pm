package Math::RiceMath::Circuits;

# Written by tools/gen_perl.py from capi/include/ricemath_circuits.h. Do not edit by hand.
use strict;
use warnings;

our $VERSION = '0.1.0';

use Exporter 'import';
use Math::RiceMath::Circuits::Core ();
use Math::RiceMath::Circuits::Error ();

our @EXPORT_OK = qw(
    adc_code
    adc_voltage
    adc_voltage_propagate
    adc_voltage_u
    amplitude_ratio_from_db
    amplitude_ratio_from_db_propagate
    amplitude_ratio_from_db_u
    awg_area_mm2
    awg_diameter_mm
    awg_from_diameter_mm
    awg_from_diameter_mm_propagate
    awg_from_diameter_mm_u
    bandwidth_hz
    bandwidth_hz_propagate
    bandwidth_hz_u
    battery_life_h
    battery_life_h_propagate
    battery_life_h_u
    capacitor_energy_j
    capacitor_energy_j_propagate
    capacitor_energy_j_u
    capacitor_from_mark
    capacitors_parallel
    capacitors_parallel_u
    capacitors_series
    capacitors_series_u
    current_divider
    current_divider_propagate
    current_divider_u
    db_from_amplitude_ratio
    db_from_amplitude_ratio_propagate
    db_from_amplitude_ratio_u
    db_from_power_ratio
    db_from_power_ratio_propagate
    db_from_power_ratio_u
    dbm_from_watt
    dbm_from_watt_propagate
    dbm_from_watt_u
    delta_to_wye
    delta_to_wye_propagate
    delta_to_wye_u
    divider_best_pair
    e_series_above
    e_series_above_propagate
    e_series_above_u
    e_series_below
    e_series_below_propagate
    e_series_below_u
    e_series_values
    identity
    impedance_rlc_parallel
    impedance_rlc_parallel_propagate
    impedance_rlc_parallel_u
    impedance_rlc_series
    impedance_rlc_series_propagate
    impedance_rlc_series_u
    inductor_energy_j
    inductor_energy_j_propagate
    inductor_energy_j_u
    is_e_series
    lc_resonance_hz
    lc_resonance_hz_propagate
    lc_resonance_hz_u
    led_resistor
    led_resistor_power_w
    led_resistor_power_w_propagate
    led_resistor_power_w_u
    led_resistor_propagate
    led_resistor_u
    nearest_e_series
    nearest_e_series_propagate
    nearest_e_series_u
    ohms_law_current
    ohms_law_current_propagate
    ohms_law_current_u
    ohms_law_resistance
    ohms_law_resistance_propagate
    ohms_law_resistance_u
    ohms_law_voltage
    ohms_law_voltage_propagate
    ohms_law_voltage_u
    opamp_bandwidth_hz
    opamp_bandwidth_hz_propagate
    opamp_bandwidth_hz_u
    opamp_gain_inverting
    opamp_gain_inverting_propagate
    opamp_gain_inverting_u
    opamp_gain_noninverting
    opamp_gain_noninverting_propagate
    opamp_gain_noninverting_u
    opamp_output_difference
    opamp_output_difference_propagate
    opamp_output_difference_u
    parallel
    parallel_exact
    parallel_u
    power_from_current
    power_from_current_propagate
    power_from_current_u
    power_from_voltage
    power_from_voltage_propagate
    power_from_voltage_u
    power_ratio_from_db
    power_ratio_from_db_propagate
    power_ratio_from_db_u
    quality_factor_parallel
    quality_factor_parallel_propagate
    quality_factor_parallel_u
    quality_factor_series
    quality_factor_series_propagate
    quality_factor_series_u
    rc_charge_voltage
    rc_charge_voltage_propagate
    rc_charge_voltage_u
    rc_cutoff_hz
    rc_cutoff_hz_propagate
    rc_cutoff_hz_u
    rc_discharge_voltage
    rc_discharge_voltage_propagate
    rc_discharge_voltage_u
    rc_highpass_gain
    rc_highpass_gain_propagate
    rc_highpass_gain_u
    rc_highpass_phase_rad
    rc_highpass_phase_rad_propagate
    rc_highpass_phase_rad_u
    rc_lowpass_gain
    rc_lowpass_gain_propagate
    rc_lowpass_gain_u
    rc_lowpass_phase_rad
    rc_lowpass_phase_rad_propagate
    rc_lowpass_phase_rad_u
    rc_pair_for_cutoff
    rc_time_constant
    rc_time_constant_propagate
    rc_time_constant_u
    rc_time_to_voltage
    rc_time_to_voltage_propagate
    rc_time_to_voltage_u
    reactance_capacitor
    reactance_capacitor_propagate
    reactance_capacitor_u
    reactance_inductor
    reactance_inductor_propagate
    reactance_inductor_u
    resistor_best_pair
    resistor_color_code
    resistor_color_code_propagate
    resistor_color_code_u
    resistor_from_colors
    resistor_from_mark
    rl_cutoff_hz
    rl_cutoff_hz_propagate
    rl_cutoff_hz_u
    rl_time_constant
    rl_time_constant_propagate
    rl_time_constant_u
    series
    series_tolerance_percent
    series_u
    timer_555_astable
    timer_555_astable_propagate
    timer_555_astable_u
    timer_555_monostable
    timer_555_monostable_propagate
    timer_555_monostable_u
    timer_555_parts
    tolerance
    voltage_divider
    voltage_divider_loaded
    voltage_divider_loaded_propagate
    voltage_divider_loaded_u
    voltage_divider_propagate
    voltage_divider_u
    watt_from_dbm
    watt_from_dbm_propagate
    watt_from_dbm_u
    wheatstone_unknown
    wheatstone_unknown_propagate
    wheatstone_unknown_u
    wheatstone_voltage
    wheatstone_voltage_propagate
    wheatstone_voltage_u
    wire_resistance
    wire_resistance_propagate
    wire_resistance_u
    wye_to_delta
    wye_to_delta_propagate
    wye_to_delta_u
);
our %EXPORT_TAGS = ( all => [@EXPORT_OK] );

sub call { return Math::RiceMath::Circuits::Core::call(@_) }

1;

__END__

=head1 NAME

Math::RiceMath::Circuits - everyday electronics formulas over a C library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz);
    print rc_cutoff_hz( 10000.0, 1e-8 ), "\n";

=head1 DESCRIPTION

Standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and
decibels. Each function has a plain form, a form that ends in C<_u> (each input is a pair C<[value, std_dev]>)
and a form that ends in C<_propagate> (the values, the standard deviations and a correlation).

Pass the arguments in the order of the C<SYNOPSIS> of each function. A rejected input makes the function die
with a L<Math::RiceMath::Circuits::Error>. Import a function by name, or all of them with C<:all>.

=head1 FUNCTIONS

=head2 adc_code

    my $result = adc_code($v_in, $v_ref, $bits);

Calls C<rm_circuits_adc_code> of the C library.

In plain words: C<< adc_code(v_in, v_ref, bits) >>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<< bits >> 1 to 24; C<< v_in >> from 0 to C<< v_ref >>; no C<< _u >> form (a step function). C<< adc_voltage(code, v_ref, bits) >>: code / 2^bits v_ref, the lower edge of the code; C<< adc_voltage_u(code, v_ref, bits) >> takes a C<< Measured >> C<< v_ref >>; C<< adc_voltage_propagate(code, bits, values, std_devs, correlation) >> takes one value.

Units: V, V, none -E<gt> code.
Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.

Returns: an integer.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub adc_code { return call( 'adc_code', 'v_in:f64 v_ref:f64 bits:u32 > out:u32', @_ ) }

=head2 adc_voltage

    my $result = adc_voltage($code, $v_ref, $bits);

Calls C<rm_circuits_adc_voltage> of the C library.

In plain words: C<< adc_code(v_in, v_ref, bits) >>: floor(v_in / v_ref 2^bits), at most 2^bits - 1; C<< bits >> 1 to 24; C<< v_in >> from 0 to C<< v_ref >>; no C<< _u >> form (a step function). C<< adc_voltage(code, v_ref, bits) >>: code / 2^bits v_ref, the lower edge of the code; C<< adc_voltage_u(code, v_ref, bits) >> takes a C<< Measured >> C<< v_ref >>; C<< adc_voltage_propagate(code, bits, values, std_devs, correlation) >> takes one value.

Units: code, V, none -E<gt> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub adc_voltage { return call( 'adc_voltage', 'code:u32 v_ref:f64 bits:u32 > out:f64', @_ ) }

=head2 adc_voltage_propagate

    my $result = adc_voltage_propagate($code, $bits, $values, $std_devs, $correlation);

Like C<adc_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: code, V, none -E<gt> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub adc_voltage_propagate { return call( 'adc_voltage_propagate', 'code:u32 bits:u32 input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 adc_voltage_u

    my $result = adc_voltage_u($code, $v_ref, $bits);

Like C<adc_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: code, V, none -E<gt> V.
Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub adc_voltage_u { return call( 'adc_voltage_u', 'code:u32 v_ref:measured bits:u32 > out:uncertain', @_ ) }

=head2 amplitude_ratio_from_db

    my $result = amplitude_ratio_from_db($db);

Calls C<rm_circuits_amplitude_ratio_from_db> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub amplitude_ratio_from_db { return call( 'amplitude_ratio_from_db', 'db:f64 > out:f64', @_ ) }

=head2 amplitude_ratio_from_db_propagate

    my $result = amplitude_ratio_from_db_propagate($values, $std_devs, $correlation);

Like C<amplitude_ratio_from_db>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub amplitude_ratio_from_db_propagate { return call( 'amplitude_ratio_from_db_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 amplitude_ratio_from_db_u

    my $result = amplitude_ratio_from_db_u($db);

Like C<amplitude_ratio_from_db>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub amplitude_ratio_from_db_u { return call( 'amplitude_ratio_from_db_u', 'db:measured > out:uncertain', @_ ) }

=head2 awg_area_mm2

    my $result = awg_area_mm2($gauge);

Calls C<rm_circuits_awg_area_mm2> of the C library.

In plain words: C<< awg_diameter_mm(gauge) >>, C<< awg_area_mm2(gauge) >>: gauge -3 (4/0) to 60; 1/0 is 0. Errors: C<< gauge >>.

Units: mm^2.
Valid input: gauge from -3 (4/0) to 60.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub awg_area_mm2 { return call( 'awg_area_mm2', 'gauge:i32 > out:f64', @_ ) }

=head2 awg_diameter_mm

    my $result = awg_diameter_mm($gauge);

Calls C<rm_circuits_awg_diameter_mm> of the C library.

In plain words: C<< awg_diameter_mm(gauge) >>, C<< awg_area_mm2(gauge) >>: gauge -3 (4/0) to 60; 1/0 is 0. Errors: C<< gauge >>.

Units: mm.
Valid input: gauge from -3 (4/0) to 60.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub awg_diameter_mm { return call( 'awg_diameter_mm', 'gauge:i32 > out:f64', @_ ) }

=head2 awg_from_diameter_mm

    my $result = awg_from_diameter_mm($diameter_mm);

Calls C<rm_circuits_awg_from_diameter_mm> of the C library.

In plain words: C<< awg_from_diameter_mm(diameter_mm) >>: the fractional gauge. Forms: C<< _u >>, C<< _propagate >> (derivative -39 / (ln 92 * d)). Errors: C<< diameter_mm >>.

Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub awg_from_diameter_mm { return call( 'awg_from_diameter_mm', 'diameter_mm:f64 > out:f64', @_ ) }

=head2 awg_from_diameter_mm_propagate

    my $result = awg_from_diameter_mm_propagate($values, $std_devs, $correlation);

Like C<awg_from_diameter_mm>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub awg_from_diameter_mm_propagate { return call( 'awg_from_diameter_mm_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 awg_from_diameter_mm_u

    my $result = awg_from_diameter_mm_u($diameter_mm);

Like C<awg_from_diameter_mm>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: mm in, gauge number out.
Valid input: finite, from the diameter of gauge 60 to that of gauge -3.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub awg_from_diameter_mm_u { return call( 'awg_from_diameter_mm_u', 'diameter_mm:measured > out:uncertain', @_ ) }

=head2 bandwidth_hz

    my $result = bandwidth_hz($center_hz, $q);

Calls C<rm_circuits_bandwidth_hz> of the C library.

In plain words: C<< lc_resonance_hz(inductance_h, capacitance_f) >>: 1 / (2 pi sqrt(L C)). C<< quality_factor_series(r, inductance_h, capacitance_f) >>: sqrt(L / C) / R. C<< quality_factor_parallel(...) >>: R sqrt(C / L). C<< bandwidth_hz(center_hz, q) >>: center_hz / q.

Units: Hz, number -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub bandwidth_hz { return call( 'bandwidth_hz', 'center_hz:f64 q:f64 > out:f64', @_ ) }

=head2 bandwidth_hz_propagate

    my $result = bandwidth_hz_propagate($values, $std_devs, $correlation);

Like C<bandwidth_hz>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, number -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub bandwidth_hz_propagate { return call( 'bandwidth_hz_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 bandwidth_hz_u

    my $result = bandwidth_hz_u($center_hz, $q);

Like C<bandwidth_hz>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, number -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub bandwidth_hz_u { return call( 'bandwidth_hz_u', 'center_hz:measured q:measured > out:uncertain', @_ ) }

=head2 battery_life_h

    my $result = battery_life_h($capacity_ah, $current_a);

Calls C<rm_circuits_battery_life_h> of the C library.

In plain words: C<< battery_life_h(capacity_ah, current_a) >>: capacity_ah / current_a in hour, an ideal value.

Units: Ah, A -E<gt> h.
Valid input: both above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub battery_life_h { return call( 'battery_life_h', 'capacity_ah:f64 current_a:f64 > out:f64', @_ ) }

=head2 battery_life_h_propagate

    my $result = battery_life_h_propagate($values, $std_devs, $correlation);

Like C<battery_life_h>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Ah, A -E<gt> h.
Valid input: both above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub battery_life_h_propagate { return call( 'battery_life_h_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 battery_life_h_u

    my $result = battery_life_h_u($capacity_ah, $current_a);

Like C<battery_life_h>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Ah, A -E<gt> h.
Valid input: both above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub battery_life_h_u { return call( 'battery_life_h_u', 'capacity_ah:measured current_a:measured > out:uncertain', @_ ) }

=head2 capacitor_energy_j

    my $result = capacitor_energy_j($capacitance_f, $voltage);

Calls C<rm_circuits_capacitor_energy_j> of the C library.

In plain words: C<< capacitor_energy_j(capacitance_f, voltage) >>: C V^2 / 2. C<< inductor_energy_j(inductance_h, current) >>: L I^2 / 2.

Units: F, V -E<gt> J.
Valid input: capacitance finite and not negative; voltage finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitor_energy_j { return call( 'capacitor_energy_j', 'capacitance_f:f64 voltage:f64 > out:f64', @_ ) }

=head2 capacitor_energy_j_propagate

    my $result = capacitor_energy_j_propagate($values, $std_devs, $correlation);

Like C<capacitor_energy_j>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: F, V -E<gt> J.
Valid input: capacitance finite and not negative; voltage finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitor_energy_j_propagate { return call( 'capacitor_energy_j_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 capacitor_energy_j_u

    my $result = capacitor_energy_j_u($capacitance_f, $voltage);

Like C<capacitor_energy_j>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: F, V -E<gt> J.
Valid input: capacitance finite and not negative; voltage finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitor_energy_j_u { return call( 'capacitor_energy_j_u', 'capacitance_f:measured voltage:measured > out:uncertain', @_ ) }

=head2 capacitor_from_mark

    my $result = capacitor_from_mark($text);

Calls C<rm_circuits_capacitor_from_mark> of the C library.

In plain words: C<< capacitor_from_mark(text) >>: picofarad from C<< 47 >>, C<< 104 >>, C<< 4n7 >>, C<< 4p7 >>, C<< 4u7 >>. Errors: C<< text >>.

Units: picofarad.
Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitor_from_mark { return call( 'capacitor_from_mark', 'text:text > out:f64', @_ ) }

=head2 capacitors_parallel

    my $result = capacitors_parallel($values);

Calls C<rm_circuits_capacitors_parallel> of the C library.

In plain words: C<< series(values) >>, C<< parallel(values) >>, C<< capacitors_series(values) >>, C<< capacitors_parallel(values) >>: sum, or one over the sum of the reciprocals. A slice has a C<< _u >> form (independent inputs) and no C<< _propagate >> form (C<< spec/uncertainty.md >> section 2). Errors: C<< values >>.

Units: farad.
Valid input: at least one value; each finite and not negative.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitors_parallel { return call( 'capacitors_parallel', 'values:f64s > out:f64', @_ ) }

=head2 capacitors_parallel_u

    my $result = capacitors_parallel_u($values);

Like C<capacitors_parallel>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: farad.
Valid input: at least one value; each finite and not negative.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitors_parallel_u { return call( 'capacitors_parallel_u', 'values:measureds > out:uncertain', @_ ) }

=head2 capacitors_series

    my $result = capacitors_series($values);

Calls C<rm_circuits_capacitors_series> of the C library.

In plain words: C<< series(values) >>, C<< parallel(values) >>, C<< capacitors_series(values) >>, C<< capacitors_parallel(values) >>: sum, or one over the sum of the reciprocals. A slice has a C<< _u >> form (independent inputs) and no C<< _propagate >> form (C<< spec/uncertainty.md >> section 2). Errors: C<< values >>.

Units: farad.
Valid input: at least one value; each finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitors_series { return call( 'capacitors_series', 'values:f64s > out:f64', @_ ) }

=head2 capacitors_series_u

    my $result = capacitors_series_u($values);

Like C<capacitors_series>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: farad.
Valid input: at least one value; each finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub capacitors_series_u { return call( 'capacitors_series_u', 'values:measureds > out:uncertain', @_ ) }

=head2 current_divider

    my $result = current_divider($i_in, $r_branch, $r_other);

Calls C<rm_circuits_current_divider> of the C library.

In plain words: C<< current_divider(i_in, r_branch, r_other) >>: the current in C<< r_branch >>: i_in r_other / (r_branch + r_other).

Units: A, ohm, ohm -E<gt> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub current_divider { return call( 'current_divider', 'i_in:f64 r_branch:f64 r_other:f64 > out:f64', @_ ) }

=head2 current_divider_propagate

    my $result = current_divider_propagate($values, $std_devs, $correlation);

Like C<current_divider>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: A, ohm, ohm -E<gt> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub current_divider_propagate { return call( 'current_divider_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 current_divider_u

    my $result = current_divider_u($i_in, $r_branch, $r_other);

Like C<current_divider>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: A, ohm, ohm -E<gt> A.
Valid input: i_in finite; resistances finite, not negative, not both 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub current_divider_u { return call( 'current_divider_u', 'i_in:measured r_branch:measured r_other:measured > out:uncertain', @_ ) }

=head2 db_from_amplitude_ratio

    my $result = db_from_amplitude_ratio($ratio);

Calls C<rm_circuits_db_from_amplitude_ratio> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_amplitude_ratio { return call( 'db_from_amplitude_ratio', 'ratio:f64 > out:f64', @_ ) }

=head2 db_from_amplitude_ratio_propagate

    my $result = db_from_amplitude_ratio_propagate($values, $std_devs, $correlation);

Like C<db_from_amplitude_ratio>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_amplitude_ratio_propagate { return call( 'db_from_amplitude_ratio_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 db_from_amplitude_ratio_u

    my $result = db_from_amplitude_ratio_u($ratio);

Like C<db_from_amplitude_ratio>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_amplitude_ratio_u { return call( 'db_from_amplitude_ratio_u', 'ratio:measured > out:uncertain', @_ ) }

=head2 db_from_power_ratio

    my $result = db_from_power_ratio($ratio);

Calls C<rm_circuits_db_from_power_ratio> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_power_ratio { return call( 'db_from_power_ratio', 'ratio:f64 > out:f64', @_ ) }

=head2 db_from_power_ratio_propagate

    my $result = db_from_power_ratio_propagate($values, $std_devs, $correlation);

Like C<db_from_power_ratio>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_power_ratio_propagate { return call( 'db_from_power_ratio_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 db_from_power_ratio_u

    my $result = db_from_power_ratio_u($ratio);

Like C<db_from_power_ratio>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: none -E<gt> dB.
Valid input: ratio above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub db_from_power_ratio_u { return call( 'db_from_power_ratio_u', 'ratio:measured > out:uncertain', @_ ) }

=head2 dbm_from_watt

    my $result = dbm_from_watt($watt);

Calls C<rm_circuits_dbm_from_watt> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: W -E<gt> dBm.
Valid input: watt above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub dbm_from_watt { return call( 'dbm_from_watt', 'watt:f64 > out:f64', @_ ) }

=head2 dbm_from_watt_propagate

    my $result = dbm_from_watt_propagate($values, $std_devs, $correlation);

Like C<dbm_from_watt>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: W -E<gt> dBm.
Valid input: watt above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub dbm_from_watt_propagate { return call( 'dbm_from_watt_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 dbm_from_watt_u

    my $result = dbm_from_watt_u($watt);

Like C<dbm_from_watt>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: W -E<gt> dBm.
Valid input: watt above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub dbm_from_watt_u { return call( 'dbm_from_watt_u', 'watt:measured > out:uncertain', @_ ) }

=head2 delta_to_wye

    my $result = delta_to_wye($r_ab, $r_bc, $r_ca);

Calls C<rm_circuits_delta_to_wye> of the C library.

In plain words: C<< delta_to_wye(r_ab, r_bc, r_ca) >> and C<< wye_to_delta(r_a, r_b, r_c) >>: three results. The C<< _u >> forms give three C<< Uncertain >> numbers; the C<< _propagate >> forms give a C<< PropagatedSet >> with the Jacobian (the results are correlated).

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub delta_to_wye { return call( 'delta_to_wye', 'r_ab:f64 r_bc:f64 r_ca:f64 > out:f64sOut:3', @_ ) }

=head2 delta_to_wye_propagate

    my $result = delta_to_wye_propagate($values, $std_devs, $correlation);

Like C<delta_to_wye>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub delta_to_wye_propagate { return call( 'delta_to_wye_propagate', 'input:group:3 > result:uncertains:3 jacobian:f64sOut:9', @_ ) }

=head2 delta_to_wye_u

    my $result = delta_to_wye_u($r_ab, $r_bc, $r_ca);

Like C<delta_to_wye>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: an array of hashes with value, std_dev and warning.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub delta_to_wye_u { return call( 'delta_to_wye_u', 'r_ab:measured r_bc:measured r_ca:measured > out:uncertains:3', @_ ) }

=head2 divider_best_pair

    my $result = divider_best_pair($ratio, $series, $total_min, $total_max);

Calls C<rm_circuits_divider_best_pair> of the C library.

In plain words: C<< divider_best_pair(ratio, series, total_min, total_max) >>: C<< (r_top, r_bottom) >> of the series with the smallest relative error of C<< r_bottom / (r_top + r_bottom) >> and a total in range; an equal error takes the smaller total. No C<< _u >> or C<< _propagate >> form (a step function; see C<< docs/expansion/networks.md >>).

Units: ohm.
Valid input: ratio above 0 and below 1; 0 E<ltE<gt> total_min E<ltE<gt>= total_max E<ltE<gt>= 1e15.

Returns: a list: top: a number; bottom: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub divider_best_pair { return call( 'divider_best_pair', 'ratio:f64 series:series total_min:f64 total_max:f64 > top:f64 bottom:f64', @_ ) }

=head2 e_series_above

    my $result = e_series_above($value, $series);

Calls C<rm_circuits_e_series_above> of the C library.

In plain words: C<< e_series_above(value, series) >>: the smallest series value at least C<< value >>. Forms: C<< e_series_above_u >>, C<< e_series_above_propagate >>.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_above { return call( 'e_series_above', 'value:f64 series:series > out:f64', @_ ) }

=head2 e_series_above_propagate

    my $result = e_series_above_propagate($series, $values, $std_devs, $correlation);

Like C<e_series_above>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_above_propagate { return call( 'e_series_above_propagate', 'series:series input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 e_series_above_u

    my $result = e_series_above_u($value, $series);

Like C<e_series_above>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_above_u { return call( 'e_series_above_u', 'value:measured series:series > out:uncertain', @_ ) }

=head2 e_series_below

    my $result = e_series_below($value, $series);

Calls C<rm_circuits_e_series_below> of the C library.

In plain words: C<< e_series_below(value, series) >>: the largest series value at most C<< value >>. Forms: C<< e_series_below_u >>, C<< e_series_below_propagate >>.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_below { return call( 'e_series_below', 'value:f64 series:series > out:f64', @_ ) }

=head2 e_series_below_propagate

    my $result = e_series_below_propagate($series, $values, $std_devs, $correlation);

Like C<e_series_below>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_below_propagate { return call( 'e_series_below_propagate', 'series:series input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 e_series_below_u

    my $result = e_series_below_u($value, $series);

Like C<e_series_below>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_below_u { return call( 'e_series_below_u', 'value:measured series:series > out:uncertain', @_ ) }

=head2 e_series_values

    my $result = e_series_values($series);

Calls C<rm_circuits_e_series_values> of the C library.

In plain words: C<< e_series_values(series) >>: the digits (mantissa times 100) of E3, E6, E12, E24, E48, E96 or E192.

Units: mantissa times 100 (no unit).
Valid input: every Series.

Returns: an array of integers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub e_series_values { return Math::RiceMath::Circuits::Core::e_series_values(@_) }

=head2 identity

    my $result = identity($value);

Calls C<rm_circuits_identity> of the C library.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub identity { return call( 'identity', 'value:f64 > out:f64', @_ ) }

=head2 impedance_rlc_parallel

    my $result = impedance_rlc_parallel($frequency_hz, $r, $inductance_h, $capacitance_f);

Calls C<rm_circuits_impedance_rlc_parallel> of the C library.

In plain words: C<< impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f) >> and C<< impedance_rlc_parallel(...) >>: an C<< Impedance >> with C<< real >>, C<< imag >>, C<< magnitude >> (ohm) and C<< phase_rad >>. At resonance the series impedance is C<< r >>. The C<< _u >> forms give four C<< Uncertain >> numbers (real, imag, magnitude, phase); the C<< _propagate >> forms give a C<< PropagatedSet >> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: all four above 0.

Returns: a hash with real, imag, magnitude and phase_rad.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_parallel { return call( 'impedance_rlc_parallel', 'frequency_hz:f64 r:f64 inductance_h:f64 capacitance_f:f64 > out:impedance', @_ ) }

=head2 impedance_rlc_parallel_propagate

    my $result = impedance_rlc_parallel_propagate($values, $std_devs, $correlation);

Like C<impedance_rlc_parallel>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: all four above 0.

Returns: a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_parallel_propagate { return call( 'impedance_rlc_parallel_propagate', 'input:group:4 > result:uncertains:4 jacobian:f64sOut:16', @_ ) }

=head2 impedance_rlc_parallel_u

    my $result = impedance_rlc_parallel_u($frequency_hz, $r, $inductance_h, $capacitance_f);

Like C<impedance_rlc_parallel>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: all four above 0.

Returns: an array of hashes with value, std_dev and warning.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_parallel_u { return call( 'impedance_rlc_parallel_u', 'frequency_hz:measured r:measured inductance_h:measured capacitance_f:measured > out:uncertains:4', @_ ) }

=head2 impedance_rlc_series

    my $result = impedance_rlc_series($frequency_hz, $r, $inductance_h, $capacitance_f);

Calls C<rm_circuits_impedance_rlc_series> of the C library.

In plain words: C<< impedance_rlc_series(frequency_hz, r, inductance_h, capacitance_f) >> and C<< impedance_rlc_parallel(...) >>: an C<< Impedance >> with C<< real >>, C<< imag >>, C<< magnitude >> (ohm) and C<< phase_rad >>. At resonance the series impedance is C<< r >>. The C<< _u >> forms give four C<< Uncertain >> numbers (real, imag, magnitude, phase); the C<< _propagate >> forms give a C<< PropagatedSet >> with the Jacobian. A magnitude of exactly 0 has no derivative of the phase and gives an error.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.

Returns: a hash with real, imag, magnitude and phase_rad.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_series { return call( 'impedance_rlc_series', 'frequency_hz:f64 r:f64 inductance_h:f64 capacitance_f:f64 > out:impedance', @_ ) }

=head2 impedance_rlc_series_propagate

    my $result = impedance_rlc_series_propagate($values, $std_devs, $correlation);

Like C<impedance_rlc_series>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.

Returns: a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_series_propagate { return call( 'impedance_rlc_series_propagate', 'input:group:4 > result:uncertains:4 jacobian:f64sOut:16', @_ ) }

=head2 impedance_rlc_series_u

    my $result = impedance_rlc_series_u($frequency_hz, $r, $inductance_h, $capacitance_f);

Like C<impedance_rlc_series>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, H, F -E<gt> ohm (real, imag, magnitude), rad (phase).
Valid input: frequency and capacitance above 0; r and inductance not negative.

Returns: an array of hashes with value, std_dev and warning.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub impedance_rlc_series_u { return call( 'impedance_rlc_series_u', 'frequency_hz:measured r:measured inductance_h:measured capacitance_f:measured > out:uncertains:4', @_ ) }

=head2 inductor_energy_j

    my $result = inductor_energy_j($inductance_h, $current);

Calls C<rm_circuits_inductor_energy_j> of the C library.

In plain words: C<< capacitor_energy_j(capacitance_f, voltage) >>: C V^2 / 2. C<< inductor_energy_j(inductance_h, current) >>: L I^2 / 2.

Units: H, A -E<gt> J.
Valid input: inductance finite and not negative; current finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub inductor_energy_j { return call( 'inductor_energy_j', 'inductance_h:f64 current:f64 > out:f64', @_ ) }

=head2 inductor_energy_j_propagate

    my $result = inductor_energy_j_propagate($values, $std_devs, $correlation);

Like C<inductor_energy_j>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: H, A -E<gt> J.
Valid input: inductance finite and not negative; current finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub inductor_energy_j_propagate { return call( 'inductor_energy_j_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 inductor_energy_j_u

    my $result = inductor_energy_j_u($inductance_h, $current);

Like C<inductor_energy_j>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: H, A -E<gt> J.
Valid input: inductance finite and not negative; current finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub inductor_energy_j_u { return call( 'inductor_energy_j_u', 'inductance_h:measured current:measured > out:uncertain', @_ ) }

=head2 is_e_series

    my $result = is_e_series($value, $series);

Calls C<rm_circuits_is_e_series> of the C library.

In plain words: C<< is_e_series(value, series) >>: true when C<< value >> is a series value in some decade.

Units: any unit.
Valid input: any f64; false outside 1e-12 to 1e15.

Returns: 1 or 0.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub is_e_series { return call( 'is_e_series', 'value:f64 series:series > out:bool', @_ ) }

=head2 lc_resonance_hz

    my $result = lc_resonance_hz($inductance_h, $capacitance_f);

Calls C<rm_circuits_lc_resonance_hz> of the C library.

In plain words: C<< lc_resonance_hz(inductance_h, capacitance_f) >>: 1 / (2 pi sqrt(L C)). C<< quality_factor_series(r, inductance_h, capacitance_f) >>: sqrt(L / C) / R. C<< quality_factor_parallel(...) >>: R sqrt(C / L). C<< bandwidth_hz(center_hz, q) >>: center_hz / q.

Units: H, F -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub lc_resonance_hz { return call( 'lc_resonance_hz', 'inductance_h:f64 capacitance_f:f64 > out:f64', @_ ) }

=head2 lc_resonance_hz_propagate

    my $result = lc_resonance_hz_propagate($values, $std_devs, $correlation);

Like C<lc_resonance_hz>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: H, F -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub lc_resonance_hz_propagate { return call( 'lc_resonance_hz_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 lc_resonance_hz_u

    my $result = lc_resonance_hz_u($inductance_h, $capacitance_f);

Like C<lc_resonance_hz>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: H, F -E<gt> Hz.
Valid input: both finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub lc_resonance_hz_u { return call( 'lc_resonance_hz_u', 'inductance_h:measured capacitance_f:measured > out:uncertain', @_ ) }

=head2 led_resistor

    my $result = led_resistor($v_supply, $v_forward, $current_a);

Calls C<rm_circuits_led_resistor> of the C library.

In plain words: C<< led_resistor(v_supply, v_forward, current_a) >>: (v_supply - v_forward) / current_a, in ohm. Example: C<< led_resistor(5.0, 2.0, 0.02) >> is 150. C<< led_resistor_power_w(...) >>: the heat in the resistor, in watt. Errors: C<< v_supply >> not above C<< v_forward >>, C<< current_a >> not above 0.

Units: V, V, A -E<gt> ohm.
Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor { return call( 'led_resistor', 'v_supply:f64 v_forward:f64 current_a:f64 > out:f64', @_ ) }

=head2 led_resistor_power_w

    my $result = led_resistor_power_w($v_supply, $v_forward, $current_a);

Calls C<rm_circuits_led_resistor_power_w> of the C library.

In plain words: C<< led_resistor(v_supply, v_forward, current_a) >>: (v_supply - v_forward) / current_a, in ohm. Example: C<< led_resistor(5.0, 2.0, 0.02) >> is 150. C<< led_resistor_power_w(...) >>: the heat in the resistor, in watt. Errors: C<< v_supply >> not above C<< v_forward >>, C<< current_a >> not above 0.

Units: V, V, A -E<gt> W.
Valid input: as led_resistor.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor_power_w { return call( 'led_resistor_power_w', 'v_supply:f64 v_forward:f64 current_a:f64 > out:f64', @_ ) }

=head2 led_resistor_power_w_propagate

    my $result = led_resistor_power_w_propagate($values, $std_devs, $correlation);

Like C<led_resistor_power_w>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, V, A -E<gt> W.
Valid input: as led_resistor.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor_power_w_propagate { return call( 'led_resistor_power_w_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 led_resistor_power_w_u

    my $result = led_resistor_power_w_u($v_supply, $v_forward, $current_a);

Like C<led_resistor_power_w>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, V, A -E<gt> W.
Valid input: as led_resistor.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor_power_w_u { return call( 'led_resistor_power_w_u', 'v_supply:measured v_forward:measured current_a:measured > out:uncertain', @_ ) }

=head2 led_resistor_propagate

    my $result = led_resistor_propagate($values, $std_devs, $correlation);

Like C<led_resistor>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, V, A -E<gt> ohm.
Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor_propagate { return call( 'led_resistor_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 led_resistor_u

    my $result = led_resistor_u($v_supply, $v_forward, $current_a);

Like C<led_resistor>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, V, A -E<gt> ohm.
Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub led_resistor_u { return call( 'led_resistor_u', 'v_supply:measured v_forward:measured current_a:measured > out:uncertain', @_ ) }

=head2 nearest_e_series

    my $result = nearest_e_series($value, $series);

Calls C<rm_circuits_nearest_e_series> of the C library.

In plain words: C<< nearest_e_series(value, series) >>: the series value nearest by ratio. Forms: C<< nearest_e_series_u >>, C<< nearest_e_series_propagate >>. Errors: C<< value >> out of range.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub nearest_e_series { return call( 'nearest_e_series', 'value:f64 series:series > out:f64', @_ ) }

=head2 nearest_e_series_propagate

    my $result = nearest_e_series_propagate($series, $values, $std_devs, $correlation);

Like C<nearest_e_series>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub nearest_e_series_propagate { return call( 'nearest_e_series_propagate', 'series:series input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 nearest_e_series_u

    my $result = nearest_e_series_u($value, $series);

Like C<nearest_e_series>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: any unit of the part (ohm, farad, ...).
Valid input: value finite, from 1e-12 to 1e15.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub nearest_e_series_u { return call( 'nearest_e_series_u', 'value:measured series:series > out:uncertain', @_ ) }

=head2 ohms_law_current

    my $result = ohms_law_current($voltage, $resistance);

Calls C<rm_circuits_ohms_law_current> of the C library.

In plain words: C<< ohms_law_current(voltage, resistance) >>: V / R (A). Errors: C<< resistance >> above 0.

Units: V, ohm -E<gt> A.
Valid input: voltage finite; resistance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_current { return call( 'ohms_law_current', 'voltage:f64 resistance:f64 > out:f64', @_ ) }

=head2 ohms_law_current_propagate

    my $result = ohms_law_current_propagate($values, $std_devs, $correlation);

Like C<ohms_law_current>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm -E<gt> A.
Valid input: voltage finite; resistance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_current_propagate { return call( 'ohms_law_current_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 ohms_law_current_u

    my $result = ohms_law_current_u($voltage, $resistance);

Like C<ohms_law_current>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm -E<gt> A.
Valid input: voltage finite; resistance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_current_u { return call( 'ohms_law_current_u', 'voltage:measured resistance:measured > out:uncertain', @_ ) }

=head2 ohms_law_resistance

    my $result = ohms_law_resistance($voltage, $current);

Calls C<rm_circuits_ohms_law_resistance> of the C library.

In plain words: C<< ohms_law_resistance(voltage, current) >>: V / I (ohm). Errors: C<< current >> above 0.

Units: V, A -E<gt> ohm.
Valid input: voltage finite; current finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_resistance { return call( 'ohms_law_resistance', 'voltage:f64 current:f64 > out:f64', @_ ) }

=head2 ohms_law_resistance_propagate

    my $result = ohms_law_resistance_propagate($values, $std_devs, $correlation);

Like C<ohms_law_resistance>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, A -E<gt> ohm.
Valid input: voltage finite; current finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_resistance_propagate { return call( 'ohms_law_resistance_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 ohms_law_resistance_u

    my $result = ohms_law_resistance_u($voltage, $current);

Like C<ohms_law_resistance>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, A -E<gt> ohm.
Valid input: voltage finite; current finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_resistance_u { return call( 'ohms_law_resistance_u', 'voltage:measured current:measured > out:uncertain', @_ ) }

=head2 ohms_law_voltage

    my $result = ohms_law_voltage($current, $resistance);

Calls C<rm_circuits_ohms_law_voltage> of the C library.

In plain words: C<< ohms_law_voltage(current, resistance) >>: I R (V). Errors: C<< current >>, C<< resistance >> (not negative).

Units: A, ohm -E<gt> V.
Valid input: current finite; resistance finite and not negative; result finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_voltage { return call( 'ohms_law_voltage', 'current:f64 resistance:f64 > out:f64', @_ ) }

=head2 ohms_law_voltage_propagate

    my $result = ohms_law_voltage_propagate($values, $std_devs, $correlation);

Like C<ohms_law_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: A, ohm -E<gt> V.
Valid input: current finite; resistance finite and not negative; result finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_voltage_propagate { return call( 'ohms_law_voltage_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 ohms_law_voltage_u

    my $result = ohms_law_voltage_u($current, $resistance);

Like C<ohms_law_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: A, ohm -E<gt> V.
Valid input: current finite; resistance finite and not negative; result finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub ohms_law_voltage_u { return call( 'ohms_law_voltage_u', 'current:measured resistance:measured > out:uncertain', @_ ) }

=head2 opamp_bandwidth_hz

    my $result = opamp_bandwidth_hz($gain_bandwidth_hz, $noise_gain);

Calls C<rm_circuits_opamp_bandwidth_hz> of the C library.

In plain words: C<< opamp_gain_inverting(r_f, r_in) >>: -r_f / r_in. C<< opamp_gain_noninverting(r_f, r_g) >>: 1 + r_f / r_g. C<< opamp_output_difference(gain, v_plus, v_minus) >>: gain (v_plus - v_minus), not clipped to the supply. C<< opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain) >>: gain_bandwidth_hz / noise_gain.

Units: Hz, none -E<gt> Hz.
Valid input: both above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_bandwidth_hz { return call( 'opamp_bandwidth_hz', 'gain_bandwidth_hz:f64 noise_gain:f64 > out:f64', @_ ) }

=head2 opamp_bandwidth_hz_propagate

    my $result = opamp_bandwidth_hz_propagate($values, $std_devs, $correlation);

Like C<opamp_bandwidth_hz>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, none -E<gt> Hz.
Valid input: both above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_bandwidth_hz_propagate { return call( 'opamp_bandwidth_hz_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 opamp_bandwidth_hz_u

    my $result = opamp_bandwidth_hz_u($gain_bandwidth_hz, $noise_gain);

Like C<opamp_bandwidth_hz>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, none -E<gt> Hz.
Valid input: both above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_bandwidth_hz_u { return call( 'opamp_bandwidth_hz_u', 'gain_bandwidth_hz:measured noise_gain:measured > out:uncertain', @_ ) }

=head2 opamp_gain_inverting

    my $result = opamp_gain_inverting($r_f, $r_in);

Calls C<rm_circuits_opamp_gain_inverting> of the C library.

In plain words: C<< opamp_gain_inverting(r_f, r_in) >>: -r_f / r_in. C<< opamp_gain_noninverting(r_f, r_g) >>: 1 + r_f / r_g. C<< opamp_output_difference(gain, v_plus, v_minus) >>: gain (v_plus - v_minus), not clipped to the supply. C<< opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain) >>: gain_bandwidth_hz / noise_gain.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_in above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_inverting { return call( 'opamp_gain_inverting', 'r_f:f64 r_in:f64 > out:f64', @_ ) }

=head2 opamp_gain_inverting_propagate

    my $result = opamp_gain_inverting_propagate($values, $std_devs, $correlation);

Like C<opamp_gain_inverting>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_in above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_inverting_propagate { return call( 'opamp_gain_inverting_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 opamp_gain_inverting_u

    my $result = opamp_gain_inverting_u($r_f, $r_in);

Like C<opamp_gain_inverting>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_in above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_inverting_u { return call( 'opamp_gain_inverting_u', 'r_f:measured r_in:measured > out:uncertain', @_ ) }

=head2 opamp_gain_noninverting

    my $result = opamp_gain_noninverting($r_f, $r_g);

Calls C<rm_circuits_opamp_gain_noninverting> of the C library.

In plain words: C<< opamp_gain_inverting(r_f, r_in) >>: -r_f / r_in. C<< opamp_gain_noninverting(r_f, r_g) >>: 1 + r_f / r_g. C<< opamp_output_difference(gain, v_plus, v_minus) >>: gain (v_plus - v_minus), not clipped to the supply. C<< opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain) >>: gain_bandwidth_hz / noise_gain.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_g above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_noninverting { return call( 'opamp_gain_noninverting', 'r_f:f64 r_g:f64 > out:f64', @_ ) }

=head2 opamp_gain_noninverting_propagate

    my $result = opamp_gain_noninverting_propagate($values, $std_devs, $correlation);

Like C<opamp_gain_noninverting>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_g above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_noninverting_propagate { return call( 'opamp_gain_noninverting_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 opamp_gain_noninverting_u

    my $result = opamp_gain_noninverting_u($r_f, $r_g);

Like C<opamp_gain_noninverting>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, ohm -E<gt> none.
Valid input: r_f not negative; r_g above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_gain_noninverting_u { return call( 'opamp_gain_noninverting_u', 'r_f:measured r_g:measured > out:uncertain', @_ ) }

=head2 opamp_output_difference

    my $result = opamp_output_difference($gain, $v_plus, $v_minus);

Calls C<rm_circuits_opamp_output_difference> of the C library.

In plain words: C<< opamp_gain_inverting(r_f, r_in) >>: -r_f / r_in. C<< opamp_gain_noninverting(r_f, r_g) >>: 1 + r_f / r_g. C<< opamp_output_difference(gain, v_plus, v_minus) >>: gain (v_plus - v_minus), not clipped to the supply. C<< opamp_bandwidth_hz(gain_bandwidth_hz, noise_gain) >>: gain_bandwidth_hz / noise_gain.

Units: none, V, V -E<gt> V.
Valid input: all finite; result finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_output_difference { return call( 'opamp_output_difference', 'gain:f64 v_plus:f64 v_minus:f64 > out:f64', @_ ) }

=head2 opamp_output_difference_propagate

    my $result = opamp_output_difference_propagate($values, $std_devs, $correlation);

Like C<opamp_output_difference>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: none, V, V -E<gt> V.
Valid input: all finite; result finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_output_difference_propagate { return call( 'opamp_output_difference_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 opamp_output_difference_u

    my $result = opamp_output_difference_u($gain, $v_plus, $v_minus);

Like C<opamp_output_difference>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: none, V, V -E<gt> V.
Valid input: all finite; result finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub opamp_output_difference_u { return call( 'opamp_output_difference_u', 'gain:measured v_plus:measured v_minus:measured > out:uncertain', @_ ) }

=head2 parallel

    my $result = parallel($values);

Calls C<rm_circuits_parallel> of the C library.

In plain words: C<< series(values) >>, C<< parallel(values) >>, C<< capacitors_series(values) >>, C<< capacitors_parallel(values) >>: sum, or one over the sum of the reciprocals. A slice has a C<< _u >> form (independent inputs) and no C<< _propagate >> form (C<< spec/uncertainty.md >> section 2). Errors: C<< values >>.

Units: ohm.
Valid input: at least one value; each finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub parallel { return call( 'parallel', 'values:f64s > out:f64', @_ ) }

=head2 parallel_exact

    my $result = parallel_exact($values);

Calls C<rm_circuits_parallel_exact> of the C library.

In plain words: C<< parallel_exact(values) >>: integers in, the exact parallel value as C<< (numerator, denominator) >> in lowest terms; an error on 0, an empty slice or an overflow of C<< u64 >>. Example: C<< [2, 3] >> gives C<< (6, 5) >>.

Units: any unit of the integers -E<gt> (numerator, denominator).
Valid input: at least one value; each above 0; the fraction fits in u64.

Returns: a list: numerator: an integer; denominator: an integer.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub parallel_exact { return call( 'parallel_exact', 'values:u64s > numerator:u64 denominator:u64', @_ ) }

=head2 parallel_u

    my $result = parallel_u($values);

Like C<parallel>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm.
Valid input: at least one value; each finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub parallel_u { return call( 'parallel_u', 'values:measureds > out:uncertain', @_ ) }

=head2 power_from_current

    my $result = power_from_current($current, $resistance);

Calls C<rm_circuits_power_from_current> of the C library.

In plain words: C<< power_from_voltage(voltage, resistance) >>: V^2 / R (W). C<< power_from_current(current, resistance) >>: I^2 R (W).

Units: A, ohm -E<gt> W.
Valid input: current finite; resistance finite and not negative.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_current { return call( 'power_from_current', 'current:f64 resistance:f64 > out:f64', @_ ) }

=head2 power_from_current_propagate

    my $result = power_from_current_propagate($values, $std_devs, $correlation);

Like C<power_from_current>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: A, ohm -E<gt> W.
Valid input: current finite; resistance finite and not negative.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_current_propagate { return call( 'power_from_current_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 power_from_current_u

    my $result = power_from_current_u($current, $resistance);

Like C<power_from_current>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: A, ohm -E<gt> W.
Valid input: current finite; resistance finite and not negative.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_current_u { return call( 'power_from_current_u', 'current:measured resistance:measured > out:uncertain', @_ ) }

=head2 power_from_voltage

    my $result = power_from_voltage($voltage, $resistance);

Calls C<rm_circuits_power_from_voltage> of the C library.

In plain words: C<< power_from_voltage(voltage, resistance) >>: V^2 / R (W). C<< power_from_current(current, resistance) >>: I^2 R (W).

Units: V, ohm -E<gt> W.
Valid input: voltage finite; resistance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_voltage { return call( 'power_from_voltage', 'voltage:f64 resistance:f64 > out:f64', @_ ) }

=head2 power_from_voltage_propagate

    my $result = power_from_voltage_propagate($values, $std_devs, $correlation);

Like C<power_from_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm -E<gt> W.
Valid input: voltage finite; resistance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_voltage_propagate { return call( 'power_from_voltage_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 power_from_voltage_u

    my $result = power_from_voltage_u($voltage, $resistance);

Like C<power_from_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm -E<gt> W.
Valid input: voltage finite; resistance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_from_voltage_u { return call( 'power_from_voltage_u', 'voltage:measured resistance:measured > out:uncertain', @_ ) }

=head2 power_ratio_from_db

    my $result = power_ratio_from_db($db);

Calls C<rm_circuits_power_ratio_from_db> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_ratio_from_db { return call( 'power_ratio_from_db', 'db:f64 > out:f64', @_ ) }

=head2 power_ratio_from_db_propagate

    my $result = power_ratio_from_db_propagate($values, $std_devs, $correlation);

Like C<power_ratio_from_db>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_ratio_from_db_propagate { return call( 'power_ratio_from_db_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 power_ratio_from_db_u

    my $result = power_ratio_from_db_u($db);

Like C<power_ratio_from_db>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: dB -E<gt> none.
Valid input: db finite; result finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub power_ratio_from_db_u { return call( 'power_ratio_from_db_u', 'db:measured > out:uncertain', @_ ) }

=head2 quality_factor_parallel

    my $result = quality_factor_parallel($r, $inductance_h, $capacitance_f);

Calls C<rm_circuits_quality_factor_parallel> of the C library.

In plain words: C<< lc_resonance_hz(inductance_h, capacitance_f) >>: 1 / (2 pi sqrt(L C)). C<< quality_factor_series(r, inductance_h, capacitance_f) >>: sqrt(L / C) / R. C<< quality_factor_parallel(...) >>: R sqrt(C / L). C<< bandwidth_hz(center_hz, q) >>: center_hz / q.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_parallel { return call( 'quality_factor_parallel', 'r:f64 inductance_h:f64 capacitance_f:f64 > out:f64', @_ ) }

=head2 quality_factor_parallel_propagate

    my $result = quality_factor_parallel_propagate($values, $std_devs, $correlation);

Like C<quality_factor_parallel>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_parallel_propagate { return call( 'quality_factor_parallel_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 quality_factor_parallel_u

    my $result = quality_factor_parallel_u($r, $inductance_h, $capacitance_f);

Like C<quality_factor_parallel>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_parallel_u { return call( 'quality_factor_parallel_u', 'r:measured inductance_h:measured capacitance_f:measured > out:uncertain', @_ ) }

=head2 quality_factor_series

    my $result = quality_factor_series($r, $inductance_h, $capacitance_f);

Calls C<rm_circuits_quality_factor_series> of the C library.

In plain words: C<< lc_resonance_hz(inductance_h, capacitance_f) >>: 1 / (2 pi sqrt(L C)). C<< quality_factor_series(r, inductance_h, capacitance_f) >>: sqrt(L / C) / R. C<< quality_factor_parallel(...) >>: R sqrt(C / L). C<< bandwidth_hz(center_hz, q) >>: center_hz / q.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_series { return call( 'quality_factor_series', 'r:f64 inductance_h:f64 capacitance_f:f64 > out:f64', @_ ) }

=head2 quality_factor_series_propagate

    my $result = quality_factor_series_propagate($values, $std_devs, $correlation);

Like C<quality_factor_series>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_series_propagate { return call( 'quality_factor_series_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 quality_factor_series_u

    my $result = quality_factor_series_u($r, $inductance_h, $capacitance_f);

Like C<quality_factor_series>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, H, F -E<gt> number.
Valid input: all finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub quality_factor_series_u { return call( 'quality_factor_series_u', 'r:measured inductance_h:measured capacitance_f:measured > out:uncertain', @_ ) }

=head2 rc_charge_voltage

    my $result = rc_charge_voltage($v_in, $r, $c, $time_s);

Calls C<rm_circuits_rc_charge_voltage> of the C library.

In plain words: C<< rc_charge_voltage(v_in, r, c, time_s) >>: v_in (1 - exp(-t / (R C))). C<< rc_discharge_voltage(v_start, r, c, time_s) >>: v_start exp(-t / (R C)). C<< rc_time_to_voltage(v_in, r, c, v_target) >>: the time to charge from 0 V to C<< v_target >>, -R C ln(1 - v_target / v_in); C<< v_target >> must be below C<< v_in >> in magnitude.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_in finite; r and c above 0; time not negative.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_charge_voltage { return call( 'rc_charge_voltage', 'v_in:f64 r:f64 c:f64 time_s:f64 > out:f64', @_ ) }

=head2 rc_charge_voltage_propagate

    my $result = rc_charge_voltage_propagate($values, $std_devs, $correlation);

Like C<rc_charge_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_in finite; r and c above 0; time not negative.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_charge_voltage_propagate { return call( 'rc_charge_voltage_propagate', 'input:group:4 > result:uncertain gradient:f64sOut:4', @_ ) }

=head2 rc_charge_voltage_u

    my $result = rc_charge_voltage_u($v_in, $r, $c, $time_s);

Like C<rc_charge_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_in finite; r and c above 0; time not negative.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_charge_voltage_u { return call( 'rc_charge_voltage_u', 'v_in:measured r:measured c:measured time_s:measured > out:uncertain', @_ ) }

=head2 rc_cutoff_hz

    my $result = rc_cutoff_hz($r, $c);

Calls C<rm_circuits_rc_cutoff_hz> of the C library.

In plain words: C<< rc_cutoff_hz(r, c) >>: 1 / (2 pi R C). C<< rl_cutoff_hz(r, inductance_h) >>: R / (2 pi L).

Units: ohm, F -E<gt> Hz.
Valid input: r and c finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_cutoff_hz { return call( 'rc_cutoff_hz', 'r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_cutoff_hz_propagate

    my $result = rc_cutoff_hz_propagate($values, $std_devs, $correlation);

Like C<rc_cutoff_hz>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, F -E<gt> Hz.
Valid input: r and c finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_cutoff_hz_propagate { return call( 'rc_cutoff_hz_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 rc_cutoff_hz_u

    my $result = rc_cutoff_hz_u($r, $c);

Like C<rc_cutoff_hz>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, F -E<gt> Hz.
Valid input: r and c finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_cutoff_hz_u { return call( 'rc_cutoff_hz_u', 'r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_discharge_voltage

    my $result = rc_discharge_voltage($v_start, $r, $c, $time_s);

Calls C<rm_circuits_rc_discharge_voltage> of the C library.

In plain words: C<< rc_charge_voltage(v_in, r, c, time_s) >>: v_in (1 - exp(-t / (R C))). C<< rc_discharge_voltage(v_start, r, c, time_s) >>: v_start exp(-t / (R C)). C<< rc_time_to_voltage(v_in, r, c, v_target) >>: the time to charge from 0 V to C<< v_target >>, -R C ln(1 - v_target / v_in); C<< v_target >> must be below C<< v_in >> in magnitude.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_start finite; r and c above 0; time not negative.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_discharge_voltage { return call( 'rc_discharge_voltage', 'v_start:f64 r:f64 c:f64 time_s:f64 > out:f64', @_ ) }

=head2 rc_discharge_voltage_propagate

    my $result = rc_discharge_voltage_propagate($values, $std_devs, $correlation);

Like C<rc_discharge_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_start finite; r and c above 0; time not negative.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_discharge_voltage_propagate { return call( 'rc_discharge_voltage_propagate', 'input:group:4 > result:uncertain gradient:f64sOut:4', @_ ) }

=head2 rc_discharge_voltage_u

    my $result = rc_discharge_voltage_u($v_start, $r, $c, $time_s);

Like C<rc_discharge_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm, F, s -E<gt> V.
Valid input: v_start finite; r and c above 0; time not negative.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_discharge_voltage_u { return call( 'rc_discharge_voltage_u', 'v_start:measured r:measured c:measured time_s:measured > out:uncertain', @_ ) }

=head2 rc_highpass_gain

    my $result = rc_highpass_gain($frequency_hz, $r, $c);

Calls C<rm_circuits_rc_highpass_gain> of the C library.

In plain words: C<< rc_lowpass_gain(frequency_hz, r, c) >> and C<< rc_highpass_gain(...) >>: the gain, 1 / sqrt(2) at the cutoff. C<< rc_lowpass_phase_rad(...) >> (0 to -pi/2) and C<< rc_highpass_phase_rad(...) >> (pi/2 to 0).

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_gain { return call( 'rc_highpass_gain', 'frequency_hz:f64 r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_highpass_gain_propagate

    my $result = rc_highpass_gain_propagate($values, $std_devs, $correlation);

Like C<rc_highpass_gain>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_gain_propagate { return call( 'rc_highpass_gain_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 rc_highpass_gain_u

    my $result = rc_highpass_gain_u($frequency_hz, $r, $c);

Like C<rc_highpass_gain>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_gain_u { return call( 'rc_highpass_gain_u', 'frequency_hz:measured r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_highpass_phase_rad

    my $result = rc_highpass_phase_rad($frequency_hz, $r, $c);

Calls C<rm_circuits_rc_highpass_phase_rad> of the C library.

In plain words: C<< rc_lowpass_gain(frequency_hz, r, c) >> and C<< rc_highpass_gain(...) >>: the gain, 1 / sqrt(2) at the cutoff. C<< rc_lowpass_phase_rad(...) >> (0 to -pi/2) and C<< rc_highpass_phase_rad(...) >> (pi/2 to 0).

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_phase_rad { return call( 'rc_highpass_phase_rad', 'frequency_hz:f64 r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_highpass_phase_rad_propagate

    my $result = rc_highpass_phase_rad_propagate($values, $std_devs, $correlation);

Like C<rc_highpass_phase_rad>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_phase_rad_propagate { return call( 'rc_highpass_phase_rad_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 rc_highpass_phase_rad_u

    my $result = rc_highpass_phase_rad_u($frequency_hz, $r, $c);

Like C<rc_highpass_phase_rad>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_highpass_phase_rad_u { return call( 'rc_highpass_phase_rad_u', 'frequency_hz:measured r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_lowpass_gain

    my $result = rc_lowpass_gain($frequency_hz, $r, $c);

Calls C<rm_circuits_rc_lowpass_gain> of the C library.

In plain words: C<< rc_lowpass_gain(frequency_hz, r, c) >> and C<< rc_highpass_gain(...) >>: the gain, 1 / sqrt(2) at the cutoff. C<< rc_lowpass_phase_rad(...) >> (0 to -pi/2) and C<< rc_highpass_phase_rad(...) >> (pi/2 to 0).

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_gain { return call( 'rc_lowpass_gain', 'frequency_hz:f64 r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_lowpass_gain_propagate

    my $result = rc_lowpass_gain_propagate($values, $std_devs, $correlation);

Like C<rc_lowpass_gain>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_gain_propagate { return call( 'rc_lowpass_gain_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 rc_lowpass_gain_u

    my $result = rc_lowpass_gain_u($frequency_hz, $r, $c);

Like C<rc_lowpass_gain>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, F -E<gt> number.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_gain_u { return call( 'rc_lowpass_gain_u', 'frequency_hz:measured r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_lowpass_phase_rad

    my $result = rc_lowpass_phase_rad($frequency_hz, $r, $c);

Calls C<rm_circuits_rc_lowpass_phase_rad> of the C library.

In plain words: C<< rc_lowpass_gain(frequency_hz, r, c) >> and C<< rc_highpass_gain(...) >>: the gain, 1 / sqrt(2) at the cutoff. C<< rc_lowpass_phase_rad(...) >> (0 to -pi/2) and C<< rc_highpass_phase_rad(...) >> (pi/2 to 0).

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_phase_rad { return call( 'rc_lowpass_phase_rad', 'frequency_hz:f64 r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_lowpass_phase_rad_propagate

    my $result = rc_lowpass_phase_rad_propagate($values, $std_devs, $correlation);

Like C<rc_lowpass_phase_rad>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_phase_rad_propagate { return call( 'rc_lowpass_phase_rad_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 rc_lowpass_phase_rad_u

    my $result = rc_lowpass_phase_rad_u($frequency_hz, $r, $c);

Like C<rc_lowpass_phase_rad>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, ohm, F -E<gt> rad.
Valid input: frequency finite and not negative; r and c above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_lowpass_phase_rad_u { return call( 'rc_lowpass_phase_rad_u', 'frequency_hz:measured r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_pair_for_cutoff

    my $result = rc_pair_for_cutoff($frequency_hz, $series, $c_min_f, $c_max_f);

Calls C<rm_circuits_rc_pair_for_cutoff> of the C library.

In plain words: C<< rc_pair_for_cutoff(frequency_hz, series, c_min_f, c_max_f) >>: C<< (r, c) >> of the series with the smallest relative error of the cutoff and C<< c >> in range; an equal error takes the smaller C<< c >>, then the smaller C<< r >>. No C<< _u >> or C<< _propagate >> form (a step function; see C<< docs/expansion/reactance.md >>).

Units: Hz, series, F, F -E<gt> (ohm, F).
Valid input: frequency above 0; 0 E<ltE<gt> c_min_f E<ltE<gt>= c_max_f E<ltE<gt>= 1e15.

Returns: a list: r: a number; c: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_pair_for_cutoff { return call( 'rc_pair_for_cutoff', 'frequency_hz:f64 series:series c_min_f:f64 c_max_f:f64 > r:f64 c:f64', @_ ) }

=head2 rc_time_constant

    my $result = rc_time_constant($r, $c);

Calls C<rm_circuits_rc_time_constant> of the C library.

In plain words: C<< rc_time_constant(r, c) >>: R C in second. C<< rl_time_constant(inductance_h, r) >>: L / R.

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_constant { return call( 'rc_time_constant', 'r:f64 c:f64 > out:f64', @_ ) }

=head2 rc_time_constant_propagate

    my $result = rc_time_constant_propagate($values, $std_devs, $correlation);

Like C<rc_time_constant>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_constant_propagate { return call( 'rc_time_constant_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 rc_time_constant_u

    my $result = rc_time_constant_u($r, $c);

Like C<rc_time_constant>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_constant_u { return call( 'rc_time_constant_u', 'r:measured c:measured > out:uncertain', @_ ) }

=head2 rc_time_to_voltage

    my $result = rc_time_to_voltage($v_in, $r, $c, $v_target);

Calls C<rm_circuits_rc_time_to_voltage> of the C library.

In plain words: C<< rc_charge_voltage(v_in, r, c, time_s) >>: v_in (1 - exp(-t / (R C))). C<< rc_discharge_voltage(v_start, r, c, time_s) >>: v_start exp(-t / (R C)). C<< rc_time_to_voltage(v_in, r, c, v_target) >>: the time to charge from 0 V to C<< v_target >>, -R C ln(1 - v_target / v_in); C<< v_target >> must be below C<< v_in >> in magnitude.

Units: V, ohm, F, V -E<gt> s.
Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_to_voltage { return call( 'rc_time_to_voltage', 'v_in:f64 r:f64 c:f64 v_target:f64 > out:f64', @_ ) }

=head2 rc_time_to_voltage_propagate

    my $result = rc_time_to_voltage_propagate($values, $std_devs, $correlation);

Like C<rc_time_to_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm, F, V -E<gt> s.
Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_to_voltage_propagate { return call( 'rc_time_to_voltage_propagate', 'input:group:4 > result:uncertain gradient:f64sOut:4', @_ ) }

=head2 rc_time_to_voltage_u

    my $result = rc_time_to_voltage_u($v_in, $r, $c, $v_target);

Like C<rc_time_to_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm, F, V -E<gt> s.
Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rc_time_to_voltage_u { return call( 'rc_time_to_voltage_u', 'v_in:measured r:measured c:measured v_target:measured > out:uncertain', @_ ) }

=head2 reactance_capacitor

    my $result = reactance_capacitor($frequency_hz, $capacitance_f);

Calls C<rm_circuits_reactance_capacitor> of the C library.

In plain words: C<< reactance_capacitor(frequency_hz, capacitance_f) >>: 1 / (2 pi f C) in ohm. C<< reactance_inductor(frequency_hz, inductance_h) >>: 2 pi f L in ohm.

Units: Hz, F -E<gt> ohm.
Valid input: frequency and capacitance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_capacitor { return call( 'reactance_capacitor', 'frequency_hz:f64 capacitance_f:f64 > out:f64', @_ ) }

=head2 reactance_capacitor_propagate

    my $result = reactance_capacitor_propagate($values, $std_devs, $correlation);

Like C<reactance_capacitor>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, F -E<gt> ohm.
Valid input: frequency and capacitance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_capacitor_propagate { return call( 'reactance_capacitor_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 reactance_capacitor_u

    my $result = reactance_capacitor_u($frequency_hz, $capacitance_f);

Like C<reactance_capacitor>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, F -E<gt> ohm.
Valid input: frequency and capacitance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_capacitor_u { return call( 'reactance_capacitor_u', 'frequency_hz:measured capacitance_f:measured > out:uncertain', @_ ) }

=head2 reactance_inductor

    my $result = reactance_inductor($frequency_hz, $inductance_h);

Calls C<rm_circuits_reactance_inductor> of the C library.

In plain words: C<< reactance_capacitor(frequency_hz, capacitance_f) >>: 1 / (2 pi f C) in ohm. C<< reactance_inductor(frequency_hz, inductance_h) >>: 2 pi f L in ohm.

Units: Hz, H -E<gt> ohm.
Valid input: frequency and inductance finite and not negative.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_inductor { return call( 'reactance_inductor', 'frequency_hz:f64 inductance_h:f64 > out:f64', @_ ) }

=head2 reactance_inductor_propagate

    my $result = reactance_inductor_propagate($values, $std_devs, $correlation);

Like C<reactance_inductor>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: Hz, H -E<gt> ohm.
Valid input: frequency and inductance finite and not negative.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_inductor_propagate { return call( 'reactance_inductor_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 reactance_inductor_u

    my $result = reactance_inductor_u($frequency_hz, $inductance_h);

Like C<reactance_inductor>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: Hz, H -E<gt> ohm.
Valid input: frequency and inductance finite and not negative.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub reactance_inductor_u { return call( 'reactance_inductor_u', 'frequency_hz:measured inductance_h:measured > out:uncertain', @_ ) }

=head2 resistor_best_pair

    my $result = resistor_best_pair($value, $series);

Calls C<rm_circuits_resistor_best_pair> of the C library.

In plain words: C<< resistor_best_pair(value, series) >>: one part, two in series or two in parallel; the result is a C<< ResistorPair >> (C<< kind >>, C<< first >>, C<< second >>, C<< value >>). An equal error takes fewer parts. No C<< _u >> or C<< _propagate >> form.

Units: ohm.
Valid input: value finite, from 1e-12 to 1e15.

Returns: a hash with kind (single, series or parallel), first, second and value.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_best_pair { return call( 'resistor_best_pair', 'value:f64 series:series > out:pair', @_ ) }

=head2 resistor_color_code

    my $result = resistor_color_code($value, $tolerance_percent, $bands);

Calls C<rm_circuits_resistor_color_code> of the C library.

In plain words: C<< resistor_color_code(value, tolerance_percent, bands, out) >>: the bands (3, 4 or 5) of an exact value; reading them gives the value back. Forms: C<< _u >>, C<< _propagate >> (a step function: derivative 0, C<< Unavailable >> when the colours change within 2 standard deviations). Errors: C<< value >>, C<< tolerance_percent >>, C<< bands >>, C<< out >>. Not given: 6 bands (no temperature argument).

Units: ohm, percent.
Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

Returns: an array of colour names.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_color_code { return call( 'resistor_color_code', 'value:f64 tolerance_percent:f64 bands:usize > colors:colors:bands', @_ ) }

=head2 resistor_color_code_propagate

    my $result = resistor_color_code_propagate($tolerance_percent, $bands, $values, $std_devs, $correlation);

Like C<resistor_color_code>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, percent.
Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

Returns: a list: colors: an array of colour names; result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_color_code_propagate { return call( 'resistor_color_code_propagate', 'tolerance_percent:f64 bands:usize input:group:1 > colors:colors:bands result:uncertain gradient:f64sOut:1', @_ ) }

=head2 resistor_color_code_u

    my $result = resistor_color_code_u($value, $tolerance_percent, $bands);

Like C<resistor_color_code>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, percent.
Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.

Returns: a list: colors: an array of colour names; result: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_color_code_u { return call( 'resistor_color_code_u', 'value:measured tolerance_percent:f64 bands:usize > colors:colors:bands result:uncertain', @_ ) }

=head2 resistor_from_colors

    my $result = resistor_from_colors($bands);

Calls C<rm_circuits_resistor_from_colors> of the C library.

In plain words: C<< resistor_from_colors(bands) >>: value (ohm), tolerance (percent) and temperature coefficient (ppm/K, 6 bands) of 3, 4, 5 or 6 bands. Data in C<< spec/color_codes.tsv >>. Errors: C<< bands >>.

Units: ohm, percent, ppm per kelvin.
Valid input: 3 to 6 bands; each colour fits its place.

Returns: a hash with value, tolerance_percent and temp_coeff_ppm (undef when the code has no such band).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_from_colors { return call( 'resistor_from_colors', 'bands:colors > out:rcolors', @_ ) }

=head2 resistor_from_mark

    my $result = resistor_from_mark($text);

Calls C<rm_circuits_resistor_from_mark> of the C library.

In plain words: C<< resistor_from_mark(text) >>: ohm from C<< 472 >>, C<< 4702 >>, C<< 4R7 >>, C<< 4K7 >>, C<< 4M7 >>. Errors: C<< text >>.

Units: ohm.
Valid input: 3 or 4 characters, digits and at most one of R, K, M.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub resistor_from_mark { return call( 'resistor_from_mark', 'text:text > out:f64', @_ ) }

=head2 rl_cutoff_hz

    my $result = rl_cutoff_hz($r, $inductance_h);

Calls C<rm_circuits_rl_cutoff_hz> of the C library.

In plain words: C<< rc_cutoff_hz(r, c) >>: 1 / (2 pi R C). C<< rl_cutoff_hz(r, inductance_h) >>: R / (2 pi L).

Units: ohm, H -E<gt> Hz.
Valid input: r and inductance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_cutoff_hz { return call( 'rl_cutoff_hz', 'r:f64 inductance_h:f64 > out:f64', @_ ) }

=head2 rl_cutoff_hz_propagate

    my $result = rl_cutoff_hz_propagate($values, $std_devs, $correlation);

Like C<rl_cutoff_hz>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, H -E<gt> Hz.
Valid input: r and inductance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_cutoff_hz_propagate { return call( 'rl_cutoff_hz_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 rl_cutoff_hz_u

    my $result = rl_cutoff_hz_u($r, $inductance_h);

Like C<rl_cutoff_hz>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, H -E<gt> Hz.
Valid input: r and inductance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_cutoff_hz_u { return call( 'rl_cutoff_hz_u', 'r:measured inductance_h:measured > out:uncertain', @_ ) }

=head2 rl_time_constant

    my $result = rl_time_constant($inductance_h, $r);

Calls C<rm_circuits_rl_time_constant> of the C library.

In plain words: C<< rc_time_constant(r, c) >>: R C in second. C<< rl_time_constant(inductance_h, r) >>: L / R.

Units: H, ohm -E<gt> s.
Valid input: inductance and r finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_time_constant { return call( 'rl_time_constant', 'inductance_h:f64 r:f64 > out:f64', @_ ) }

=head2 rl_time_constant_propagate

    my $result = rl_time_constant_propagate($values, $std_devs, $correlation);

Like C<rl_time_constant>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: H, ohm -E<gt> s.
Valid input: inductance and r finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_time_constant_propagate { return call( 'rl_time_constant_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 rl_time_constant_u

    my $result = rl_time_constant_u($inductance_h, $r);

Like C<rl_time_constant>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: H, ohm -E<gt> s.
Valid input: inductance and r finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub rl_time_constant_u { return call( 'rl_time_constant_u', 'inductance_h:measured r:measured > out:uncertain', @_ ) }

=head2 series

    my $result = series($values);

Calls C<rm_circuits_series> of the C library.

In plain words: C<< series(values) >>, C<< parallel(values) >>, C<< capacitors_series(values) >>, C<< capacitors_parallel(values) >>: sum, or one over the sum of the reciprocals. A slice has a C<< _u >> form (independent inputs) and no C<< _propagate >> form (C<< spec/uncertainty.md >> section 2). Errors: C<< values >>.

Units: ohm.
Valid input: at least one value; each finite and not negative; sum finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub series { return call( 'series', 'values:f64s > out:f64', @_ ) }

=head2 series_tolerance_percent

    my $result = series_tolerance_percent($series);

Calls C<rm_circuits_series_tolerance_percent> of the C library.

In plain words: C<< series_tolerance_percent(series) >>: usual tolerance in percent (E3 40, E6 20, E12 10, E24 5, E48 2, E96 1, E192 0.5; data in C<< spec/e_series.tsv >>).

Units: percent.
Valid input: every Series.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub series_tolerance_percent { return call( 'series_tolerance_percent', 'series:series > out:f64', @_ ) }

=head2 series_u

    my $result = series_u($values);

Like C<series>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm.
Valid input: at least one value; each finite and not negative; sum finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub series_u { return call( 'series_u', 'values:measureds > out:uncertain', @_ ) }

=head2 timer_555_astable

    my $result = timer_555_astable($ra, $rb, $c);

Calls C<rm_circuits_timer_555_astable> of the C library.

In plain words: C<< timer_555_astable(ra, rb, c) >>: C<< Astable555 >> with C<< time_high_s >> ln 2 (ra + rb) c, C<< time_low_s >> ln 2 rb c, C<< period_s >> (the sum), C<< frequency_hz >> and C<< duty >> (above 1/2). C<< _u >> and C<< _propagate >> give five results. C<< timer_555_monostable(r, c) >>: ln 3 r c. C<< timer_555_parts(frequency_hz, duty, series, c) >>: C<< (ra, rb) >> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<< _u >> form (a step function).

Units: ohm, ohm, F -E<gt> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.

Returns: a hash with time_high_s, time_low_s, period_s, frequency_hz and duty.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_astable { return call( 'timer_555_astable', 'ra:f64 rb:f64 c:f64 > out:astable', @_ ) }

=head2 timer_555_astable_propagate

    my $result = timer_555_astable_propagate($values, $std_devs, $correlation);

Like C<timer_555_astable>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, ohm, F -E<gt> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.

Returns: a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_astable_propagate { return call( 'timer_555_astable_propagate', 'input:group:3 > result:uncertains:5 jacobian:f64sOut:15', @_ ) }

=head2 timer_555_astable_u

    my $result = timer_555_astable_u($ra, $rb, $c);

Like C<timer_555_astable>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, ohm, F -E<gt> s (high, low, period), Hz, duty.
Valid input: ra, rb and c finite and above 0.

Returns: an array of hashes with value, std_dev and warning.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_astable_u { return call( 'timer_555_astable_u', 'ra:measured rb:measured c:measured > out:uncertains:5', @_ ) }

=head2 timer_555_monostable

    my $result = timer_555_monostable($r, $c);

Calls C<rm_circuits_timer_555_monostable> of the C library.

In plain words: C<< timer_555_astable(ra, rb, c) >>: C<< Astable555 >> with C<< time_high_s >> ln 2 (ra + rb) c, C<< time_low_s >> ln 2 rb c, C<< period_s >> (the sum), C<< frequency_hz >> and C<< duty >> (above 1/2). C<< _u >> and C<< _propagate >> give five results. C<< timer_555_monostable(r, c) >>: ln 3 r c. C<< timer_555_parts(frequency_hz, duty, series, c) >>: C<< (ra, rb) >> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<< _u >> form (a step function).

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_monostable { return call( 'timer_555_monostable', 'r:f64 c:f64 > out:f64', @_ ) }

=head2 timer_555_monostable_propagate

    my $result = timer_555_monostable_propagate($values, $std_devs, $correlation);

Like C<timer_555_monostable>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_monostable_propagate { return call( 'timer_555_monostable_propagate', 'input:group:2 > result:uncertain gradient:f64sOut:2', @_ ) }

=head2 timer_555_monostable_u

    my $result = timer_555_monostable_u($r, $c);

Like C<timer_555_monostable>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm, F -E<gt> s.
Valid input: r and c finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_monostable_u { return call( 'timer_555_monostable_u', 'r:measured c:measured > out:uncertain', @_ ) }

=head2 timer_555_parts

    my $result = timer_555_parts($frequency_hz, $duty, $series, $c);

Calls C<rm_circuits_timer_555_parts> of the C library.

In plain words: C<< timer_555_astable(ra, rb, c) >>: C<< Astable555 >> with C<< time_high_s >> ln 2 (ra + rb) c, C<< time_low_s >> ln 2 rb c, C<< period_s >> (the sum), C<< frequency_hz >> and C<< duty >> (above 1/2). C<< _u >> and C<< _propagate >> give five results. C<< timer_555_monostable(r, c) >>: ln 3 r c. C<< timer_555_parts(frequency_hz, duty, series, c) >>: C<< (ra, rb) >> of the series nearest to the ideal values, for a duty above 1/2 and below 1; no C<< _u >> form (a step function).

Units: Hz, none, series, F -E<gt> ohm, ohm.
Valid input: frequency_hz and c above 0; duty above 1/2 and below 1.

Returns: a list: ra: a number; rb: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub timer_555_parts { return call( 'timer_555_parts', 'frequency_hz:f64 duty:f64 series:series c:f64 > ra:f64 rb:f64', @_ ) }

=head2 tolerance

    my $result = tolerance($value, $percent);

Calls C<rm_circuits_tolerance> of the C library.

In plain words: C<< tolerance(value, percent) >>: a part with a tolerance as a C<< Measured >> number. Rule: uniform distribution, standard deviation C<< percent / 100 * |value| / sqrt(3) >>. Errors: C<< value >> or C<< percent >> not finite, C<< percent >> negative.

Units: value in any unit; percent in percent.
Valid input: value finite; percent finite and not negative.

Returns: a hash with value and std_dev.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub tolerance { return call( 'tolerance', 'value:f64 percent:f64 > out:measured', @_ ) }

=head2 voltage_divider

    my $result = voltage_divider($v_in, $r_top, $r_bottom);

Calls C<rm_circuits_voltage_divider> of the C library.

In plain words: C<< voltage_divider(v_in, r_top, r_bottom) >>: v_in r_bottom / (r_top + r_bottom).

Units: V, ohm, ohm -E<gt> V.
Valid input: v_in finite; resistances finite, not negative, not both 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider { return call( 'voltage_divider', 'v_in:f64 r_top:f64 r_bottom:f64 > out:f64', @_ ) }

=head2 voltage_divider_loaded

    my $result = voltage_divider_loaded($v_in, $r_top, $r_bottom, $r_load);

Calls C<rm_circuits_voltage_divider_loaded> of the C library.

In plain words: C<< voltage_divider_loaded(v_in, r_top, r_bottom, r_load) >>: the divider with a load across C<< r_bottom >>.

Units: V, ohm, ohm, ohm -E<gt> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider_loaded { return call( 'voltage_divider_loaded', 'v_in:f64 r_top:f64 r_bottom:f64 r_load:f64 > out:f64', @_ ) }

=head2 voltage_divider_loaded_propagate

    my $result = voltage_divider_loaded_propagate($values, $std_devs, $correlation);

Like C<voltage_divider_loaded>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm, ohm, ohm -E<gt> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider_loaded_propagate { return call( 'voltage_divider_loaded_propagate', 'input:group:4 > result:uncertain gradient:f64sOut:4', @_ ) }

=head2 voltage_divider_loaded_u

    my $result = voltage_divider_loaded_u($v_in, $r_top, $r_bottom, $r_load);

Like C<voltage_divider_loaded>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm, ohm, ohm -E<gt> V.
Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider_loaded_u { return call( 'voltage_divider_loaded_u', 'v_in:measured r_top:measured r_bottom:measured r_load:measured > out:uncertain', @_ ) }

=head2 voltage_divider_propagate

    my $result = voltage_divider_propagate($values, $std_devs, $correlation);

Like C<voltage_divider>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm, ohm -E<gt> V.
Valid input: v_in finite; resistances finite, not negative, not both 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider_propagate { return call( 'voltage_divider_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 voltage_divider_u

    my $result = voltage_divider_u($v_in, $r_top, $r_bottom);

Like C<voltage_divider>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm, ohm -E<gt> V.
Valid input: v_in finite; resistances finite, not negative, not both 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub voltage_divider_u { return call( 'voltage_divider_u', 'v_in:measured r_top:measured r_bottom:measured > out:uncertain', @_ ) }

=head2 watt_from_dbm

    my $result = watt_from_dbm($dbm);

Calls C<rm_circuits_watt_from_dbm> of the C library.

In plain words: C<< db_from_power_ratio(ratio) >>: 10 log10. C<< db_from_amplitude_ratio(ratio) >>: 20 log10. C<< power_ratio_from_db(db) >> and C<< amplitude_ratio_from_db(db) >>: the inverses. C<< dbm_from_watt(watt) >> (0 dBm is 1 mW) and C<< watt_from_dbm(dbm) >>. A ratio must be above 0.

Units: dBm -E<gt> W.
Valid input: dbm finite; result finite.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub watt_from_dbm { return call( 'watt_from_dbm', 'dbm:f64 > out:f64', @_ ) }

=head2 watt_from_dbm_propagate

    my $result = watt_from_dbm_propagate($values, $std_devs, $correlation);

Like C<watt_from_dbm>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: dBm -E<gt> W.
Valid input: dbm finite; result finite.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub watt_from_dbm_propagate { return call( 'watt_from_dbm_propagate', 'input:group:1 > result:uncertain gradient:f64sOut:1', @_ ) }

=head2 watt_from_dbm_u

    my $result = watt_from_dbm_u($dbm);

Like C<watt_from_dbm>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: dBm -E<gt> W.
Valid input: dbm finite; result finite.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub watt_from_dbm_u { return call( 'watt_from_dbm_u', 'dbm:measured > out:uncertain', @_ ) }

=head2 wheatstone_unknown

    my $result = wheatstone_unknown($r1, $r2, $r3);

Calls C<rm_circuits_wheatstone_unknown> of the C library.

In plain words: C<< wheatstone_voltage(v_in, r1, r2, r3, r4) >>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<< wheatstone_unknown(r1, r2, r3) >>: r2 r3 / r1.

Units: ohm x3 -E<gt> ohm.
Valid input: each resistance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_unknown { return call( 'wheatstone_unknown', 'r1:f64 r2:f64 r3:f64 > out:f64', @_ ) }

=head2 wheatstone_unknown_propagate

    my $result = wheatstone_unknown_propagate($values, $std_devs, $correlation);

Like C<wheatstone_unknown>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm x3 -E<gt> ohm.
Valid input: each resistance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_unknown_propagate { return call( 'wheatstone_unknown_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 wheatstone_unknown_u

    my $result = wheatstone_unknown_u($r1, $r2, $r3);

Like C<wheatstone_unknown>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm x3 -E<gt> ohm.
Valid input: each resistance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_unknown_u { return call( 'wheatstone_unknown_u', 'r1:measured r2:measured r3:measured > out:uncertain', @_ ) }

=head2 wheatstone_voltage

    my $result = wheatstone_voltage($v_in, $r1, $r2, $r3, $r4);

Calls C<rm_circuits_wheatstone_voltage> of the C library.

In plain words: C<< wheatstone_voltage(v_in, r1, r2, r3, r4) >>: v_in (r3 / (r1 + r3) - r4 / (r2 + r4)); balance when r1 / r3 = r2 / r4. C<< wheatstone_unknown(r1, r2, r3) >>: r2 r3 / r1.

Units: V, ohm x4 -E<gt> V.
Valid input: v_in finite; each resistance finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_voltage { return call( 'wheatstone_voltage', 'v_in:f64 r1:f64 r2:f64 r3:f64 r4:f64 > out:f64', @_ ) }

=head2 wheatstone_voltage_propagate

    my $result = wheatstone_voltage_propagate($values, $std_devs, $correlation);

Like C<wheatstone_voltage>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: V, ohm x4 -E<gt> V.
Valid input: v_in finite; each resistance finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_voltage_propagate { return call( 'wheatstone_voltage_propagate', 'input:group:5 > result:uncertain gradient:f64sOut:5', @_ ) }

=head2 wheatstone_voltage_u

    my $result = wheatstone_voltage_u($v_in, $r1, $r2, $r3, $r4);

Like C<wheatstone_voltage>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: V, ohm x4 -E<gt> V.
Valid input: v_in finite; each resistance finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wheatstone_voltage_u { return call( 'wheatstone_voltage_u', 'v_in:measured r1:measured r2:measured r3:measured r4:measured > out:uncertain', @_ ) }

=head2 wire_resistance

    my $result = wire_resistance($length_m, $area_m2, $resistivity_ohm_m);

Calls C<rm_circuits_wire_resistance> of the C library.

In plain words: C<< wire_resistance(length_m, area_m2, resistivity_ohm_m) >>: rho L / A, the resistivity is an argument. Forms: C<< _u >>, C<< _propagate >> (gradient R/L, -R/A, R/rho). Errors: each argument.

Units: m, m^2, ohm m -E<gt> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.

Returns: a number.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wire_resistance { return call( 'wire_resistance', 'length_m:f64 area_m2:f64 resistivity_ohm_m:f64 > out:f64', @_ ) }

=head2 wire_resistance_propagate

    my $result = wire_resistance_propagate($values, $std_devs, $correlation);

Like C<wire_resistance>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: m, m^2, ohm m -E<gt> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.

Returns: a list: result: a hash with value, std_dev and warning (none, near_limit or outside_calibration); gradient: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wire_resistance_propagate { return call( 'wire_resistance_propagate', 'input:group:3 > result:uncertain gradient:f64sOut:3', @_ ) }

=head2 wire_resistance_u

    my $result = wire_resistance_u($length_m, $area_m2, $resistivity_ohm_m);

Like C<wire_resistance>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: m, m^2, ohm m -E<gt> ohm.
Valid input: length and resistivity finite and not negative; area finite and above 0.

Returns: a hash with value, std_dev and warning (none, near_limit or outside_calibration).

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wire_resistance_u { return call( 'wire_resistance_u', 'length_m:measured area_m2:measured resistivity_ohm_m:measured > out:uncertain', @_ ) }

=head2 wye_to_delta

    my $result = wye_to_delta($r_a, $r_b, $r_c);

Calls C<rm_circuits_wye_to_delta> of the C library.

In plain words: C<< delta_to_wye(r_ab, r_bc, r_ca) >> and C<< wye_to_delta(r_a, r_b, r_c) >>: three results. The C<< _u >> forms give three C<< Uncertain >> numbers; the C<< _propagate >> forms give a C<< PropagatedSet >> with the Jacobian (the results are correlated).

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wye_to_delta { return call( 'wye_to_delta', 'r_a:f64 r_b:f64 r_c:f64 > out:f64sOut:3', @_ ) }

=head2 wye_to_delta_propagate

    my $result = wye_to_delta_propagate($values, $std_devs, $correlation);

Like C<wye_to_delta>, with array references C<$values> and C<$std_devs>, and C<$correlation> (undef, or n by n numbers).
It returns the result and the gradient.

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: a list: result: an array of hashes with value, std_dev and warning; jacobian: an array of numbers.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wye_to_delta_propagate { return call( 'wye_to_delta_propagate', 'input:group:3 > result:uncertains:3 jacobian:f64sOut:9', @_ ) }

=head2 wye_to_delta_u

    my $result = wye_to_delta_u($r_a, $r_b, $r_c);

Like C<wye_to_delta>, but each input that is a measured number is a pair C<[value, std_dev]>, and the result has a spread.

Units: ohm x3 -E<gt> ohm x3.
Valid input: each resistance finite and above 0.

Returns: an array of hashes with value, std_dev and warning.

Dies with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason.

=cut

sub wye_to_delta_u { return call( 'wye_to_delta_u', 'r_a:measured r_b:measured r_c:measured > out:uncertains:3', @_ ) }

=cut
