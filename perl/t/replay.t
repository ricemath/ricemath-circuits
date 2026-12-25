use strict;
use warnings;
use Test::More;
use File::Spec;
use File::Basename qw(dirname);

use Math::RiceMath::Circuits ();

my $root = File::Spec->catdir( dirname(__FILE__), File::Spec->updir, File::Spec->updir );
my @rows;
for my $path ( sort glob File::Spec->catfile( $root, 'tests', 'data', '*.tsv' ) ) {
    open my $in, '<', $path or die "cannot read $path";
    while ( my $line = <$in> ) {
        chomp $line;
        push @rows, [ split /\t/, $line, -1 ] if length $line && $line !~ /\A#/;
    }
    close $in;
}
plan skip_all => 'no fixtures in tests/data' if !@rows;

my @ORDER = qw(real imag magnitude phase_rad time_high_s time_low_s period_s frequency_hz duty
    first second value std_dev tolerance_percent temp_coeff_ppm);

sub flat {
    my ($result) = @_;
    return map { flat($_) } @{$result} if ref $result eq 'ARRAY';
    return map { defined $result->{$_} ? $result->{$_} : () } grep { exists $result->{$_} } @ORDER
        if ref $result eq 'HASH';
    return $result =~ /\A[-+0-9.eE]+\z/ ? $result + 0 : ();
}

sub nums { return map { $_ + 0 } split q{ }, $_[0] }

sub same {
    my ( $got, $want ) = @_;
    my $scale = abs $want;
    $scale = 5e-324 if $scale < 5e-324;
    return abs( $got - $want ) <= 1e-12 * $scale;
}

sub compare {
    my ( $what, $got, $want ) = @_;
    return fail( "$what: got " . scalar @{$got} . ' outputs, want ' . scalar @{$want} ) if @{$got} != @{$want};
    for my $i ( 0 .. $#{$want} ) {
        return fail("$what output $i: got $got->[$i], want $want->[$i]") if !same( $got->[$i], $want->[$i] );
    }
    return pass($what);
}

my ( %count, %table );
for my $row (@rows) {
    my ( $kind, @f ) = @{$row};
    if ( $kind eq 'fn' ) {
        my $function = Math::RiceMath::Circuits->can( $f[0] ) or next;
        my @got = map { flat($_) } $function->( nums( $f[1] ) );
        compare( "fn $f[0]", \@got, [ nums( $f[2] ) ] );
    }
    elsif ( $kind eq 'exact' ) {
        my @got = Math::RiceMath::Circuits::parallel_exact( [ split q{ }, $f[0] ] );
        is_deeply( \@got, [ $f[1] + 0, $f[2] + 0 ], "exact $f[0]" );
    }
    elsif ( $kind eq 'slice' and $f[0] =~ /\A(?:series|parallel)\z/ ) {
        my $got = Math::RiceMath::Circuits->can( $f[0] )->( [ nums( $f[1] ) ] );
        compare( "slice $f[0]", [$got], [ $f[2] + 0 ] );
    }
    elsif ( $kind eq 'divider' ) {
        my @got = Math::RiceMath::Circuits::divider_best_pair( $f[1] + 0, $f[0], $f[2] + 0, $f[3] + 0 );
        compare( "divider $f[0]", \@got, [ $f[4] + 0, $f[5] + 0 ] );
    }
    elsif ( $kind eq 'pair' and $f[2] =~ /\A(?:single|series|parallel)\z/ ) {
        my $got = Math::RiceMath::Circuits::resistor_best_pair( $f[1] + 0, $f[0] );
        is( $got->{kind}, $f[2], "pair $f[0] $f[1]" );
    }
    elsif ( $kind eq 'table' ) {
        $table{ $f[0] }[ $f[1] ] = $f[2] + 0;
    }
    $count{$kind}++;
}
for my $series ( sort keys %table ) {
    is_deeply( Math::RiceMath::Circuits::e_series_values($series), $table{$series}, "table $series" );
}
cmp_ok( $count{fn}, '>=', 100, 'the fixtures replayed more than 100 function rows' );
done_testing;
