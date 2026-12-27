#!/usr/bin/env bash
# Gate of the PHP package: generated files, syntax, tests and the example of the page.
set -euo pipefail
command -v php >/dev/null 2>&1 || { echo "SKIPPED: PHP: php is not installed, nothing was tested"; exit 0; }
cd "${BASH_SOURCE[0]%/*}/.."

php -r 'exit(PHP_VERSION_ID >= 80200 ? 0 : 1);' || { echo "php gate: PHP 8.2 or later is required, found $(php -r 'echo PHP_VERSION;')" >&2; exit 1; }
php -r 'exit(extension_loaded("ffi") ? 0 : 1);' || { echo "php gate: the PHP extension ffi is not loaded" >&2; exit 1; }

echo "== PHP package: generated files"
python3 -I tools/gen_php.py --check

echo "== PHP package: C library"
nice -n 10 cargo build --release --offline --locked -j 2 -p ricemath-circuits-capi
PHP_LIB="$PWD/target/release/libricemath_circuits_capi.so"
[ -f "$PHP_LIB" ] || { echo "php gate: $PHP_LIB was not built" >&2; exit 1; }

# The replay data is tests/data/*.tsv (committed; the Java step reads the same files and writes none).
mkdir -p target/php

echo "== PHP package: php -l"
for file in $(find php/src php/tests -name '*.php' | sort); do
    php -l "$file" >/dev/null || { echo "php -l failed: $file" >&2; exit 1; }
done

echo "== PHP package: tests and the example of the page"
export RICEMATH_CIRCUITS_LIB="$PHP_LIB"
for test in coverage replay errors loader page; do
    php -d ffi.enable=1 -d error_reporting=-1 "php/tests/${test}_test.php"
done
echo "PHP package: ok"
