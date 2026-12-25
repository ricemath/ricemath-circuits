use strict;
use warnings;
use Test::More;
use File::Spec;
use FindBin qw($Bin);
use lib "$Bin/../lib";
use Math::RiceMath::Circuits qw(led_resistor timer_555_astable);

# Given the example of the user page, when it runs, then its output is the text of the page.
my $path = File::Spec->catfile( $Bin, '..', 'README.md' );
open my $fh, '<', $path or BAIL_OUT("cannot open $path: $!");
my $text = do { local $/ = undef; <$fh> };
close $fh;
my @blocks = $text =~ /Output:\n\n```text\n(.*?)\n```/gs;
is( scalar @blocks, 2, 'two output blocks' );

my $t = timer_555_astable( 1000, 10000, 1e-6 );
my $got = led_resistor( 5.0, 2.0, 0.02 ) . " ohm\n" . sprintf( "%.3f Hz, duty %.4f", $t->{frequency_hz}, $t->{duty} );
is( $got, $blocks[0], 'example output' );

my $ok = eval { led_resistor( 2.0, 5.0, 0.02 ); 1 };
is( $@->kind . q{ } . $@->name . q{: } . $@->reason, $blocks[1], 'error output' ) if !$ok;
done_testing;
