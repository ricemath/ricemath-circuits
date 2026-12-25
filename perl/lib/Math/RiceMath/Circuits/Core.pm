package Math::RiceMath::Circuits::Core;

use strict;
use warnings;

our $VERSION = '0.1.0';

use Scalar::Util qw(looks_like_number blessed);
use FFI::Platypus 2.00;
use FFI::Platypus::Buffer qw(scalar_to_pointer);
use FFI::Platypus::Record;
use FFI::CheckLib ();
use File::Basename qw(dirname);
use File::Spec;
use Math::RiceMath::Circuits::Error;

my $ERROR = 'Math::RiceMath::Circuits::Error';

my @SERIES   = qw(E3 E6 E12 E24 E48 E96 E192);
my @COLORS   = qw(black brown red orange yellow green blue violet grey white gold silver none);
my @WARNINGS = qw(none near_limit outside_calibration);
my @PAIRS    = qw(single series parallel);
my %RANGE    = (
    u32 => [ 0,           4_294_967_295 ],
    i32 => [ -2_147_483_648, 2_147_483_647 ],
);
my $U64_MAX = '18446744073709551615';

# Layout of rm_circuits_measured_t: the library takes it by value.
{

    package Math::RiceMath::Circuits::Core::Measured;
    use FFI::Platypus::Record;
    record_layout_1( double => 'value', double => 'std_dev' );
}

my $ffi;
my %function;
my %parsed;

sub _library_path {
    return $ENV{RICEMATH_CIRCUITS_LIB} if $ENV{RICEMATH_CIRCUITS_LIB};
    my $near = File::Spec->catfile( dirname(__FILE__), 'libricemath_circuits_capi.so' );
    return $near if -f $near;
    my $found = FFI::CheckLib::find_lib( lib => 'ricemath_circuits_capi' );
    return $found if $found;
    $ERROR->throw( 5, 'library', 'cannot find the C library; set RICEMATH_CIRCUITS_LIB' );
    return;
}

sub _ffi {
    return $ffi if $ffi;
    my $path = _library_path();
    $ffi = FFI::Platypus->new( api => 2, lib => $path );
    $ffi->type( 'record(Math::RiceMath::Circuits::Core::Measured)' => 'measured_t' );
    return $ffi;
}

sub _parse {
    my ($text) = @_;
    return $parsed{$text} //= do {
        my ( $in, $out ) = split /\s*>\s*/, $text, 2;
        my $item = sub {
            my ( $name, $type, $count ) = split /:/, $_[0];
            return { n => $name, t => $type, count => $count };
        };
        { args => [ map { $item->($_) } split q{ }, $in // q{} ], outs => [ map { $item->($_) } split q{ }, $out // q{} ] };
    };
}

my %C_TYPE = (
    f64 => ['double'], u32 => ['uint32'], i32 => ['sint32'], u64 => ['uint64'], usize => ['size_t'],
    series => ['sint32'], measured => ['measured_t'], group => [ 'opaque', 'opaque', 'opaque' ],
);
$C_TYPE{$_} = [ 'opaque', 'size_t' ] for qw(f64s u64s colors measureds text);

sub _function {
    my ( $symbol, $sig ) = @_;
    return $function{$symbol} //= do {
        my @types = map { @{ $C_TYPE{ $_->{t} } } } @{ $sig->{args} };
        push @types, ('opaque') x ( scalar @{ $sig->{outs} } + 1 );
        _ffi()->function( $symbol => \@types => 'sint32' );
    };
}

sub _number {
    my ( $value, $name ) = @_;
    $ERROR->throw( 1, $name, 'must be a number' )
        if !defined $value || ref $value || !looks_like_number($value);
    return $value + 0;
}

