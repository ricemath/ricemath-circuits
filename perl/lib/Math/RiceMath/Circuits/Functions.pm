package Math::RiceMath::Circuits::Functions;

# One function for each entry of the call table. Written by tools/gen_perl.py. Do not edit by hand.

use strict;
use warnings;
use parent 'Exporter';
use Math::RiceMath::Circuits::Signatures qw(%SIGNATURE);

our $VERSION = '0.1.0';
our ( @EXPORT_OK, %EXPORT_TAGS );

# A function is built from its table entry: a closure over the entry, named in this package.
for my $name ( sort keys %SIGNATURE ) {
    my $signature = $SIGNATURE{$name};
    my $code = $name eq 'e_series_values'
      ? sub { return Math::RiceMath::Circuits::e_series_values_call(@_) }
      : sub { return Math::RiceMath::Circuits::call( $signature, @_ ) };
    ## no critic (ProhibitNoStrict)
    no strict 'refs';
    *{$name} = $code;
    push @EXPORT_OK, $name;
}
%EXPORT_TAGS = ( all => [@EXPORT_OK] );

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Functions - the functions of the circuits library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz);
    print rc_cutoff_hz( 10000, 1e-8 ), "\n";

=head1 DESCRIPTION

One function for each C function of the library. Import them with L<Math::RiceMath::Circuits>.
A number is a Perl number; a list is an array reference; a value with a tolerance is a pair
C<[value, std_dev]>. A rejected input dies with a L<Math::RiceMath::Circuits::Error>.

=head1 FUNCTIONS

=head2 adc_code( $v_in, $v_ref, $bits )

Calls C<adc_code> of the library. Units: V, V, none -> code. Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24. Returns an integer.

=head2 adc_voltage( $code, $v_ref, $bits )

Calls C<adc_voltage> of the library. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns a number.

=head2 adc_voltage_propagate( $code, $bits, $values, $std_devs, $correlation )

Like C<adc_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 adc_voltage_u( $code, $v_ref, $bits )

Like C<adc_voltage>; each input is a pair C<[value, std_dev]>. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 amplitude_ratio_from_db( $db )

Calls C<amplitude_ratio_from_db> of the library. Units: dB -> none. Valid input: db finite; result finite. Returns a number.

=head2 amplitude_ratio_from_db_propagate( $values, $std_devs, $correlation )

Like C<amplitude_ratio_from_db>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: dB -> none. Valid input: db finite; result finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 amplitude_ratio_from_db_u( $db )

Like C<amplitude_ratio_from_db>; each input is a pair C<[value, std_dev]>. Units: dB -> none. Valid input: db finite; result finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 awg_area_mm2( $gauge )

Calls C<awg_area_mm2> of the library. Units: mm^2. Valid input: gauge from -3 (4/0) to 60. Returns a number.

=head2 awg_diameter_mm( $gauge )

Calls C<awg_diameter_mm> of the library. Units: mm. Valid input: gauge from -3 (4/0) to 60. Returns a number.

=head2 awg_from_diameter_mm( $diameter_mm )

Calls C<awg_from_diameter_mm> of the library. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns a number.

=head2 awg_from_diameter_mm_propagate( $values, $std_devs, $correlation )

Like C<awg_from_diameter_mm>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 awg_from_diameter_mm_u( $diameter_mm )

Like C<awg_from_diameter_mm>; each input is a pair C<[value, std_dev]>. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 bandwidth_hz( $center_hz, $q )

Calls C<bandwidth_hz> of the library. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns a number.

=head2 bandwidth_hz_propagate( $values, $std_devs, $correlation )

Like C<bandwidth_hz>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 bandwidth_hz_u( $center_hz, $q )

Like C<bandwidth_hz>; each input is a pair C<[value, std_dev]>. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 battery_life_h( $capacity_ah, $current_a )

Calls C<battery_life_h> of the library. Units: Ah, A -> h. Valid input: both above 0. Returns a number.

=head2 battery_life_h_propagate( $values, $std_devs, $correlation )

Like C<battery_life_h>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Ah, A -> h. Valid input: both above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 battery_life_h_u( $capacity_ah, $current_a )

Like C<battery_life_h>; each input is a pair C<[value, std_dev]>. Units: Ah, A -> h. Valid input: both above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 capacitor_energy_j( $capacitance_f, $voltage )

Calls C<capacitor_energy_j> of the library. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns a number.

