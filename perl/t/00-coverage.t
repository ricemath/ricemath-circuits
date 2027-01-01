use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use File::Spec;

use Math::RiceMath::Circuits qw(:all);

# Given each public function of the C header, when this test runs, then the package has a Perl function
# and a POD section of the same name.
my $root   = File::Spec->catdir( $Bin, File::Spec->updir, File::Spec->updir );
my $header = File::Spec->catfile( $root, 'capi', 'include', 'ricemath_circuits.h' );
plan skip_all => 'C header coverage needs the repository capi folder' if !-d File::Spec->catdir( $root, 'capi' );
open my $in, '<', $header or die "cannot read $header: $!";
my @symbols = map { /\Aint32_t rm_circuits_(\w+)\(/ ? $1 : () } <$in>;
# The forms of this language come with its own task: leave out the new _f32, _ratio and _i64 names.
{
    my %all = map { $_ => 1 } @symbols;
    @symbols = grep { !( /\A(\w+)_(?:f32|ratio|i64)\z/ && $all{$1} ) } @symbols;
}
close $in or die "cannot close $header: $!";
cmp_ok( scalar @symbols, '>', 150, 'the header declares the functions' );

my $module = $INC{'Math/RiceMath/Circuits/Functions.pm'};
open my $pod_in, '<', $module or die "cannot read $module: $!";
my %documented = map { /\A=head2 (\w+)/ ? ( $1 => 1 ) : () } <$pod_in>;
close $pod_in or die "cannot close $module: $!";

for my $name (@symbols) {
    ok( Math::RiceMath::Circuits::Functions->can($name), "function $name" );
    ok( $documented{$name}, "POD of $name" );
}

# Given each function of spec/functions, when the header is read, then it has the plain form.
my $spec_dir = File::Spec->catdir( $root, 'spec', 'functions' );
opendir my $dh, $spec_dir or die "cannot read $spec_dir: $!";
my @specs = map { /\A(\w+)\.yaml\z/ ? $1 : () } readdir $dh;
closedir $dh;
my %have = map { $_ => 1 } @symbols;
# Batch calls use a caller-buffer ABI that this language does not expose (docs/language-coverage.md).
for my $name ( grep { !/_batch\z/ } @specs ) {
    ok( $have{$name}, "spec function $name has a Perl function" );
}

done_testing;