sub _integer {
    my ( $value, $name, $type ) = @_;
    $ERROR->throw( 1, $name, 'must be an integer' )
        if !defined $value || ref $value || $value !~ /\A-?[0-9]+\z/;
    if ( my $range = $RANGE{$type} ) {
        $ERROR->throw( 3, $name, "must be from $range->[0] to $range->[1]" )
            if $value < $range->[0] || $value > $range->[1];
    }
    else {
        ( my $digits = $value ) =~ s/\A\+?0*(?=[0-9])//;
        $ERROR->throw( 3, $name, "must be from 0 to $U64_MAX" )
            if $digits =~ /\A-/ || length $digits > 20 || ( length $digits == 20 && $digits gt $U64_MAX );
    }
    return $value;
}

sub _index {
    my ( $value, $name, $list ) = @_;
    for my $i ( 0 .. $#{$list} ) {
        return $i if defined $value && !ref $value && $value eq $list->[$i];
    }
    $ERROR->throw( 1, $name, 'must be one of ' . join q{, }, @{$list} );
    return;
}

sub _pair_in {
    my ( $value, $name ) = @_;
    my ( $v, $s );
    if ( ref $value eq 'ARRAY' && @{$value} == 2 ) {
        ( $v, $s ) = @{$value};
    }
    elsif ( ref $value eq 'HASH' && exists $value->{value} && exists $value->{std_dev} ) {
        ( $v, $s ) = @{$value}{qw(value std_dev)};
    }
    else {
        $ERROR->throw( 1, $name, 'must be a pair [value, std_dev]' );
    }
    return Math::RiceMath::Circuits::Core::Measured->new(
        value   => _number( $v, "$name.value" ),
        std_dev => _number( $s, "$name.std_dev" ),
    );
}

sub _list {
    my ( $value, $name ) = @_;
    $ERROR->throw( 1, $name, 'must be an array reference' ) if ref $value ne 'ARRAY';
    return $value;
}

# Keeps each buffer in @keep so that the pointer stays valid during the call.
sub _pointer {
    my ( $keep, $bytes ) = @_;
    $bytes = "\0" x 8 if length $bytes == 0;
    push @{$keep}, \$bytes;
    my ($pointer) = scalar_to_pointer( ${ $keep->[-1] } );
    return $pointer;
}

sub _doubles {
    my ( $keep, $value, $name ) = @_;
    my @items = map { _number( $_, $name ) } @{ _list( $value, $name ) };
    return ( _pointer( $keep, pack 'd*', @items ), scalar @items );
}

sub _put {
    my ( $keep, $spec, $value ) = @_;
    my ( $type, $name ) = ( $spec->{t}, $spec->{n} );
    return _number( $value, $name ) if $type eq 'f64';
    return _integer( $value, $name, $type ) if $type =~ /\A(?:u32|i32|u64|usize)\z/;
    return _index( $value, $name, \@SERIES ) if $type eq 'series';
    return _pair_in( $value, $name ) if $type eq 'measured';
    return _doubles( $keep, $value, $name ) if $type eq 'f64s';
    if ( $type eq 'u64s' ) {
        my @items = map { _integer( $_, $name, 'u64' ) } @{ _list( $value, $name ) };
        return ( _pointer( $keep, pack 'Q*', @items ), scalar @items );
    }
    if ( $type eq 'colors' ) {
        my @items = map { _index( $_, $name, \@COLORS ) } @{ _list( $value, $name ) };
        return ( _pointer( $keep, pack 'l*', @items ), scalar @items );
    }
    if ( $type eq 'measureds' ) {
        my @pairs = map { _pair_in( $_, $name ) } @{ _list( $value, $name ) };
        return ( _pointer( $keep, pack 'd*', map { ( $_->value, $_->std_dev ) } @pairs ), scalar @pairs );
    }
    if ( $type eq 'text' ) {
        $ERROR->throw( 1, $name, 'must be a string' ) if !defined $value || ref $value;
        my $bytes = $value;
        utf8::encode($bytes);
        return ( _pointer( $keep, $bytes ), length $bytes );
    }
    die "unknown argument type $type";
}