=head2 capacitor_energy_j_propagate( $values, $std_devs, $correlation )

Like C<capacitor_energy_j>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 capacitor_energy_j_u( $capacitance_f, $voltage )

Like C<capacitor_energy_j>; each input is a pair C<[value, std_dev]>. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 capacitor_from_mark( $text )

Calls C<capacitor_from_mark> of the library. Units: picofarad. Valid input: 1 to 4 characters, digits and at most one of p, R, n, u. Returns a number.

=head2 capacitors_parallel( $values )

Calls C<capacitors_parallel> of the library. Units: farad. Valid input: at least one value; each finite and not negative. Returns a number.

=head2 capacitors_parallel_u( $values )

Like C<capacitors_parallel>; each input is a pair C<[value, std_dev]>. Units: farad. Valid input: at least one value; each finite and not negative. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 capacitors_series( $values )

Calls C<capacitors_series> of the library. Units: farad. Valid input: at least one value; each finite and above 0. Returns a number.

=head2 capacitors_series_u( $values )

Like C<capacitors_series>; each input is a pair C<[value, std_dev]>. Units: farad. Valid input: at least one value; each finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 current_divider( $i_in, $r_branch, $r_other )

Calls C<current_divider> of the library. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns a number.

=head2 current_divider_propagate( $values, $std_devs, $correlation )

Like C<current_divider>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 current_divider_u( $i_in, $r_branch, $r_other )

Like C<current_divider>; each input is a pair C<[value, std_dev]>. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 db_from_amplitude_ratio( $ratio )

Calls C<db_from_amplitude_ratio> of the library. Units: none -> dB. Valid input: ratio above 0. Returns a number.

=head2 db_from_amplitude_ratio_propagate( $values, $std_devs, $correlation )

Like C<db_from_amplitude_ratio>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: none -> dB. Valid input: ratio above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 db_from_amplitude_ratio_u( $ratio )

Like C<db_from_amplitude_ratio>; each input is a pair C<[value, std_dev]>. Units: none -> dB. Valid input: ratio above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 db_from_power_ratio( $ratio )

Calls C<db_from_power_ratio> of the library. Units: none -> dB. Valid input: ratio above 0. Returns a number.

=head2 db_from_power_ratio_propagate( $values, $std_devs, $correlation )

Like C<db_from_power_ratio>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: none -> dB. Valid input: ratio above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 db_from_power_ratio_u( $ratio )

Like C<db_from_power_ratio>; each input is a pair C<[value, std_dev]>. Units: none -> dB. Valid input: ratio above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 dbm_from_watt( $watt )

Calls C<dbm_from_watt> of the library. Units: W -> dBm. Valid input: watt above 0. Returns a number.

=head2 dbm_from_watt_propagate( $values, $std_devs, $correlation )

Like C<dbm_from_watt>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: W -> dBm. Valid input: watt above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 dbm_from_watt_u( $watt )

Like C<dbm_from_watt>; each input is a pair C<[value, std_dev]>. Units: W -> dBm. Valid input: watt above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 delta_to_wye( $r_ab, $r_bc, $r_ca )

Calls C<delta_to_wye> of the library. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of numbers.

=head2 delta_to_wye_propagate( $values, $std_devs, $correlation )

Like C<delta_to_wye>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers.

=head2 delta_to_wye_u( $r_ab, $r_bc, $r_ca )

Like C<delta_to_wye>; each input is a pair C<[value, std_dev]>. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of [value, std_dev, warning].

=head2 divider_best_pair( $ratio, $series, $total_min, $total_max )

Calls C<divider_best_pair> of the library. Units: ohm. Valid input: ratio above 0 and below 1; 0 < total_min <= total_max <= 1e15. Returns an array reference of: top: a number; bottom: a number.

=head2 divider_from_e_series( $v_in, $v_out, $series, $total_min, $total_max )

Calls C<divider_from_e_series> of the library. Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source). Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 < total_min <= total_max <= 1e15. Returns [r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm].

=head2 e_series_above( $value, $series )

Calls C<e_series_above> of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a number.

=head2 e_series_above_propagate( $series, $values, $std_devs, $correlation )

Like C<e_series_above>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 e_series_above_u( $value, $series )

Like C<e_series_above>; each input is a pair C<[value, std_dev]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 e_series_below( $value, $series )

Calls C<e_series_below> of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a number.

=head2 e_series_below_propagate( $series, $values, $std_devs, $correlation )

