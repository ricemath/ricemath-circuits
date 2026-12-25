#!/bin/sh
# Builds the MEX gateway for Octave and runs the tests of matlab/. Run from the repository root, after
# `cargo build -p ricemath-circuits-capi`. Usage: sh tools/build_matlab.sh [library]
set -eu
cd "$(dirname "$0")/.."
LIB=${1:-target/debug/libricemath_circuits_capi.a}
for tool in octave mkoctfile; do
    command -v "$tool" >/dev/null 2>&1 || { echo "build_matlab: $tool is not installed" >&2; exit 1; }
done
python3 -I tools/gen_matlab.py
# -fno-lto: the Octave flags ask for LTO, and gcc then fails on the Rust library ("original not compressed with zstd").
mkoctfile --mex -fno-lto -Wall -Icapi/include -o matlab/ricemath_circuits_mex.mex matlab/src/ricemath_circuits_mex.c "$LIB" -lm -lpthread -ldl
octave --no-gui --norc --eval "try, source('matlab/tests/run_tests.m'), catch e, disp(e.message), exit(1), end"
