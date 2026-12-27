#!/usr/bin/env bash
# Kotlin package: generated files, build, tests and the example of the page.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v kotlinc >/dev/null 2>&1 || { echo "SKIPPED: Kotlin: kotlinc is not installed, nothing was tested"; exit 0; }
for tool in javac java python3; do
    command -v "$tool" >/dev/null 2>&1 || { echo "Kotlin: $tool is not installed" >&2; exit 1; }
done
KOTLIN_LIB="$(dirname "$(readlink -f "$(command -v kotlinc)")")/../lib"
STDLIB="$KOTLIN_LIB/kotlin-stdlib.jar"
[ -f "$STDLIB" ] || { echo "Kotlin: kotlin-stdlib.jar is not in $KOTLIN_LIB" >&2; exit 1; }
echo "== Kotlin: generated files"
python3 -I tools/gen_kotlin.py --check
echo "== Kotlin: C library"
cargo build --release --offline --locked -p ricemath-circuits-capi
LIB="$PWD/target/release/libricemath_circuits_capi.so"
[ -f "$LIB" ] || { echo "Kotlin: $LIB was not built" >&2; exit 1; }
OUT=target/kotlin
rm -rf "$OUT"
mkdir -p "$OUT/java" "$OUT/classes" "$OUT/test" "$OUT/example"
echo "== Kotlin: compile"
javac --release 22 -d "$OUT/java" $(find java/src/main -name '*.java')
kotlinc -Werror -jvm-target 22 -cp "$OUT/java" -d "$OUT/classes" kotlin/src/main/kotlin
kotlinc -Werror -jvm-target 22 -cp "$OUT/java:$OUT/classes" -d "$OUT/test" kotlin/src/test/kotlin
CP="$OUT/java:$OUT/classes:$OUT/test:$STDLIB"
run() {
    java --enable-native-access=ALL-UNNAMED -Dricemath.circuits.lib="$LIB" -cp "$1" "${@:2}"
}
for name in coverage replay errors page; do
    echo "== Kotlin: test $name"
    run "$CP" TestMainKt "$name"
done
echo "== Kotlin: example of the page"
awk '/^```kotlin$/{on=1; next} /^```$/{on=0} on' kotlin/README.md > "$OUT/example/Example.kt"
awk '/^Output:$/{seen=1} seen && /^```text$/{on=1; next} on && /^```$/{exit} on' kotlin/README.md > "$OUT/example/expected.txt"
[ -s "$OUT/example/Example.kt" ] && [ -s "$OUT/example/expected.txt" ] || { echo "Kotlin: the page has no example" >&2; exit 1; }
kotlinc -Werror -jvm-target 22 -cp "$OUT/java:$OUT/classes" -d "$OUT/example" "$OUT/example/Example.kt"
run "$CP:$OUT/example" ExampleKt > "$OUT/example/actual.txt"
diff "$OUT/example/expected.txt" "$OUT/example/actual.txt" || { echo "Kotlin: the output of the example differs from the page" >&2; exit 1; }
echo "Kotlin: ok"