Like C<e_series_below>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 e_series_below_u( $value, $series )

Like C<e_series_below>; each input is a pair C<[value, std_dev]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 e_series_values( $series )

Calls C<e_series_values> of the library. Units: mantissa times 100 (no unit). Valid input: every Series. Returns a list of integers.

=head2 identity( $value )

Calls C<identity> of the library. Returns a number.

=head2 impedance_rlc_parallel( $frequency_hz, $r, $inductance_h, $capacitance_f )

Calls C<impedance_rlc_parallel> of the library. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns [real, imag, magnitude, phase_rad].

=head2 impedance_rlc_parallel_propagate( $values, $std_devs, $correlation )

Like C<impedance_rlc_parallel>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers.

=head2 impedance_rlc_parallel_u( $frequency_hz, $r, $inductance_h, $capacitance_f )

Like C<impedance_rlc_parallel>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns a list of [value, std_dev, warning].

=head2 impedance_rlc_series( $frequency_hz, $r, $inductance_h, $capacitance_f )

Calls C<impedance_rlc_series> of the library. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns [real, imag, magnitude, phase_rad].

=head2 impedance_rlc_series_propagate( $values, $std_devs, $correlation )

Like C<impedance_rlc_series>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers.

=head2 impedance_rlc_series_u( $frequency_hz, $r, $inductance_h, $capacitance_f )

Like C<impedance_rlc_series>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns a list of [value, std_dev, warning].

=head2 inductor_energy_j( $inductance_h, $current )

Calls C<inductor_energy_j> of the library. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns a number.

=head2 inductor_energy_j_propagate( $values, $std_devs, $correlation )

Like C<inductor_energy_j>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 inductor_energy_j_u( $inductance_h, $current )

Like C<inductor_energy_j>; each input is a pair C<[value, std_dev]>. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 is_e_series( $value, $series )

Calls C<is_e_series> of the library. Units: any unit. Valid input: any f64; false outside 1e-12 to 1e15. Returns 1 or 0.

=head2 lc_resonance_hz( $inductance_h, $capacitance_f )

Calls C<lc_resonance_hz> of the library. Units: H, F -> Hz. Valid input: both finite and above 0. Returns a number.

=head2 lc_resonance_hz_propagate( $values, $std_devs, $correlation )

Like C<lc_resonance_hz>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: H, F -> Hz. Valid input: both finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 lc_resonance_hz_u( $inductance_h, $capacitance_f )

Like C<lc_resonance_hz>; each input is a pair C<[value, std_dev]>. Units: H, F -> Hz. Valid input: both finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 led_resistor( $v_supply, $v_forward, $current_a )

Calls C<led_resistor> of the library. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns a number.

=head2 led_resistor_from_e_series( $v_supply, $v_forward, $current_a, $leds_in_series, $series )

Calls C<led_resistor_from_e_series> of the library. Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio. Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply. Returns [exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency].

=head2 led_resistor_power_w( $v_supply, $v_forward, $current_a )

Calls C<led_resistor_power_w> of the library. Units: V, V, A -> W. Valid input: as led_resistor. Returns a number.

=head2 led_resistor_power_w_propagate( $values, $std_devs, $correlation )

Like C<led_resistor_power_w>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, V, A -> W. Valid input: as led_resistor. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 led_resistor_power_w_u( $v_supply, $v_forward, $current_a )

Like C<led_resistor_power_w>; each input is a pair C<[value, std_dev]>. Units: V, V, A -> W. Valid input: as led_resistor. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 led_resistor_propagate( $values, $std_devs, $correlation )

Like C<led_resistor>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 led_resistor_u( $v_supply, $v_forward, $current_a )

Like C<led_resistor>; each input is a pair C<[value, std_dev]>. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 nearest_e_series( $value, $series )

Calls C<nearest_e_series> of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a number.

=head2 nearest_e_series_propagate( $series, $values, $std_devs, $correlation )

Like C<nearest_e_series>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 nearest_e_series_u( $value, $series )

Like C<nearest_e_series>; each input is a pair C<[value, std_dev]>. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 ohms_law_current( $voltage, $resistance )

Calls C<ohms_law_current> of the library. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns a number.

=head2 ohms_law_current_propagate( $values, $std_devs, $correlation )

Like C<ohms_law_current>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 ohms_law_current_u( $voltage, $resistance )

