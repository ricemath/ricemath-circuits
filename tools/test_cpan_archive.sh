#!/bin/bash
# Build and test the CPAN archive with no repository files beside the unpacked distribution.
set -eu
repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo"
python3 -I tools/gen_perl.py
library=${RICEMATH_CIRCUITS_LIB:-$repo/target/debug/libricemath_circuits_capi.so}
[ -f "$library" ] || { echo "CPAN archive test needs RICEMATH_CIRCUITS_LIB or the debug C library" >&2; exit 1; }
case "$library" in /*) ;; *) library="$repo/$library" ;; esac
cpan_tmp=$(mktemp -d)
trap 'cd "$repo"; perl -MFile::Path=remove_tree -e '\''remove_tree($ARGV[0])'\'' "$cpan_tmp"' EXIT
cp -R perl "$cpan_tmp/build"
cd "$cpan_tmp/build"
perl Makefile.PL
make distcheck
perl -MExtUtils::Manifest=fullcheck -e 'my ($missing, $extra) = fullcheck(); exit(@{$missing} || @{$extra} ? 1 : 0)'
make dist
mkdir "$cpan_tmp/unpacked"
tar -xzf Math-RiceMath-Circuits-*.tar.gz -C "$cpan_tmp/unpacked"
cd "$cpan_tmp"/unpacked/Math-RiceMath-Circuits-*
perl Makefile.PL
RICEMATH_CIRCUITS_LIB="$library" make test
printf '\nCPAN ARCHIVE GREEN\n'
