use 5.020;
use strict;
use warnings;
use ExtUtils::MakeMaker;
use JSON::PP qw(decode_json);

open my $meta_in, '<', 'META.json' or die "cannot read META.json: $!";
my $meta = decode_json( do { local $/ = undef; <$meta_in> } );
close $meta_in or die "cannot close META.json: $!";
my %runtime = %{ $meta->{prereqs}{runtime}{requires} };
delete $runtime{perl};
WriteMakefile(
    NAME             => 'Math::RiceMath::Circuits',
    VERSION_FROM     => 'lib/Math/RiceMath/Circuits.pm',
    ABSTRACT_FROM    => 'lib/Math/RiceMath/Circuits.pm',
    AUTHOR           => 'Kevin J. Rice <info@ricemath.com>',
    MIN_PERL_VERSION => '5.020',
    PREREQ_PM        => \%runtime,
    CONFIGURE_REQUIRES => { 'ExtUtils::MakeMaker' => '6.64', 'JSON::PP' => 0 },
    TEST_REQUIRES    => $meta->{prereqs}{test}{requires},
    LICENSE          => 'mit',
    META_ADD         => { license => [qw(mit apache_2_0)] },
    META_MERGE       => {
        'meta-spec' => { version => 2 },
        resources => $meta->{resources},
        provides => $meta->{provides},
    },
);