Like C<ohms_law_current>; each input is a pair C<[value, std_dev]>. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 ohms_law_resistance( $voltage, $current )

Calls C<ohms_law_resistance> of the library. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns a number.

=head2 ohms_law_resistance_propagate( $values, $std_devs, $correlation )

Like C<ohms_law_resistance>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 ohms_law_resistance_u( $voltage, $current )

Like C<ohms_law_resistance>; each input is a pair C<[value, std_dev]>. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 ohms_law_voltage( $current, $resistance )

Calls C<ohms_law_voltage> of the library. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns a number.

=head2 ohms_law_voltage_propagate( $values, $std_devs, $correlation )

Like C<ohms_law_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 ohms_law_voltage_u( $current, $resistance )

Like C<ohms_law_voltage>; each input is a pair C<[value, std_dev]>. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 opamp_bandwidth_hz( $gain_bandwidth_hz, $noise_gain )

Calls C<opamp_bandwidth_hz> of the library. Units: Hz, none -> Hz. Valid input: both above 0. Returns a number.

=head2 opamp_bandwidth_hz_propagate( $values, $std_devs, $correlation )

Like C<opamp_bandwidth_hz>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, none -> Hz. Valid input: both above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 opamp_bandwidth_hz_u( $gain_bandwidth_hz, $noise_gain )

Like C<opamp_bandwidth_hz>; each input is a pair C<[value, std_dev]>. Units: Hz, none -> Hz. Valid input: both above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 opamp_gain_inverting( $r_f, $r_in )

Calls C<opamp_gain_inverting> of the library. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns a number.

=head2 opamp_gain_inverting_propagate( $values, $std_devs, $correlation )

Like C<opamp_gain_inverting>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 opamp_gain_inverting_u( $r_f, $r_in )

Like C<opamp_gain_inverting>; each input is a pair C<[value, std_dev]>. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 opamp_gain_noninverting( $r_f, $r_g )

Calls C<opamp_gain_noninverting> of the library. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns a number.

=head2 opamp_gain_noninverting_propagate( $values, $std_devs, $correlation )

Like C<opamp_gain_noninverting>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 opamp_gain_noninverting_u( $r_f, $r_g )

Like C<opamp_gain_noninverting>; each input is a pair C<[value, std_dev]>. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 opamp_output_difference( $gain, $v_plus, $v_minus )

Calls C<opamp_output_difference> of the library. Units: none, V, V -> V. Valid input: all finite; result finite. Returns a number.

=head2 opamp_output_difference_propagate( $values, $std_devs, $correlation )

Like C<opamp_output_difference>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: none, V, V -> V. Valid input: all finite; result finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 opamp_output_difference_u( $gain, $v_plus, $v_minus )

Like C<opamp_output_difference>; each input is a pair C<[value, std_dev]>. Units: none, V, V -> V. Valid input: all finite; result finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 parallel( $values )

Calls C<parallel> of the library. Units: ohm. Valid input: at least one value; each finite and above 0. Returns a number.

=head2 parallel_exact( $values )

Calls C<parallel_exact> of the library. Units: any unit of the integers -> (numerator, denominator). Valid input: at least one value; each above 0; the fraction fits in u64. Returns a Math::BigRat (the exact value).

=head2 parallel_u( $values )

Like C<parallel>; each input is a pair C<[value, std_dev]>. Units: ohm. Valid input: at least one value; each finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 power_from_current( $current, $resistance )

Calls C<power_from_current> of the library. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns a number.

=head2 power_from_current_propagate( $values, $std_devs, $correlation )

Like C<power_from_current>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 power_from_current_u( $current, $resistance )

Like C<power_from_current>; each input is a pair C<[value, std_dev]>. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 power_from_voltage( $voltage, $resistance )

Calls C<power_from_voltage> of the library. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns a number.

=head2 power_from_voltage_propagate( $values, $std_devs, $correlation )

Like C<power_from_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 power_from_voltage_u( $voltage, $resistance )

Like C<power_from_voltage>; each input is a pair C<[value, std_dev]>. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 power_ratio_from_db( $db )

Calls C<power_ratio_from_db> of the library. Units: dB -> none. Valid input: db finite; result finite. Returns a number.

=head2 power_ratio_from_db_propagate( $values, $std_devs, $correlation )

Like C<power_ratio_from_db>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: dB -> none. Valid input: db finite; result finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 power_ratio_from_db_u( $db )

