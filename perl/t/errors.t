use strict;
use warnings;
use Test::More tests => 21;

use Math::RiceMath::Circuits qw(rc_cutoff_hz adc_voltage parallel parallel_exact resistor_color_code
    resistor_best_pair bandwidth_hz_propagate series);

sub failure {
    my ($code) = @_;
    eval { $code->(); 1 } and return;
    return $@;
}

my $error = failure( sub { rc_cutoff_hz( -1.0, 1e-7 ) } );
isa_ok( $error, 'Math::RiceMath::Circuits::Error' );
is( $error->kind, 'invalid', 'kind of a rejected value' );
is( $error->name, 'r',       'name of the argument' );
ok( length $error->reason, 'the reason is a sentence' );
like( "$error", qr/\Ainvalid: r: /, 'the error is text' );

$error = failure( sub { parallel( [] ) } );
isa_ok( $error, 'Math::RiceMath::Circuits::Error', 'an empty list' );

$error = failure( sub { resistor_color_code( 4700.0, 5.0, 9 ) } );
is( $error->name, 'bands', 'name of bands' );

$error = failure( sub { resistor_best_pair( 100.0, 'E13' ) } );
is( $error->kind, 'invalid', 'an unknown series: kind' );
is( $error->name, 'series',  'an unknown series: name' );

$error = failure( sub { parallel_exact( [ 0, 1 ] ) } );
isa_ok( $error, 'Math::RiceMath::Circuits::Error', 'a zero in parallel_exact' );

$error = failure( sub { series( [ 1.0, 'nan', 2.0 ] ) } );
isa_ok( $error, 'Math::RiceMath::Circuits::Error', 'a value that is not finite' );

$error = failure( sub { series( [ 1.0, 'x' ] ) } );
is( $error->name, 'values', 'text is not a number' );

$error = failure( sub { adc_voltage( 2**40, 5.0, 8 ) } );
is( $error->kind, 'overflow', 'a number that does not fit: kind' );
is( $error->name, 'code',     'a number that does not fit: name' );

$error = failure( sub { adc_voltage( 1.5, 5.0, 8 ) } );
is( $error->kind, 'invalid', 'a fraction is not an integer' );

$error = failure( sub { rc_cutoff_hz(1.0) } );
is( $error->name, 'arguments', 'a wrong number of arguments' );

$error = failure( sub { bandwidth_hz_propagate( [ 1000, 5 ], [10], undef ) } );
is( $error->kind, 'length',   'a list of the wrong size: kind' );
is( $error->name, 'std_devs', 'a list of the wrong size: name' );

$error = failure( sub { rc_cutoff_hz( [1], 1e-7 ) } );
is( $error->name, 'r', 'a reference is not a number' );

is( failure( sub { rc_cutoff_hz( 10000.0, 1e-8 ) } ), undef, 'a good call does not die' );
is( sprintf( '%.6g', rc_cutoff_hz( 10000.0, 1e-8 ) ), '1591.55', 'a good call gives the value' );
