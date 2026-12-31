use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use File::Spec;
use Math::BigRat;

use Math::RiceMath::Circuits qw(:all);

# Given the fixtures of tests/data (written by tools/oracle), when they are replayed through the C library,
# then each result agrees with the Rust result: relative 1e-12, the tolerance of the other bindings.
my $data = File::Spec->catdir( $Bin, File::Spec->updir, File::Spec->updir, 'tests', 'data' );
my $spec = File::Spec->catdir( $Bin, File::Spec->updir, File::Spec->updir, 'spec' );
plan skip_all => 'Oracle replay needs repository tests/data' if !-d $spec;
opendir my $dh, $data or die "cannot read $data: $!";
my @files = sort grep { /\.tsv\z/ } readdir $dh;
closedir $dh;

my @rows;
for my $file (@files) {
    open my $in, '<', File::Spec->catfile( $data, $file ) or die "cannot read $file: $!";
    while ( my $line = <$in> ) {
        chomp $line;
        push @rows, [ split /\t/, $line ] if length $line && $line !~ /\A#/;
    }
    close $in or die "cannot close $file: $!";
}

sub flat {
    my ($result) = @_;
    return map { flat($_) } @{$result} if ref $result eq 'ARRAY';
    return () if !defined $result || $result !~ /\A[-+0-9.eE]+\z/;
    return $result + 0;
}

sub near {
    my ( $got, $want ) = @_;
    my $scale = abs $want > 5e-324 ? abs $want : 5e-324;
    return abs( $got - $want ) <= 1e-12 * $scale;
}

sub nums {
    my ($text) = @_;
    return map { $_ + 0 } split q{ }, $text;
}

my $bad      = 0;
my $replayed = 0;
for my $row ( grep { $_->[0] eq 'fn' } @rows ) {
    my ( undef, $name, $inputs, $outputs ) = @{$row};
    my $function = Math::RiceMath::Circuits::Functions->can($name) or next;
    my @got  = flat( scalar $function->( nums($inputs) ) );
    my @want = nums($outputs);
    my $ok   = @got == @want;
    for my $i ( 0 .. $#want ) {
        $ok &&= near( $got[$i], $want[$i] );
    }
    $bad++ if !$ok;
    diag("$name $inputs: got @got, want @want") if !$ok && $bad < 5;
    $replayed++;
}
is( $bad, 0, 'each fn row agrees with the Rust result' );
cmp_ok( $replayed, '>=', 100, 'at least 100 fn rows replayed' );

for my $row ( grep { $_->[0] eq 'exact' } @rows ) {
    my $got = parallel_exact( [ split q{ }, $row->[1] ] );
    is( $got, Math::BigRat->new("$row->[2]/$row->[3]"), "parallel_exact $row->[1]" );
}

for my $row ( grep { $_->[0] eq 'slice' && $_->[1] =~ /\A(?:series|parallel)\z/ } @rows ) {
    my $function = Math::RiceMath::Circuits::Functions->can( $row->[1] );
    ok( near( $function->( [ nums( $row->[2] ) ] ), $row->[3] + 0 ), "slice $row->[1] $row->[2]" );
}

for my $row ( grep { $_->[0] eq 'divider' } @rows ) {
    my $pair = divider_best_pair( $row->[2] + 0, $row->[1], $row->[3] + 0, $row->[4] + 0 );
    is_deeply( $pair, [ $row->[5] + 0, $row->[6] + 0 ], "divider $row->[1] $row->[2]" );
}

for my $row ( grep { $_->[0] eq 'pair' && $_->[3] =~ /\A(?:single|series|parallel)\z/ } @rows ) {
    is( resistor_best_pair( $row->[2] + 0, $row->[1] )->[0], $row->[3], "pair $row->[1] $row->[2]" );
}

for my $row ( grep { $_->[0] eq 'rmark' } @rows ) {
    ok( near( resistor_from_mark( $row->[1] ), $row->[2] + 0 ), "resistor mark $row->[1]" ) if $row->[2] =~ /\A[-+0-9.eE]+\z/;
}

done_testing;
