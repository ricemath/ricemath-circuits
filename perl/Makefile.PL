use strict;
use warnings;
use ExtUtils::MakeMaker;

WriteMakefile(
    NAME             => 'Math::RiceMath::Circuits',
    VERSION_FROM     => 'lib/Math/RiceMath/Circuits.pm',
    ABSTRACT         => 'Everyday electronics formulas over a C library',
    LICENSE          => 'open_source',
    MIN_PERL_VERSION => '5.014',
    PREREQ_PM        => {
        'FFI::Platypus' => '2.00',
        'FFI::CheckLib' => 0,
        'Scalar::Util'  => 0,
    },
    TEST_REQUIRES => { 'Test::More' => '0.98' },
    test          => { TESTS => 't/*.t' },
);