sub _group {
    my ( $keep, $spec, $value ) = @_;
    my ( $values, $devs, $corr ) = @{$value};
    my $size = $spec->{count};
    my ( $pv, $nv ) = _doubles( $keep, $values, 'values' );
    my ( $pd, $nd ) = _doubles( $keep, $devs,   'std_devs' );
    $ERROR->throw( 2, 'values',   "must have $size items" ) if $nv != $size;
    $ERROR->throw( 2, 'std_devs', "must have $size items" ) if $nd != $size;
    my $pc;
    if ( defined $corr ) {
        my @flat = map { ref $_ eq 'ARRAY' ? @{$_} : $_ } @{ _list( $corr, 'correlation' ) };
        my $count;
        ( $pc, $count ) = _doubles( $keep, \@flat, 'correlation' );
        $ERROR->throw( 2, 'correlation', 'must have ' . $size * $size . ' items' ) if $count != $size * $size;
    }
    return ( $pv, $pd, $pc );
}

# Byte size of one output buffer, and how to read it.
sub _buffer_size {
    my ( $type, $count ) = @_;
    my %fixed = (
        f64 => 8, u32 => 4, i32 => 4, bool => 4, u64 => 8, measured => 16, uncertain => 24,
        astable => 40, impedance => 32, pair => 32, rcolors => 32,
    );
    return $fixed{$type} if exists $fixed{$type};
    return 24 * $count if $type eq 'uncertains';
    return 8 * $count  if $type eq 'f64sOut';
    return 4 * $count  if $type eq 'colors';
    return 2 * $count  if $type eq 'u16s';
    die "unknown output type $type";
}

sub _uncertain {
    my ($bytes) = @_;
    my ( $value, $std_dev, $warning ) = unpack 'ddl', $bytes;
    return {
        value   => $value,
        std_dev => $std_dev,
        warning => ( $warning >= 0 && $warning < 3 ) ? $WARNINGS[$warning] : 'none',
    };
}

sub _read {
    my ( $type, $bytes, $count ) = @_;
    return unpack 'd', $bytes if $type eq 'f64';
    return unpack 'L', $bytes if $type eq 'u32';
    return unpack 'l', $bytes if $type eq 'i32';
    return ( unpack 'l', $bytes ) != 0 ? 1 : 0 if $type eq 'bool';
    return unpack 'Q', $bytes if $type eq 'u64';
    if ( $type eq 'measured' ) {
        my ( $value, $std_dev ) = unpack 'dd', $bytes;
        return { value => $value, std_dev => $std_dev };
    }
    return _uncertain($bytes) if $type eq 'uncertain';
    return [ map { _uncertain( substr $bytes, 24 * $_, 24 ) } 0 .. $count - 1 ] if $type eq 'uncertains';
    if ( $type eq 'astable' ) {
        my %out;
        @out{qw(time_high_s time_low_s period_s frequency_hz duty)} = unpack 'd5', $bytes;
        return \%out;
    }
    if ( $type eq 'impedance' ) {
        my %out;
        @out{qw(real imag magnitude phase_rad)} = unpack 'd4', $bytes;
        return \%out;
    }
    if ( $type eq 'pair' ) {
        my ( $kind, $first, $second, $value ) = unpack 'l x4 d3', $bytes;
        return { kind => ( $kind >= 0 && $kind < 3 ? $PAIRS[$kind] : 'single' ), first => $first, second => $second, value => $value };
    }
    if ( $type eq 'rcolors' ) {
        my ( $value, $tolerance, $has, $coeff ) = unpack 'd d l x4 d', $bytes;
        return { value => $value, tolerance_percent => $tolerance, temp_coeff_ppm => $has ? $coeff : undef };
    }
    return [ unpack "d$count", $bytes ] if $type eq 'f64sOut';
    return [ map { ( $_ >= 0 && $_ < @COLORS ) ? $COLORS[$_] : 'none' } unpack "l$count", $bytes ] if $type eq 'colors';
    return [ unpack "S$count", $bytes ] if $type eq 'u16s';
    die "unknown output type $type";
}

