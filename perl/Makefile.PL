use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME         => 'Math::RiceMath::Circuits',
    VERSION_FROM => 'lib/Math/RiceMath/Circuits.pm',
    ABSTRACT     => 'Electronic circuit functions from the ricemath-circuits library',
    AUTHOR       => 'Kevin J. Rice',
    LICENSE      => 'open_source',
    PREREQ_PM    => { 'FFI::Platypus' => '2.00' },
    TEST_REQUIRES => { 'Test::More' => '0.98' },
    test         => { TESTS => 't/*.t' },
);
