step "Basics: files, versions, workflows, links, words, package"
python3 -I tools/check_basics.py --self-test
python3 -I tools/check_basics.py
step "Parts list and pkg-config file of the C library"
BASICS_TMP=$(mktemp -d)
python3 -I tools/make_sbom.py ricemath-circuits-capi "$BASICS_TMP/capi.cdx.json"
test -s "$BASICS_TMP/capi.cdx.json"
mkdir -p "$BASICS_TMP/pkg/include" "$BASICS_TMP/pkg/lib"
cp capi/include/ricemath_circuits.h "$BASICS_TMP/pkg/include/"
cp target/debug/libricemath_circuits_capi.so "$BASICS_TMP/pkg/lib/"
python3 -I tools/c_pkg_config.py "$BASICS_TMP/pkg" ricemath_circuits_capi
# shellcheck disable=SC2046
PKG_CONFIG_PATH="$BASICS_TMP/pkg/lib/pkgconfig" cc -std=c99 -Wall -Wextra -Werror -pedantic \
    $(PKG_CONFIG_PATH="$BASICS_TMP/pkg/lib/pkgconfig" pkg-config --cflags ricemath_circuits_capi) \
    -o "$BASICS_TMP/example_pc" "$CAPI_TMP/example.c" \
    $(PKG_CONFIG_PATH="$BASICS_TMP/pkg/lib/pkgconfig" pkg-config --libs ricemath_circuits_capi)
LD_LIBRARY_PATH="$BASICS_TMP/pkg/lib" "$BASICS_TMP/example_pc" > "$BASICS_TMP/actual.txt"
diff "$CAPI_TMP/expected.txt" "$BASICS_TMP/actual.txt"
rm -rf "$BASICS_TMP"
