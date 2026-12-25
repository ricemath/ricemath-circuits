package Math::RiceMath::Circuits;

use strict;
use warnings;

use Carp ();
use File::Spec ();
use FFI::Platypus 2.00;
use FFI::Platypus::Buffer qw(scalar_to_pointer);
use Scalar::Util qw(looks_like_number);

use Math::RiceMath::Circuits::Error;
use Math::RiceMath::Circuits::Functions;

our $VERSION = '0.001';

# One record for a measured number, passed by value.
{

    package Math::RiceMath::Circuits::Measured;    ## no critic (ProhibitMultiplePackages)
    use FFI::Platypus::Record;
    record_layout_1( double => 'value', double => 'std_dev' );
}

my $MEASURED = 'record(Math::RiceMath::Circuits::Measured)';
my $DETAIL   = 132;                                    # kind, argument[32], reason[96]
my %RECORD   = (                                      # template, size, field names
    measured        => [ 'd2',        16, qw(value std_dev) ],
    pair            => [ 'l x4 d3',   32, qw(kind first second value) ],
    astable555      => [ 'd5',        40, qw(time_high_s time_low_s period_s frequency_hz duty) ],
    impedance       => [ 'd4',        32, qw(real imag magnitude phase_rad) ],
    resistor_colors => [ 'd2 l x4 d', 32, qw(value tolerance_percent has_temp_coeff temp_coeff_ppm) ],
);
my $UNCERTAIN = 24;                                    # value, std_dev, warning

my $FFI;
my @NAMES;

sub _library {
    return $ENV{RICEMATH_CIRCUITS_LIB} if defined $ENV{RICEMATH_CIRCUITS_LIB};
    my $file = $^O eq 'darwin' ? 'libricemath_circuits_capi.dylib' : 'libricemath_circuits_capi.so';
    my ( $volume, $dir ) = File::Spec->splitpath( $INC{'Math/RiceMath/Circuits.pm'} );
    my @up = ( File::Spec->splitdir($dir) );
    for my $depth ( 4 .. 7 ) {
        my @top = @up;
        pop @top for 1 .. $depth;
        for my $profile (qw(release debug)) {
            my $path = File::Spec->catpath( $volume, File::Spec->catdir( @top, 'target', $profile ), $file );
            return $path if -e $path;
        }
    }
    return $file;
}

sub _fail {
    my ( $kind, $name, $reason ) = @_;
    die Math::RiceMath::Circuits::Error->new( kind => $kind, name => $name, reason => $reason );
}

sub _number {
    my ( $value, $name ) = @_;
    _fail( 'invalid', $name, 'must be a number' ) if !defined $value || !looks_like_number($value);
    return $value;
}

sub _integer {
    my ( $value, $name ) = @_;
    _number( $value, $name );
    _fail( 'invalid', $name, 'must be a whole number from 0' ) if $value != int($value) || $value < 0 && $name ne 'gauge';
    return int $value;
}

sub _list {
    my ( $value, $name ) = @_;
    _fail( 'invalid', $name, 'must be an array reference' ) if ref $value ne 'ARRAY';
    return $value;
}

sub _flat {
    my ($matrix) = @_;
    return map { ref $_ eq 'ARRAY' ? @{$_} : $_ } @{$matrix};
}

# The caller keeps the buffer alive: the pointer is the address of the argument itself.
sub _pointer {    ## no critic (RequireArgUnpacking)
    my ($pointer) = scalar_to_pointer( $_[0] );
    return $pointer;
}

# Stores the bytes in the keep list and gives their address; the list keeps them alive for the call.
sub _keep {
    my ( $keep, $bytes ) = @_;
    push @{$keep}, $bytes;
    return _pointer( $keep->[-1] );
}

sub _ffi {
    return $FFI ||= FFI::Platypus->new( api => 2, lib => [ _library() ] );
}

sub _input {
    my ( $kind, $name, $value, $types, $args, $keep ) = @_;
    if ( $kind eq 'f' ) { push @{$types}, 'double'; push @{$args}, _number( $value, $name ); }
    elsif ( $kind eq 'i' ) { push @{$types}, 'sint32'; push @{$args}, _number( $value, $name ) + 0; }
    elsif ( $kind eq 'u' or $kind eq 'z' ) {
        push @{$types}, $kind eq 'u' ? 'uint32' : 'size_t';
        push @{$args}, _integer( $value, $name );
    }
    elsif ( $kind eq 'm' ) {
        _list( $value, $name );
        _fail( 'invalid', $name, 'must be [value, std_dev]' ) if @{$value} != 2;
        push @{$types}, $MEASURED;
        push @{$args},
          Math::RiceMath::Circuits::Measured->new(
            value   => _number( $value->[0], $name ),
            std_dev => _number( $value->[1], $name )
          );
    }
    else {
        my $bytes = _pack_list( $kind, $name, $value );
        push @{$types}, 'opaque', 'size_t';
        $bytes = "\0" if $bytes eq q{};
        push @{$args}, _keep( $keep, $bytes ), scalar @{$value};
    }
    return;
}