Like C<power_ratio_from_db>; each input is a pair C<[value, std_dev]>. Units: dB -> none. Valid input: db finite; result finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 quality_factor_parallel( $r, $inductance_h, $capacitance_f )

Calls C<quality_factor_parallel> of the library. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a number.

=head2 quality_factor_parallel_propagate( $values, $std_devs, $correlation )

Like C<quality_factor_parallel>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 quality_factor_parallel_u( $r, $inductance_h, $capacitance_f )

Like C<quality_factor_parallel>; each input is a pair C<[value, std_dev]>. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 quality_factor_series( $r, $inductance_h, $capacitance_f )

Calls C<quality_factor_series> of the library. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a number.

=head2 quality_factor_series_propagate( $values, $std_devs, $correlation )

Like C<quality_factor_series>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 quality_factor_series_u( $r, $inductance_h, $capacitance_f )

Like C<quality_factor_series>; each input is a pair C<[value, std_dev]>. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_charge_voltage( $v_in, $r, $c, $time_s )

Calls C<rc_charge_voltage> of the library. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns a number.

=head2 rc_charge_voltage_propagate( $values, $std_devs, $correlation )

Like C<rc_charge_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_charge_voltage_u( $v_in, $r, $c, $time_s )

Like C<rc_charge_voltage>; each input is a pair C<[value, std_dev]>. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_cutoff_hz( $r, $c )

Calls C<rc_cutoff_hz> of the library. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns a number.

=head2 rc_cutoff_hz_propagate( $values, $std_devs, $correlation )

Like C<rc_cutoff_hz>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_cutoff_hz_u( $r, $c )

Like C<rc_cutoff_hz>; each input is a pair C<[value, std_dev]>. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_discharge_voltage( $v_start, $r, $c, $time_s )

Calls C<rc_discharge_voltage> of the library. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns a number.

=head2 rc_discharge_voltage_propagate( $values, $std_devs, $correlation )

Like C<rc_discharge_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_discharge_voltage_u( $v_start, $r, $c, $time_s )

Like C<rc_discharge_voltage>; each input is a pair C<[value, std_dev]>. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_highpass_gain( $frequency_hz, $r, $c )

Calls C<rc_highpass_gain> of the library. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a number.

=head2 rc_highpass_gain_propagate( $values, $std_devs, $correlation )

Like C<rc_highpass_gain>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_highpass_gain_u( $frequency_hz, $r, $c )

Like C<rc_highpass_gain>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_highpass_phase_rad( $frequency_hz, $r, $c )

Calls C<rc_highpass_phase_rad> of the library. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a number.

=head2 rc_highpass_phase_rad_propagate( $values, $std_devs, $correlation )

Like C<rc_highpass_phase_rad>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_highpass_phase_rad_u( $frequency_hz, $r, $c )

Like C<rc_highpass_phase_rad>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_lowpass_gain( $frequency_hz, $r, $c )

Calls C<rc_lowpass_gain> of the library. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a number.

=head2 rc_lowpass_gain_propagate( $values, $std_devs, $correlation )

Like C<rc_lowpass_gain>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_lowpass_gain_u( $frequency_hz, $r, $c )

Like C<rc_lowpass_gain>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_lowpass_phase_rad( $frequency_hz, $r, $c )

Calls C<rc_lowpass_phase_rad> of the library. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a number.

=head2 rc_lowpass_phase_rad_propagate( $values, $std_devs, $correlation )

Like C<rc_lowpass_phase_rad>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_lowpass_phase_rad_u( $frequency_hz, $r, $c )

Like C<rc_lowpass_phase_rad>; each input is a pair C<[value, std_dev]>. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_pair_for_cutoff( $frequency_hz, $series, $c_min_f, $c_max_f )

Calls C<rc_pair_for_cutoff> of the library. Units: Hz, series, F, F -> (ohm, F). Valid input: frequency above 0; 0 < c_min_f <= c_max_f <= 1e15. Returns an array reference of: r: a number; c: a number.

=head2 rc_time_constant( $r, $c )

Calls C<rc_time_constant> of the library. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a number.

=head2 rc_time_constant_propagate( $values, $std_devs, $correlation )

Like C<rc_time_constant>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_time_constant_u( $r, $c )

Like C<rc_time_constant>; each input is a pair C<[value, std_dev]>. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rc_time_to_voltage( $v_in, $r, $c, $v_target )

