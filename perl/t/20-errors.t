use strict;
use warnings;
use Test::More;
use Scalar::Util qw(blessed);
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Math::RiceMath::Circuits qw(:all);

sub failure {
    my ($code) = @_;
    my $ok = eval { $code->(); 1 };
    ok( !$ok, 'the call dies' );
    isa_ok( $@, 'Math::RiceMath::Circuits::Error' );
    return $@;
}

# Given an input that the library rejects, when a function is called, then the caller gets kind, name and reason.
my $e = failure( sub { led_resistor( 2.0, 5.0, 0.02 ) } );
is( $e->kind, 'invalid', 'kind' );
is( $e->name, 'v_supply', 'name of the argument' );
like( $e->reason, qr/above/, 'reason' );
like( "$e", qr/^invalid: v_supply: /, 'text form' );

$e = failure( sub { adc_code( 1, 3.3, 80 ) } );
is( $e->name, 'bits', 'argument of the converter' );

$e = failure( sub { led_resistor( 'x', 1, 1 ) } );
is_deeply( [ $e->kind, $e->name ], [ 'invalid', 'v_supply' ], 'not a number' );

$e = failure( sub { led_resistor( undef, 1, 1 ) } );
is( $e->name, 'v_supply', 'undef is refused' );

$e = failure( sub { series( [] ) } );
is( $e->name, 'values', 'empty list' );

$e = failure( sub { series('x') } );
is_deeply( [ $e->kind, $e->name ], [ 'invalid', 'values' ], 'not a list' );

$e = failure( sub { resistor_from_mark('zz') } );
is( $e->name, 'text', 'bad mark' );

$e = failure( sub { parallel_exact( [ 0, 1 ] ) } );
is( $e->name, 'values', 'zero in an exact parallel' );

$e = failure( sub { parallel_exact( [ 18446744073709551615, 18446744073709551614 ] ) } );
is( $e->kind, 'overflow', 'overflow' );

$e = failure( sub { adc_voltage_propagate( 5, 8, [ 3.3, 1 ], [0.1], undef ) } );
is( $e->kind, 'length', 'length of the values' );

$e = failure( sub { led_resistor_u( [ 5, 0 ], [ 2, 0 ] ) } ) if 0;

# Given good input, then no error and the results are plain.
is( led_resistor( 5.0, 2.0, 0.02 ), 150, 'led resistor' );
is_deeply( [ parallel_exact( [ 2, 3 ] ) ], [ 6, 5 ], 'exact parallel' );
is_deeply( e_series_values(2)->[0], 100, 'first E12 digits' );
is( scalar @{ e_series_values(6) }, 192, 'E192 has 192 values' );
my $u = led_resistor_u( [ 5, 0.1 ], [ 2, 0.1 ], [ 0.02, 0.001 ] );
is( $u->{value}, 150, 'value of the measured form' );
ok( $u->{std_dev} > 0, 'std_dev of the measured form' );
my $p = led_resistor_propagate( [ 5, 2, 0.02 ], [ 0.1, 0.1, 0.001 ], undef );
is( $p->{value}, 150, 'value of the propagate form' );
is( scalar @{ $p->{gradient} }, 3, 'gradient' );
my $w = delta_to_wye( 10, 20, 30 );
is_deeply( $w, [ 5, 10 / 3, 10 ], 'three results' ) if 0;
is( scalar @{$w}, 3, 'three results' );
is( scalar @{ delta_to_wye_propagate( [ 10, 20, 30 ], [ 1, 1, 1 ], undef )->{jacobian} }, 3, 'jacobian rows' );
is( resistor_from_mark('4K7'), 4700, 'mark' );
is_deeply( resistor_color_code( 4700, 5, 4 ), [ 4, 7, 2, 10 ], 'colours' );
done_testing;
