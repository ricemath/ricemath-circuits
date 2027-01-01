use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use File::Spec;
use File::Temp qw(tempdir);

# Given the example of perl/README.md, when it runs, then it prints the output that the page shows.
my $page = File::Spec->catfile( $Bin, File::Spec->updir, 'README.md' );
open my $in, '<', $page or die "cannot read $page: $!";
my $text = do { local $/ = undef; <$in> };
close $in or die "cannot close $page: $!";

my ($tail) = $text =~ /^## Example\n(.*)\z/ms or BAIL_OUT('no Example section');
my ($code)     = $tail =~ /```perl\n(.*?)```/s    or BAIL_OUT('no code in the Example section');
my ($expected) = $tail =~ /```text\n(.*?)```/s    or BAIL_OUT('no output in the Example section');

my $dir  = tempdir( CLEANUP => 1 );
my $file = File::Spec->catfile( $dir, 'example.pl' );
open my $out, '>', $file or die "cannot write $file: $!";
print {$out} $code;
close $out or die "cannot close $file: $!";

my $lib = File::Spec->catdir( $Bin, File::Spec->updir, 'lib' );
open my $run, '-|', $^X, "-I$lib", $file or die "cannot run the example: $!";
my $actual = do { local $/ = undef; <$run> };
close $run or diag("the example ended with status $?");
is( $actual, $expected, 'the example prints the output of the page' );

# Given the page, when the function table is read, then each function of the library is in it.
my $header = File::Spec->catfile( $Bin, File::Spec->updir, File::Spec->updir, 'capi', 'include', 'ricemath_circuits.h' );
if ( !-d File::Spec->catdir( $Bin, File::Spec->updir, File::Spec->updir, 'capi' ) ) {
    note('C header table coverage needs the repository capi folder; the example ran above');
    done_testing;
    exit 0;
}
open my $h, '<', $header or die "cannot read $header: $!";
my @symbols = map { /\Aint32_t rm_circuits_(\w+)\(/ ? $1 : () } <$h>;
# The forms of this language come with its own task: leave out the new _f32, _ratio and _i64 names.
{
    my %all = map { $_ => 1 } @symbols;
    @symbols = grep { !( /\A(\w+)_(?:f32|ratio|i64)\z/ && $all{$1} ) } @symbols;
}
close $h or die "cannot close $header: $!";
for my $name (@symbols) {
    ok( index( $text, "| `$name` |" ) >= 0, "the page lists $name" );
}

done_testing;