Calls C<rc_time_to_voltage> of the library. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns a number.

=head2 rc_time_to_voltage_propagate( $values, $std_devs, $correlation )

Like C<rc_time_to_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rc_time_to_voltage_u( $v_in, $r, $c, $v_target )

Like C<rc_time_to_voltage>; each input is a pair C<[value, std_dev]>. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 reactance_capacitor( $frequency_hz, $capacitance_f )

Calls C<reactance_capacitor> of the library. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns a number.

=head2 reactance_capacitor_propagate( $values, $std_devs, $correlation )

Like C<reactance_capacitor>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 reactance_capacitor_u( $frequency_hz, $capacitance_f )

Like C<reactance_capacitor>; each input is a pair C<[value, std_dev]>. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 reactance_inductor( $frequency_hz, $inductance_h )

Calls C<reactance_inductor> of the library. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns a number.

=head2 reactance_inductor_propagate( $values, $std_devs, $correlation )

Like C<reactance_inductor>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 reactance_inductor_u( $frequency_hz, $inductance_h )

Like C<reactance_inductor>; each input is a pair C<[value, std_dev]>. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 resistor_best_pair( $value, $series )

Calls C<resistor_best_pair> of the library. Units: ohm. Valid input: value finite, from 1e-12 to 1e15. Returns [kind (single, series or parallel), first, second, value].

=head2 resistor_color_code( $value, $tolerance_percent, $bands )

Calls C<resistor_color_code> of the library. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns a list of colour names.

=head2 resistor_color_code_propagate( $tolerance_percent, $bands, $values, $std_devs, $correlation )

Like C<resistor_color_code>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns an array reference of: colors: a list of colour names; result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 resistor_color_code_u( $value, $tolerance_percent, $bands )

Like C<resistor_color_code>; each input is a pair C<[value, std_dev]>. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns an array reference of: colors: a list of colour names; result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 resistor_from_colors( $bands )

Calls C<resistor_from_colors> of the library. Units: ohm, percent, ppm per kelvin. Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow. Returns [value, tolerance_percent, temp_coeff_ppm or undef].

=head2 resistor_from_mark( $text )

Calls C<resistor_from_mark> of the library. Units: ohm. Valid input: 3 or 4 characters, digits and at most one of R, K, M. Returns a number.

=head2 rl_cutoff_hz( $r, $inductance_h )

Calls C<rl_cutoff_hz> of the library. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns a number.

=head2 rl_cutoff_hz_propagate( $values, $std_devs, $correlation )

Like C<rl_cutoff_hz>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rl_cutoff_hz_u( $r, $inductance_h )

Like C<rl_cutoff_hz>; each input is a pair C<[value, std_dev]>. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 rl_time_constant( $inductance_h, $r )

Calls C<rl_time_constant> of the library. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns a number.

=head2 rl_time_constant_propagate( $values, $std_devs, $correlation )

Like C<rl_time_constant>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 rl_time_constant_u( $inductance_h, $r )

Like C<rl_time_constant>; each input is a pair C<[value, std_dev]>. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 series( $values )

Calls C<series> of the library. Units: ohm. Valid input: at least one value; each finite and not negative; sum finite. Returns a number.

=head2 series_tolerance_percent( $series )

Calls C<series_tolerance_percent> of the library. Units: percent. Valid input: every Series but E3. Returns a number.

=head2 series_u( $values )

Like C<series>; each input is a pair C<[value, std_dev]>. Units: ohm. Valid input: at least one value; each finite and not negative; sum finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 timer_555_astable( $ra, $rb, $c )

Calls C<timer_555_astable> of the library. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns [time_high_s, time_low_s, period_s, frequency_hz, duty].

=head2 timer_555_astable_propagate( $values, $std_devs, $correlation )

Like C<timer_555_astable>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers.

=head2 timer_555_astable_u( $ra, $rb, $c )

Like C<timer_555_astable>; each input is a pair C<[value, std_dev]>. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns a list of [value, std_dev, warning].

=head2 timer_555_monostable( $r, $c )

Calls C<timer_555_monostable> of the library. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a number.

=head2 timer_555_monostable_propagate( $values, $std_devs, $correlation )

Like C<timer_555_monostable>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 timer_555_monostable_u( $r, $c )

Like C<timer_555_monostable>; each input is a pair C<[value, std_dev]>. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 timer_555_parts( $frequency_hz, $duty, $series, $c )

