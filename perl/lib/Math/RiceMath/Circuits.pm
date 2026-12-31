package Math::RiceMath::Circuits;

use strict;
use warnings;
use Carp ();
use Exporter ();
use File::Basename qw(dirname);
use File::Spec;
use FFI::CheckLib ();
use FFI::Platypus 2.00;
use FFI::Platypus::Buffer qw(scalar_to_buffer);
use Math::BigRat ();
use Scalar::Util qw(looks_like_number);
use Math::RiceMath::Circuits::Error;
use Math::RiceMath::Circuits::Measured;
use Math::RiceMath::Circuits::Signatures ();
use Math::RiceMath::Circuits::Functions  ();

our $VERSION = '0.1.0';

my @SERIES   = qw(E3 E6 E12 E24 E48 E96 E192);
my @COLORS   = qw(black brown red orange yellow green blue violet grey white gold silver none);
my @WARNINGS = qw(none near_limit outside_calibration);
my @PAIRS    = qw(single series parallel);
my @KINDS    = qw(ok invalid length overflow null internal);
my %RANGE    = (
    u32   => [ 0,           4_294_967_295 ],
    i32   => [ -2_147_483_648, 2_147_483_647 ],
    usize => [ 0,           18_446_744_073_709_551_615 ],
    u64   => [ 0,           18_446_744_073_709_551_615 ],
);
my %CTYPE = (
    f64    => ['double'],
    u32    => ['uint32'],
    i32    => ['sint32'],
    u64    => ['uint64'],
    usize  => ['size_t'],
    series => ['sint32'],
    measured => ['record(Math::RiceMath::Circuits::Measured)'],
    f64s   => [ 'opaque', 'size_t' ],
    u64s   => [ 'opaque', 'size_t' ],
    colors => [ 'opaque', 'size_t' ],
    measureds => [ 'opaque', 'size_t' ],
    text   => [ 'opaque', 'size_t' ],
    group  => [ 'opaque', 'opaque', 'opaque' ],
);
my %OUT_SIZE = (
    f64 => 8, u32 => 4, i32 => 4, bool => 4, u64 => 8, measured => 16, uncertain => 24,
    astable => 40, ledchoice => 56, wiredrop => 40, dividerchoice => 64, impedance => 32, pair => 32, rcolors => 32,
);

my ( $ffi, %function );
my $REPOSITORY_ROOT = File::Spec->rel2abs(
    File::Spec->catdir( dirname(__FILE__), ( File::Spec->updir ) x 4 ) );

sub import {
    my ( $class, @names ) = @_;
    return Exporter::export_to_level( 'Math::RiceMath::Circuits::Functions', 1, $class, @names );
}

sub _fail {
    my ( $kind, $name, $reason ) = @_;
    return Math::RiceMath::Circuits::Error->throw( kind => $kind, name => $name, reason => $reason );
}

sub _alien_library {
    return if !eval { require Alien::RiceMath; 1 };
    my @paths = eval { Alien::RiceMath->dynamic_libs() };
    return scalar FFI::CheckLib::find_lib( lib => 'ricemath_circuits_capi', libpath => \@paths )
        if @paths && -d $paths[0];
    return ( grep { defined $_ && -f $_ && /ricemath_circuits_capi/ } @paths )[0];
}

sub _repository_library {
    my ($root) = @_;
    $root //= $REPOSITORY_ROOT;
    return if !-f File::Spec->catfile( $root, 'Cargo.toml' ) || !-d File::Spec->catdir( $root, 'capi' );
    for my $profile (qw(release debug)) {
        for my $name (qw(libricemath_circuits_capi.so libricemath_circuits_capi.dylib ricemath_circuits_capi.dll)) {
            my $path = File::Spec->catfile( $root, 'target', $profile, $name );
            return $path if -f $path;
        }
    }
    return;
}

sub _library_path {
    my $path = $ENV{RICEMATH_CIRCUITS_LIB};
    if ( !defined $path || $path eq q{} ) {
        $path = _alien_library() || FFI::CheckLib::find_lib( lib => 'ricemath_circuits_capi' )
            || _repository_library();
    }
    return $path if defined $path && -f $path;
    return _fail( 'internal', 'library',
        'Install the ricemath-circuits C library (ricemath_circuits_capi) or Alien::RiceMath; '
        . 'set RICEMATH_CIRCUITS_LIB to its shared library file (.so, .dylib or .dll)' );
}

