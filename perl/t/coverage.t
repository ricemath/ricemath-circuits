use strict;
use warnings;
use Test::More;
use File::Spec;
use File::Basename qw(dirname);

use Math::RiceMath::Circuits ();

my $root   = File::Spec->catdir( dirname(__FILE__), File::Spec->updir, File::Spec->updir );
my $header = File::Spec->catfile( $root, 'capi', 'include', 'ricemath_circuits.h' );
my $module = $INC{'Math/RiceMath/Circuits.pm'};

open my $in, '<', $header or plan skip_all => "no header: $header";
my @symbols = map { /^int32_t rm_circuits_(\w+)\(/ ? $1 : () } <$in>;
close $in;
open my $mod, '<', $module or die "cannot read $module";
my $text = do { local $/ = undef; <$mod> };
close $mod;

plan tests => 1 + 3 * @symbols;
cmp_ok( scalar @symbols, '>', 150, 'the header lists the C functions' );
my %exported = map { $_ => 1 } @Math::RiceMath::Circuits::EXPORT_OK;
for my $name (@symbols) {
    ok( Math::RiceMath::Circuits->can($name), "$name has a Perl function" );
    ok( $exported{$name}, "$name can be imported" );
    like( $text, qr/^=head2 \Q$name\E$/m, "$name has POD" );
}