# Calls one C function. $text is the signature of the generated wrapper.
sub call {
    my ( $name, $text, @given ) = @_;
    my $sig = _parse($text);
    my @expect = @{ $sig->{args} };
    my $group  = grep { $_->{t} eq 'group' } @expect;
    my $low    = @expect + 1 * $group;
    my $high   = @expect + 2 * $group;
    $ERROR->throw( 1, 'arguments', "needs $low to $high arguments, got " . scalar(@given) )
        if $group ? ( @given < $low || @given > $high ) : @given != $low;
    my ( @keep, @c_args, %named );
    for my $spec (@expect) {
        if ( $spec->{t} eq 'group' ) {
            my @three = splice @given, 0, 3;
            push @c_args, _group( \@keep, $spec, \@three );
            next;
        }
        my $value = shift @given;
        $named{ $spec->{n} } = $value;
        push @c_args, _put( \@keep, $spec, $value );
    }
    my @outs;
    for my $spec ( @{ $sig->{outs} } ) {
        my $count = $spec->{count} // 0;
        if ( $count =~ /\D/ ) {
            $count = $named{$count};
            $ERROR->throw( 1, 'bands', 'must be 3, 4 or 5' )
                if !defined $count || $count !~ /\A[0-9]+\z/ || $count > 8;
        }
        my $size   = _buffer_size( $spec->{t}, $count );
        my $buffer = "\0" x ( $size || 8 );
        push @outs, [ $spec->{t}, \$buffer, $count ];
    }
    my $detail = "\0" x 132;
    my @pointers = map { scalar_to_pointer( ${ $_->[1] } ) } @outs;
    my ($detail_pointer) = scalar_to_pointer($detail);
    my $symbol = "rm_circuits_$name";
    my $status = _function( $symbol, $sig )->call( @c_args, @pointers, $detail_pointer );
    if ( $status != 0 ) {
        my ( undef, $argument, $reason ) = unpack 'l Z32 Z96', $detail;
        $ERROR->throw( $status, $argument, $reason );
    }
    my @result = map { _read( $_->[0], ${ $_->[1] }, $_->[2] ) } @outs;
    return $result[0] if @result == 1;
    return @result;
}

# The values of an E series: the C function writes into a buffer of 192 numbers.
sub e_series_values {
    my ($series) = @_;
    my $code     = _index( $series, 'series', \@SERIES );
    my $out      = "\0" x 384;
    my $needed   = "\0" x 8;
    my $detail   = "\0" x 132;
    my ($p_out)    = scalar_to_pointer($out);
    my ($p_needed) = scalar_to_pointer($needed);
    my ($p_detail) = scalar_to_pointer($detail);
    my $function = $function{rm_circuits_e_series_values} //=
        _ffi()->function( 'rm_circuits_e_series_values' => [ 'sint32', 'opaque', 'size_t', 'opaque', 'opaque' ] => 'sint32' );
    my $status = $function->call( $code, $p_out, 192, $p_needed, $p_detail );
    if ( $status != 0 ) {
        my ( undef, $argument, $reason ) = unpack 'l Z32 Z96', $detail;
        $ERROR->throw( $status, $argument, $reason );
    }
    return [ unpack 'S' . unpack( 'Q', $needed ), $out ];
}

1;

__END__

=head1 NAME

Math::RiceMath::Circuits::Core - call the C library for Math::RiceMath::Circuits

=head1 DESCRIPTION

This module is internal. It loads the C library with FFI::Platypus, turns Perl values into C arguments and
back, and turns a status of the C library into a L<Math::RiceMath::Circuits::Error> object. Use
L<Math::RiceMath::Circuits> instead.

The library file comes from the environment variable C<RICEMATH_CIRCUITS_LIB>, from the folder of this
module, or from the system library path (the name C<ricemath_circuits_capi>).

=head1 FUNCTIONS

=head2 call

C<call($name, $signature, @arguments)> calls the C function C<rm_circuits_$name>. The signature is a text
such as C<"v_in:f64 v_ref:f64 bits:u32 E<gt> out:u32"> that the generated wrapper passes. It returns the
one output, or the list of outputs.

=cut

=head2 e_series_values

C<e_series_values($series)> returns the values of a series as an array reference of integers.

=cut
