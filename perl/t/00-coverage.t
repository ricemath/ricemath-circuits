use strict;
use warnings;
use Test::More;
use File::Spec;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Math::RiceMath::Circuits;

# Given each public function of the C header, when the package loads, then it has a Perl function of the same name.
my $header = File::Spec->catfile( $Bin, '..', '..', 'capi', 'include', 'ricemath_circuits.h' );
open my $fh, '<', $header or BAIL_OUT("cannot open $header: $!");
my @names = map { /^int32_t rm_circuits_(\w+)\(/ ? $1 : () } <$fh>;
close $fh;
cmp_ok( scalar @names, '>=', 189, 'the header has the functions' );
for my $name (@names) {
    ok( Math::RiceMath::Circuits->can($name), "has $name" );
}
is_deeply( [ sort( Math::RiceMath::Circuits::function_names() ) ], [ sort @names ], 'no other function' );

# Each function has a page entry.
my $pod = File::Spec->catfile( $Bin, '..', 'lib', 'Math', 'RiceMath', 'Circuits', 'Functions.pm' );
open my $in, '<', $pod or BAIL_OUT("cannot open $pod: $!");
my $text = do { local $/ = undef; <$in> };
close $in;
for my $name (@names) {
    like( $text, qr/^=item B<\Q$name\E>\(/m, "page of $name" );
}
done_testing;
