use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
use File::Spec;
use JSON::PP qw(decode_json);
use version ();
use Math::RiceMath::Circuits ();

# Given a source or unpacked archive, when metadata is read, then it describes this package and optional loader.
my $file = File::Spec->catfile( $Bin, File::Spec->updir, 'META.json' );
open my $in, '<', $file or die "cannot read $file: $!";
my $meta = decode_json( do { local $/ = undef; <$in> } );
close $in or die "cannot close $file: $!";
is( $meta->{name}, 'Math-RiceMath-Circuits', 'distribution name' );
is( version->parse( $meta->{version} )->normal, version->parse($Math::RiceMath::Circuits::VERSION)->normal,
    'metadata agrees with module version' );
is_deeply( $meta->{author}, ['Kevin J. Rice <info@ricemath.com>'], 'author and contact' );
is_deeply( [ sort @{ $meta->{license} } ], [qw(apache_2_0 mit)], 'both licenses, once each' );
is( $meta->{'meta-spec'}{version}, 2, 'metadata spec 2' );
is( $meta->{resources}{homepage}, 'https://ricemath.com', 'home page' );
is( $meta->{resources}{repository}{web}, 'https://github.com/ricemath/ricemath-circuits', 'repository' );
is( $meta->{resources}{bugtracker}{web}, 'https://github.com/ricemath/ricemath-circuits/issues', 'issues' );
my $requires = $meta->{prereqs}{runtime}{requires};
is( $requires->{perl}, '5.020', 'minimum Perl' );
is( $requires->{'FFI::Platypus'}, '2.00', 'FFI version' );
ok( exists $requires->{'FFI::CheckLib'}, 'library search dependency' );
ok( !exists $requires->{'Alien::RiceMath'}, 'Alien is not a hard dependency' );

done_testing;