sub _platypus {
    return $ffi if $ffi;
    my $new = FFI::Platypus->new( api => 2, lib => _library_path() );
    $ffi = $new;
    return $ffi;
}

sub _number {
    my ( $value, $name ) = @_;
    _fail( 'invalid', $name, 'must be a number' ) if !defined $value || ref $value || !looks_like_number($value);
    return $value + 0;
}

sub _integer {
    my ( $value, $name, $kind ) = @_;
    my $number = _number( $value, $name );
    _fail( 'invalid', $name, 'must be an integer' ) if $number != int $number;
    my ( $low, $high ) = @{ $RANGE{$kind} };
    _fail( 'overflow', $name, "must be from $low to $high" ) if $number < $low || $number > $high;
    return $number;
}

sub _index {
    my ( $value, $name, $list ) = @_;
    if ( defined $value && !ref $value ) {
        for my $i ( 0 .. $#{$list} ) {
            return $i if $list->[$i] eq $value;
        }
    }
    return _fail( 'invalid', $name, 'must be one of ' . join q{, }, @{$list} );
}

sub _list {
    my ( $value, $name ) = @_;
    _fail( 'invalid', $name, 'must be an array reference' ) if ref $value ne 'ARRAY';
    return @{$value};
}

sub _pair {
    my ( $value, $name ) = @_;
    _fail( 'invalid', $name, 'must be a pair [value, std_dev]' ) if ref $value ne 'ARRAY' || @{$value} != 2;
    return ( _number( $value->[0], "$name.value" ), _number( $value->[1], "$name.std_dev" ) );
}

# The pointer is of the caller's own string, so the caller keeps it alive. Do not copy @_ here.
sub _pointer {    ## no critic (RequireArgUnpacking)
    my ($pointer) = scalar_to_buffer( $_[0] );
    return $pointer;
}

# Each branch turns one Perl argument into the C arguments; the buffers stay in @keep until the call ends.
sub _put {
    my ( $spec, $value, $keep ) = @_;
    my ( $kind, $name ) = ( $spec->{t}, $spec->{n} );
    return _number( $value, $name ) if $kind eq 'f64';
    return _integer( $value, $name, $kind ) if $kind =~ /\A(?:u32|i32|u64|usize)\z/;
    return _index( $value, $name, \@SERIES ) if $kind eq 'series';
    if ( $kind eq 'measured' ) {
        my ( $v, $s ) = _pair( $value, $name );
        return Math::RiceMath::Circuits::Measured->new( value => $v, std_dev => $s );
    }
    my ( $buffer, $count );
    if ( $kind eq 'f64s' ) {
        my @items = map { _number( $_, $name ) } _list( $value, $name );
        ( $buffer, $count ) = ( pack( 'd*', @items ), scalar @items );
    }
    elsif ( $kind eq 'u64s' ) {
        my @items = map { _integer( $_, $name, 'u64' ) } _list( $value, $name );
        ( $buffer, $count ) = ( pack( 'Q*', @items ), scalar @items );
    }
    elsif ( $kind eq 'colors' ) {
        my @items = map { _index( $_, $name, \@COLORS ) } _list( $value, $name );
        ( $buffer, $count ) = ( pack( 'l*', @items ), scalar @items );
    }
    elsif ( $kind eq 'measureds' ) {
        my @items = map { _pair( $_, $name ) } _list( $value, $name );
        ( $buffer, $count ) = ( pack( 'd*', @items ), @items / 2 );
    }
    elsif ( $kind eq 'text' ) {
        _fail( 'invalid', $name, 'must be a string' ) if !defined $value || ref $value;
        $buffer = "$value";
        utf8::encode($buffer);
        $count = length $buffer;
    }
    else {
        Carp::confess("unknown argument kind $kind");
    }
    $buffer .= "\0";
    push @{$keep}, $buffer;
    return ( _pointer( $keep->[-1] ), $count );
}