sub _pack_list {
    my ( $kind, $name, $value ) = @_;
    _list( $value, $name );
    my @items = @{$value};
    if ( $kind eq 'F' ) { return pack 'd*', map { _number( $_, $name ) } @items; }
    if ( $kind eq 'U' ) { return pack 'Q*', map { _integer( $_, $name ) } @items; }
    if ( $kind eq 'B' ) { return pack 'l*', map { _integer( $_, $name ) } @items; }
    if ( $kind eq 'M' ) {
        return join q{},
          map { _fail( 'invalid', $name, 'must be [value, std_dev]' ) if ref $_ ne 'ARRAY'; pack 'd2', map { _number( $_, $name ) } @{$_} } @items;
    }
    my $text = $value;
    return $text;
}

sub _build {
    my ( $name, $row ) = @_;
    my ( $ins, $outs, $inames, undef, $nin, $count ) = map { s/^\s+|\s+$//gr } split /\|/, $row;
    my @ins    = split q{ }, $ins;
    my @outs   = split q{ }, $outs;
    my @inames = split q{ }, $inames;
    my $cname  = "rm_circuits_$name";
    my $cfunc;
    return sub {
        my @given = @_;
        my $want  = scalar grep { $_ ne 'pc' } @ins;
        Carp::croak("$name needs $want arguments") if @given < $want || @given > scalar @ins;
        my ( @types, @args, @keep );
        my %seen;
        for my $at ( 0 .. $#ins ) {
            my ( $kind, $arg ) = ( $ins[$at], $inames[$at] );
            if ( $kind eq 'T' ) {
                my $text = $given[$at];
                _fail( 'invalid', $arg, 'must be text' ) if !defined $text || ref $text;
                utf8::encode( $text = "$text" );
                push @types, 'opaque', 'size_t';
                my $size = length $text;
                $text = "\0" if !$size;
                push @args, _keep( \@keep, $text ), $size;
            }
            elsif ( $kind eq 'pv' or $kind eq 'ps' ) {
                _list( $given[$at], $arg );
                _fail( 'length', $arg, "needs $nin numbers" ) if @{ $given[$at] } != $nin;
                my $bytes = pack 'd*', map { _number( $_, $arg ) } @{ $given[$at] };
                push @types, 'opaque';
                push @args,  _keep( \@keep, $bytes );
            }
            elsif ( $kind eq 'pc' ) {
                push @types, 'opaque';
                if ( defined $given[$at] ) {
                    my @flat = _flat( _list( $given[$at], $arg ) );
                    _fail( 'length', $arg, 'needs a square matrix' ) if @flat != $nin * $nin;
                    my $bytes = pack 'd*', map { _number( $_, $arg ) } @flat;
                    push @args, _keep( \@keep, $bytes );
                }
                else { push @args, undef; }
            }
            else { _input( $kind, $arg, $given[$at], \@types, \@args, \@keep ); }
            $seen{$kind} = $given[$at];
        }
        my $bands = $seen{z};
        my ( @outbuf, @shapes );
        my $oi = 0;
        for my $kind (@outs) {
            my $size =
                $kind eq 'f'        ? 8 * $count
              : $kind eq 'u32'      ? 4
              : $kind eq 'i32'      ? 4
              : $kind eq 'unc'      ? $UNCERTAIN * $count
              : $kind eq 'g'        ? 8 * $nin
              : $kind eq 'j'        ? 8 * $nin * $count
              : $kind eq 'colors'   ? 4 * ( $bands // 0 )
              : $kind eq 'f2'       ? 8
              : $kind eq 'u64p'     ? 8
              : $kind eq 'esv'      ? 2 * 192
              : $kind =~ /^rec:(.*)/ ? $RECORD{$1}[1]
              :                       0;
            my @buffers = ( "\0" x $size );
            push @buffers, "\0" x 8 if $kind eq 'f2' or $kind eq 'u64p' or $kind eq 'esv';
            push @outbuf, \@buffers;
            push @keep, \@buffers;
            if ( $kind eq 'esv' ) {
                push @types, 'opaque', 'size_t', 'opaque';
                push @args, _pointer( $buffers[0] ), 192, _pointer( $buffers[1] );
            }
            else {
                push @types, ('opaque') x scalar @buffers;
                push @args, map { _pointer( $buffers[$_] ) } 0 .. $#buffers;
            }
            $oi++;
        }
        my $detail = "\0" x $DETAIL;
        push @types, 'opaque';
        push @args,  _pointer($detail);
        $cfunc ||= _ffi()->function( $cname => \@types => 'sint32' );
        my $status = $cfunc->call(@args);
        if ($status) {
            my ( $kind, $arg, $reason ) = unpack 'l Z32 Z96', $detail;
            $kind = $status if !$kind;
            _fail( $Math::RiceMath::Circuits::Error::KINDS{$kind} // 'internal', $arg, $reason );
        }
        return _result( $name, \@outs, \@outbuf, $count, $nin );
    };
}

sub _unc {
    my ( $bytes, $at ) = @_;
    my ( $value, $std, $warning ) = unpack 'd2 l', substr $bytes, $at * $UNCERTAIN, $UNCERTAIN;
    return { value => $value, std_dev => $std, warning => $warning };
}

sub _result {
    my ( $name, $outs, $outbuf, $count, $nin ) = @_;
    my ( %hash, @list, $single, $is_hash );
    for my $at ( 0 .. $#{$outs} ) {
        my ( $kind, $buf ) = ( $outs->[$at], $outbuf->[$at] );
        if ( $kind eq 'f' ) {
            my @v = unpack 'd*', $buf->[0];
            $single = $count == 1 ? $v[0] : \@v;
        }
        elsif ( $kind eq 'u32' ) { $single = unpack 'L', $buf->[0]; }
        elsif ( $kind eq 'i32' ) { $single = unpack 'l', $buf->[0]; }
        elsif ( $kind eq 'unc' ) {
            my @u = map { _unc( $buf->[0], $_ ) } 0 .. $count - 1;
            if ( $count == 1 ) { %hash = ( %hash, %{ $u[0] } ); }
            else               { $hash{results} = \@u; }
            $is_hash = 1;
        }
        elsif ( $kind eq 'g' ) { $hash{gradient} = [ unpack 'd*', $buf->[0] ]; }
        elsif ( $kind eq 'j' ) {
            my @flat = unpack 'd*', $buf->[0];
            $hash{jacobian} = [ map { [ splice @flat, 0, $nin ] } 1 .. $count ];
        }
        elsif ( $kind eq 'colors' ) {
            my $colors = [ unpack 'l*', $buf->[0] ];
            if ($is_hash or grep { $_ eq 'unc' } @{$outs}) { $hash{colors} = $colors; $is_hash = 1; }
            else { $single = $colors; }
        }
        elsif ( $kind eq 'f2' )   { push @list, unpack 'd', $buf->[0]; push @list, unpack 'd', $buf->[1]; }
        elsif ( $kind eq 'u64p' ) { push @list, unpack( 'Q', $buf->[0] ), unpack( 'Q', $buf->[1] ); }
        elsif ( $kind eq 'esv' ) {
            my $needed = unpack 'Q', $buf->[1];
            $single = [ unpack "S$needed", $buf->[0] ];
        }
        elsif ( $kind =~ /^rec:(.*)/ ) {
            my ( $template, undef, @fields ) = @{ $RECORD{$1} };
            my @v = unpack $template, $buf->[0];
            $single = { map { $fields[$_] => $v[$_] } 0 .. $#fields };
        }
    }
    return $is_hash ? \%hash : @list ? @list : $single;
}

sub import {
    my ( $class, @wanted ) = @_;
    my $caller = caller;
    @wanted = @NAMES if grep { $_ eq ':all' } @wanted;
    no strict 'refs';    ## no critic (ProhibitNoStrict)
    for my $name (@wanted) {
        Carp::croak("$name is not a function of $class") if !exists $Math::RiceMath::Circuits::Functions::SPEC{$name};
        *{"${caller}::$name"} = \&{"${class}::$name"};
    }
    return;
}

sub function_names { return @NAMES; }

sub _install {
    no strict 'refs';    ## no critic (ProhibitNoStrict)
    for my $name ( sort keys %Math::RiceMath::Circuits::Functions::SPEC ) {
        *{$name} = _build( $name, $Math::RiceMath::Circuits::Functions::SPEC{$name} );
        push @NAMES, $name;
    }
    return;
}

_install();

1;

__END__

=head1 NAME

Math::RiceMath::Circuits - electronic circuit functions from the ricemath-circuits library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(led_resistor);
    print led_resistor( 5.0, 2.0, 0.02 ), "\n";

=head1 DESCRIPTION

Each function of the C interface of the library is a function of this module, with the same name
without the prefix C<rm_circuits_>. L<Math::RiceMath::Circuits::Functions> has the list and the units.
The module finds the shared library in C<target/release> or C<target/debug> of the repository. Set the
variable C<RICEMATH_CIRCUITS_LIB> to the full name of the library to use another one.

=head1 ERRORS

A refused input dies with a L<Math::RiceMath::Circuits::Error> object.

=head1 FUNCTIONS

=over 4

=item B<import>(@names)

Puts the named functions, or all of them with C<:all>, in the package of the caller.

=item B<function_names>()

Gives the names of all the functions.

=back

=head1 LICENSE

MIT OR Apache-2.0.

=cut
