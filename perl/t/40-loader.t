use strict;
use warnings;
use Test::More;
use File::Temp qw(tempfile tempdir);
use File::Path qw(make_path);
use File::Spec;
use Math::RiceMath::Circuits ();

my ( $handle, $library ) = tempfile();
close $handle or die "cannot close library placeholder: $!";

# Given all discovery methods, when an explicit library is set, then it wins.
{
    local $ENV{RICEMATH_CIRCUITS_LIB} = $library;
    local *Math::RiceMath::Circuits::_alien_library = sub { die 'Alien must not run'; };
    is( Math::RiceMath::Circuits::_library_path(), $library, 'the environment path wins' );
}

# Given no explicit path, when Alien supplies the library, then system search is not used.
{
    local $ENV{RICEMATH_CIRCUITS_LIB} = q{};
    local *Math::RiceMath::Circuits::_alien_library = sub { return $library; };
    local *FFI::CheckLib::find_lib = sub { die 'system search must not run'; };
    is( Math::RiceMath::Circuits::_library_path(), $library, 'optional Alien comes before system search' );
}

# Given no Alien, when the system has a library, then repository search is not used.
{
    local $ENV{RICEMATH_CIRCUITS_LIB};
    local *Math::RiceMath::Circuits::_alien_library = sub { return; };
    local *FFI::CheckLib::find_lib = sub { return $library; };
    local *Math::RiceMath::Circuits::_repository_library = sub { die 'repository search must not run'; };
    is( Math::RiceMath::Circuits::_library_path(), $library, 'system comes before repository' );
}

# Given no external library, when the repository supplies one, then it is the fallback.
{
    local $ENV{RICEMATH_CIRCUITS_LIB};
    local *Math::RiceMath::Circuits::_alien_library = sub { return; };
    local *FFI::CheckLib::find_lib = sub { return; };
    local *Math::RiceMath::Circuits::_repository_library = sub { return $library; };
    is( Math::RiceMath::Circuits::_library_path(), $library, 'repository fallback' );
}

# Given no library, when discovery runs, then one actionable error names installation and the variable.
{
    local $ENV{RICEMATH_CIRCUITS_LIB};
    local *Math::RiceMath::Circuits::_alien_library = sub { return; };
    local *FFI::CheckLib::find_lib = sub { return; };
    local *Math::RiceMath::Circuits::_repository_library = sub { return; };
    my $ok = eval { Math::RiceMath::Circuits::_platypus(); 1 };
    ok( !$ok, 'a missing library fails' );
    isa_ok( $@, 'Math::RiceMath::Circuits::Error' );
    like( "$@", qr/ricemath-circuits.*Alien::RiceMath.*RICEMATH_CIRCUITS_LIB/s, 'one actionable error' );
}

# Given a stale explicit path, when loading starts, then it gives the same useful error.
{
    local $ENV{RICEMATH_CIRCUITS_LIB} = File::Spec->catfile( tempdir( CLEANUP => 1 ), 'missing' );
    my $ok = eval { Math::RiceMath::Circuits::_library_path(); 1 };
    ok( !$ok, 'a missing explicit file fails' );
    like( "$@", qr/RICEMATH_CIRCUITS_LIB/, 'invalid path explains the variable' );
}

# Given each platform filename in a checkout, when searched, then the repository loader finds it.
for my $name (qw(libricemath_circuits_capi.so libricemath_circuits_capi.dylib ricemath_circuits_capi.dll)) {
    my $root = tempdir( CLEANUP => 1 );
    make_path( File::Spec->catdir( $root, 'capi' ), File::Spec->catdir( $root, 'target', 'debug' ) );
    for my $file ( File::Spec->catfile( $root, 'Cargo.toml' ), File::Spec->catfile( $root, 'target', 'debug', $name ) ) {
        open my $out, '>', $file or die "cannot write $file: $!";
        close $out or die "cannot close $file: $!";
    }
    is( Math::RiceMath::Circuits::_repository_library($root),
        File::Spec->catfile( $root, 'target', 'debug', $name ), "repository finds $name" );
}

# Given an optional Alien provider, when it returns a shared file, then only the circuits library is used.
{
    my $root = tempdir( CLEANUP => 1 );
    my $alien_library = File::Spec->catfile( $root, 'libricemath_circuits_capi.so' );
    open my $out, '>', $alien_library or die "cannot write $alien_library: $!";
    close $out or die "cannot close $alien_library: $!";
    local $INC{'Alien/RiceMath.pm'} = __FILE__;
    local *Alien::RiceMath::dynamic_libs = sub { return $alien_library; };
    is( Math::RiceMath::Circuits::_alien_library(), $alien_library, 'Alien provides the circuits file' );
}

# Given an unusable optional Alien provider, when it fails, then discovery can continue.
{
    local $INC{'Alien/RiceMath.pm'} = __FILE__;
    local *Alien::RiceMath::dynamic_libs = sub { die 'optional provider failed'; };
    ok( !Math::RiceMath::Circuits::_alien_library(), 'a broken optional provider is ignored' );
}

done_testing;
