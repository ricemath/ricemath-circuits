use strict;
use warnings;
use Test::More tests => 5;
use File::Spec;
use File::Basename qw(dirname);
use File::Temp qw(tempfile);

my $dir  = File::Spec->catdir( dirname(__FILE__), File::Spec->updir );
my $page = File::Spec->catfile( $dir, 'README.md' );
open my $in, '<', $page or die "cannot read $page";
my $text = do { local $/ = undef; <$in> };
close $in;

my ($code)     = $text =~ /```perl\n(.*?)```/s;
my ($expected) = $text =~ /\nOutput:\n\n```text\n(.*?)```/s;
ok( defined $code && defined $expected, 'the page has an example and its output' );

my ( $handle, $script ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
print {$handle} $code;
close $handle;
my $lib    = File::Spec->catdir( $dir, 'lib' );
my $actual = qx{"$^X" "-I$lib" "$script" 2>&1};
is( $actual, $expected, 'the example gives the output of the page' );

use Math::RiceMath::Circuits ();
my @listed = $text =~ /^\| `(\w+)` \|/mg;
my %listed = map { $_ => 1 } @listed;
cmp_ok( scalar @listed, '>', 150, 'the page lists the functions' );
is( scalar( grep { !Math::RiceMath::Circuits->can($_) } @listed ), 0, 'each listed function exists' );
is( scalar( grep { !$listed{$_} } @Math::RiceMath::Circuits::EXPORT_OK ), 0, 'each function is listed' );