Calls C<timer_555_parts> of the library. Units: Hz, none, series, F -> ohm, ohm. Valid input: frequency_hz and c above 0; duty above 1/2 and below 1. Returns an array reference of: ra: a number; rb: a number.

=head2 tolerance( $value, $percent )

Calls C<tolerance> of the library. Units: value in any unit; percent in percent. Valid input: value finite; percent finite and not negative. Returns [value, std_dev].

=head2 voltage_divider( $v_in, $r_top, $r_bottom )

Calls C<voltage_divider> of the library. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns a number.

=head2 voltage_divider_loaded( $v_in, $r_top, $r_bottom, $r_load )

Calls C<voltage_divider_loaded> of the library. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns a number.

=head2 voltage_divider_loaded_propagate( $values, $std_devs, $correlation )

Like C<voltage_divider_loaded>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 voltage_divider_loaded_u( $v_in, $r_top, $r_bottom, $r_load )

Like C<voltage_divider_loaded>; each input is a pair C<[value, std_dev]>. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 voltage_divider_propagate( $values, $std_devs, $correlation )

Like C<voltage_divider>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 voltage_divider_u( $v_in, $r_top, $r_bottom )

Like C<voltage_divider>; each input is a pair C<[value, std_dev]>. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 watt_from_dbm( $dbm )

Calls C<watt_from_dbm> of the library. Units: dBm -> W. Valid input: dbm finite; result finite. Returns a number.

=head2 watt_from_dbm_propagate( $values, $std_devs, $correlation )

Like C<watt_from_dbm>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: dBm -> W. Valid input: dbm finite; result finite. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 watt_from_dbm_u( $dbm )

Like C<watt_from_dbm>; each input is a pair C<[value, std_dev]>. Units: dBm -> W. Valid input: dbm finite; result finite. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 wheatstone_unknown( $r1, $r2, $r3 )

Calls C<wheatstone_unknown> of the library. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns a number.

=head2 wheatstone_unknown_propagate( $values, $std_devs, $correlation )

Like C<wheatstone_unknown>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 wheatstone_unknown_u( $r1, $r2, $r3 )

Like C<wheatstone_unknown>; each input is a pair C<[value, std_dev]>. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 wheatstone_voltage( $v_in, $r1, $r2, $r3, $r4 )

Calls C<wheatstone_voltage> of the library. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns a number.

=head2 wheatstone_voltage_propagate( $values, $std_devs, $correlation )

Like C<wheatstone_voltage>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 wheatstone_voltage_u( $v_in, $r1, $r2, $r3, $r4 )

Like C<wheatstone_voltage>; each input is a pair C<[value, std_dev]>. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 wire_resistance( $length_m, $area_m2, $resistivity_ohm_m )

Calls C<wire_resistance> of the library. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns a number.

=head2 wire_resistance_propagate( $values, $std_devs, $correlation )

Like C<wire_resistance>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns an array reference of: result: [value, std_dev, warning] (warning: none, near_limit or outside_calibration); gradient: a list of numbers.

=head2 wire_resistance_u( $length_m, $area_m2, $resistivity_ohm_m )

Like C<wire_resistance>; each input is a pair C<[value, std_dev]>. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 wire_voltage_drop( $current_a, $length_m, $area_mm2, $resistivity_ohm_m, $v_supply, $circuit )

Calls C<wire_voltage_drop> of the library. Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W. Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply. Returns [resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w].

=head2 wire_voltage_drop_u( $current_a, $length_m, $area_mm2, $resistivity_ohm_m, $v_supply, $circuit )

Like C<wire_voltage_drop>; each input is a pair C<[value, std_dev]>. Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W. Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply. Returns [value, std_dev, warning] (warning: none, near_limit or outside_calibration).

=head2 wye_to_delta( $r_a, $r_b, $r_c )

Calls C<wye_to_delta> of the library. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of numbers.

=head2 wye_to_delta_propagate( $values, $std_devs, $correlation )

Like C<wye_to_delta>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns an array reference of: result: a list of [value, std_dev, warning]; jacobian: a list of numbers.

=head2 wye_to_delta_u( $r_a, $r_b, $r_c )

Like C<wye_to_delta>; each input is a pair C<[value, std_dev]>. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of [value, std_dev, warning].

=head1 LICENSE

MIT OR Apache-2.0.

=cut
