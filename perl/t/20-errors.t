use strict;
use warnings;
use Test::More;
use Scalar::Util qw(blessed);

use Math::RiceMath::Circuits qw(:all);

sub failure {
    my ($code) = @_;
    my $ok = eval { $code->(); 1 };
    ok( !$ok, 'the call died' );
    my $error = $@;
    isa_ok( $error, 'Math::RiceMath::Circuits::Error' );
    return $error;
}

# Given an input that the library rejects, when a function is called, then the caller gets an object
# with the kind and the argument name.
my $error = failure( sub { rc_cutoff_hz( -1, 1e-7 ) } );
is( $error->kind, 'invalid', 'kind' );
is( $error->name, 'r',       'argument name' );
ok( length $error->reason, 'reason' );
like( "$error", qr/\Ainvalid: r: /, 'text of the error' );

$error = failure( sub { parallel( [] ) } );
is( $error->kind, 'invalid', 'empty list: kind' );
is( $error->name, 'values',  'empty list: name' );

$error = failure( sub { resistor_color_code( 4700, 5, 9 ) } );
is( $error->name, 'bands', 'bands' );

$error = failure( sub { resistor_best_pair( 100, 'E13' ) } );
is_deeply( [ $error->kind, $error->name ], [ 'invalid', 'series' ], 'unknown series' );

$error = failure( sub { adc_voltage( 2**40, 5, 8 ) } );
is_deeply( [ $error->kind, $error->name ], [ 'overflow', 'code' ], 'a number that does not fit' );

$error = failure( sub { parallel_exact( [ 0, 1 ] ) } );
ok( length $error->kind, 'zero in parallel_exact' );

$error = failure( sub { series( [ 1, 'x', 2 ] ) } );
is( $error->name, 'values', 'text in a list of numbers' );

$error = failure( sub { rc_cutoff_hz( 'abc', 1e-7 ) } );
is_deeply( [ $error->kind, $error->name ], [ 'invalid', 'r' ], 'text instead of a number' );

$error = failure( sub { rc_cutoff_hz( 10, undef ) } );
is( $error->name, 'c', 'undef instead of a number' );

$error = failure( sub { adc_voltage( 1.5, 5, 8 ) } );
is( $error->name, 'code', 'a fraction instead of an integer' );

$error = failure( sub { bandwidth_hz_u( [1000], [ 5, 0.1 ] ) } );
is( $error->name, 'center_hz', 'a pair of one item' );

$error = failure( sub { adc_voltage_propagate( 3, 8, [ 5, 6 ], [0.1], undef ) } );
is_deeply( [ $error->kind, $error->name ], [ 'length', 'values' ], 'a list of the wrong size' );

$error = failure( sub { rc_cutoff_hz( 1, 2, 3 ) } );
is( $error->kind, 'length', 'too many arguments' );

$error = failure( sub { rc_cutoff_hz( 'nan', 1e-7 ) } );
is( $error->name, 'r', 'nan' );

# Given a call that is right, when it returns, then no error is left behind.
is( ref( eval { resistor_best_pair( 1234, 'E12' ) } ), 'ARRAY', 'a good call' );
ok( !blessed $@, 'no error object' );

done_testing;
