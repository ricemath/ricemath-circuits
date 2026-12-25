use strict;
use warnings;
use Test::More;
use File::Spec;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use FFI::Platypus 2.00;
use FFI::Platypus::Buffer qw(scalar_to_pointer);
use Math::RiceMath::Circuits;

# Given the fixtures, when they are replayed, then each result agrees with the oracle value.
# The plain result has the bits of the raw C call; the oracle value is a decimal text,
# so the comparison with it uses a relative tolerance of 1e-12.
my $TOLERANCE = 1e-12;
my $ffi = FFI::Platypus->new( api => 2, lib => [ Math::RiceMath::Circuits::_library() ] );
my %raw;

sub close_enough {
    my ( $got, $want ) = @_;
    return abs( $got - $want ) <= $TOLERANCE * ( abs($want) > 1e-300 ? abs($want) : 1 );
}

sub raw_call {
    my ( $name, @in ) = @_;
    my $f = $raw{$name} ||= $ffi->function( "rm_circuits_$name" => [ ('double') x scalar(@in), 'opaque', 'opaque' ] => 'sint32' );
    my $out = "\0" x 8;
    my ($pointer) = scalar_to_pointer($out);
    my $status = $f->call( @in, $pointer, undef );
    return ( $status, unpack 'd', $out );
}

my ( $compared, $rejected, $gradients ) = ( 0, 0, 0 );
for my $file (qw(reactance networks led_timer)) {
    my $path = File::Spec->catfile( $Bin, '..', '..', 'tests', 'data', "$file.tsv" );
    open my $fh, '<', $path or BAIL_OUT("cannot open $path: $!");
    while ( my $line = <$fh> ) {
        chomp $line;
        my ( $tag, $name, $in, $out, $grad ) = split /\t/, $line;
        next if !defined $tag or $tag ne 'fn';
        my $function = Math::RiceMath::Circuits->can($name) or next;
        my $propagate = Math::RiceMath::Circuits->can( $name . '_propagate' );
        my @in = split q{ }, $in;
        my @grad = split q{ }, $grad // q{};
        next if !@in or @grad != @in;
        my $got = eval { $function->(@in) };
        if ( !defined $got ) {
            $rejected++;
            is( ref $@ ? $@->kind : $@, 'invalid', "$name rejects the input" ) or diag($line);
            next;
        }
        $compared++;
        my ( $status, $bits ) = raw_call( $name, @in );
        is( $status, 0, "$name raw status" );
        is( unpack( 'H*', pack 'd', $got ), unpack( 'H*', pack 'd', $bits ), "$name has the bits of the C call" );
        ok( close_enough( $got, $out ), "$name agrees with the oracle" ) or diag("$name @in: $got against $out");
        next if !$propagate;
        my $p = eval { $propagate->( \@in, [ (0) x @in ], undef ) };
        next if !$p;
        $gradients++;
        my $scale = 0;
        for my $g (@grad) { $scale = abs $g if abs $g > $scale }
        for my $at ( 0 .. $#in ) {
            ok( abs( $p->{gradient}[$at] - $grad[$at] ) <= $TOLERANCE * $scale, "$name gradient $at" )
              or diag("$name @in: $p->{gradient}[$at] against $grad[$at]");
        }
    }
    close $fh;
}
cmp_ok( $compared, '>', 100, 'many rows replayed' );
cmp_ok( $gradients, '>', 100, 'many gradients replayed' );
diag("replayed $compared rows, $gradients gradients, $rejected rejected");
done_testing;