sub _group {
    my ( $spec, $value, $keep ) = @_;
    my $size = $spec->{count};
    my @values = map { _number( $_, 'values' ) } _list( $value->[0], 'values' );
    my @devs   = map { _number( $_, 'std_devs' ) } _list( $value->[1], 'std_devs' );
    _fail( 'length', 'values',   "must have $size items" ) if @values != $size;
    _fail( 'length', 'std_devs', "must have $size items" ) if @devs != $size;
    my $correlation;
    if ( defined $value->[2] ) {
        my @flat = map { ref $_ eq 'ARRAY' ? @{$_} : $_ } _list( $value->[2], 'correlation' );
        @flat = map { _number( $_, 'correlation' ) } @flat;
        _fail( 'length', 'correlation', 'must have ' . $size * $size . ' items' ) if @flat != $size * $size;
        $correlation = pack 'd*', @flat;
    }
    my @blocks = ( pack( 'd*', @values ), pack( 'd*', @devs ) );
    push @blocks, $correlation if defined $correlation;
    my $base = @{$keep};
    push @{$keep}, @blocks;
    return ( _pointer( $keep->[$base] ), _pointer( $keep->[ $base + 1 ] ),
        defined $correlation ? _pointer( $keep->[ $base + 2 ] ) : undef );
}

sub _warning {
    my ($code) = @_;
    return $code >= 0 && $code < @WARNINGS ? $WARNINGS[$code] : 'none';
}

sub _get {
    my ( $spec, $buffer, $count ) = @_;
    my $kind = $spec->{t};
    return unpack 'd', $buffer if $kind eq 'f64';
    return unpack 'L', $buffer if $kind eq 'u32';
    return unpack 'l', $buffer if $kind eq 'i32';
    return unpack( 'l', $buffer ) != 0 ? 1 : 0 if $kind eq 'bool';
    return unpack 'Q', $buffer if $kind eq 'u64';
    return [ unpack 'd2', $buffer ] if $kind eq 'measured';
    if ( $kind eq 'uncertain' ) {
        my ( $v, $s, $w ) = unpack 'ddl', $buffer;
        return [ $v, $s, _warning($w) ];
    }
    return [ map { my ( $v, $s, $w ) = unpack 'ddl', substr $buffer, $_ * 24, 24; [ $v, $s, _warning($w) ] } 0 .. $count - 1 ]
        if $kind eq 'uncertains';
    return [ unpack 'd5', $buffer ] if $kind eq 'astable';
    return [ unpack 'd7', $buffer ] if $kind eq 'ledchoice';
    return [ unpack 'd8', $buffer ] if $kind eq 'dividerchoice';
    return [ unpack 'd5', $buffer ] if $kind eq 'wiredrop';
    return [ unpack 'd4', $buffer ] if $kind eq 'impedance';
    if ( $kind eq 'pair' ) {
        my ( $k, undef, $first, $second, $value ) = unpack 'l l d d d', $buffer;
        return [ $k >= 0 && $k < @PAIRS ? $PAIRS[$k] : 'single', $first, $second, $value ];
    }
    if ( $kind eq 'rcolors' ) {
        my ( $value, $tolerance, $has, undef, $coeff ) = unpack 'd d l l d', $buffer;
        return [ $value, $tolerance, $has ? $coeff : undef ];
    }
    return [ unpack "d$count", $buffer ] if $kind eq 'f64sOut';
    return [ map { $_ >= 0 && $_ < @COLORS ? $COLORS[$_] : 'none' } unpack "l$count", $buffer ] if $kind eq 'colors';
    return Carp::confess("unknown result kind $kind");
}

sub _out_buffer {
    my ( $spec, $count ) = @_;
    my $kind = $spec->{t};
    my $size =
        $kind eq 'uncertains' ? 24 * $count
      : $kind eq 'f64sOut'    ? 8 * $count
      : $kind eq 'colors'     ? 4 * $count
      :                         $OUT_SIZE{$kind};
    return "\0" x ( $size > 0 ? $size : 1 );
}

sub _raise {
    my ( $status, $detail ) = @_;
    my ( undef, $name, $reason ) = unpack 'l Z32 Z96', $detail;
    my $kind = $status > 0 && $status < @KINDS ? $KINDS[$status] : 'internal';
    return _fail( $kind, $name, $reason );
}

sub _types {
    my ($sig) = @_;
    my @types = map { @{ $CTYPE{ $_->{t} } } } @{ $sig->{args} };
    push @types, ('opaque') x ( @{ $sig->{outs} } + 1 );
    return @types;
}

sub call {
    my ( $sig, @given ) = @_;
    my $platypus = _platypus();
    my ( @c_args, @keep, %named );
    my @args = @{ $sig->{args} };
    my $wanted = 0;
    $wanted += $_->{t} eq 'group' ? 3 : 1 for @args;
    _fail( 'length', 'arguments', "expected $wanted arguments" ) if @given > $wanted;
    for my $spec (@args) {
        if ( $spec->{t} eq 'group' ) {
            my @three = splice @given, 0, 3;
            $named{ $spec->{n} } = \@three;
            push @c_args, _group( $spec, \@three, \@keep );
        }
        else {
            my $value = shift @given;
            $named{ $spec->{n} } = $value;
            push @c_args, _put( $spec, $value, \@keep );
        }
    }
    my @outs;
    for my $spec ( @{ $sig->{outs} } ) {
        my $count = $spec->{count} // 0;
        if ( $count =~ /\D/ ) {
            $count = $named{$count};
            _fail( 'invalid', 'bands', 'must be 3, 4 or 5' ) if $count !~ /\A[0-8]\z/;
        }
        push @outs, [ $spec, _out_buffer( $spec, $count ), $count ];
    }
    my $detail = "\0" x 132;
    my $symbol = $sig->{sym};
    $function{$symbol} ||= $platypus->function( $symbol => [ _types($sig) ] => 'sint32' );
    my $status = $function{$symbol}->call( @c_args, ( map { _pointer( $_->[1] ) } @outs ), _pointer($detail) );
    _raise( $status, $detail ) if $status != 0;
    my @result = map { _get( @{$_} ) } @outs;
    if ( $symbol eq 'rm_circuits_parallel_exact' ) {
        return Math::BigRat->new( "$result[0]/$result[1]" );
    }
    return @result == 1 ? $result[0] : \@result;
}

sub e_series_values_call {
    my ($series) = @_;
    my $code     = _index( $series, 'series', \@SERIES );
    my $capacity = 192;
    my $out      = "\0" x ( 2 * $capacity );
    my $needed   = "\0" x 8;
    my $detail   = "\0" x 132;
    my $platypus = _platypus();
    my $symbol   = 'rm_circuits_e_series_values';
    $function{$symbol} ||= $platypus->function( $symbol => [qw(sint32 opaque size_t opaque opaque)] => 'sint32' );
    my $status = $function{$symbol}->call( $code, _pointer($out), $capacity, _pointer($needed), _pointer($detail) );
    _raise( $status, $detail ) if $status != 0;
    my $length = unpack 'Q', $needed;
    return [ unpack "S$length", $out ];
}

1;

__END__

=head1 NAME

Math::RiceMath::Circuits - everyday electronics formulas over the ricemath circuits C library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz resistor_color_code);

    print rc_cutoff_hz( 10000, 1e-8 ), "\n";
    print join( q{ }, @{ resistor_color_code( 4700, 5, 4 ) } ), "\n";

=head1 DESCRIPTION

Standard resistor values (E3 to E192), colour codes, dividers, filters,
resonance, 555 timers, wire gauges and decibels. Each function has a form with
an uncertainty (C<_u>) and a form that spreads the uncertainty of many inputs
(C<_propagate>). The calls are positional; the order of the arguments is the
order of the Rust library. The functions load the C library C<ricemath_circuits_capi>
with L<FFI::Platypus>. Set the environment variable C<RICEMATH_CIRCUITS_LIB> to
its path, or put it where L<FFI::CheckLib> finds it.

A rejected input dies with a L<Math::RiceMath::Circuits::Error> object.
Every function is documented in L<Math::RiceMath::Circuits::Functions>.

=head1 FUNCTIONS

=head2 import

Exports the functions that you name (or C<:all>) into your package.

=head2 call

C<< call( $signature, @arguments ) >> calls one C function from an entry of the
generated table. The generated functions use it; you do not need it.

=head2 e_series_values_call

Reads the values of a series; used by C<e_series_values>.

=head1 LICENSE

MIT OR Apache-2.0.

=cut
