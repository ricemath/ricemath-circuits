#!/usr/bin/env bash
# Gate of the Swift package: generated files, build with warnings as errors, XCTest tests, example.
set -euo pipefail
here=${BASH_SOURCE[0]}
case "$here" in */*) here=${here%/*} ;; *) here=. ;; esac
cd "$here/.."

command -v swift >/dev/null 2>&1 || { echo "SKIPPED: Swift: swift is not installed, nothing was tested"; exit 0; }

echo "== Swift package: generated files"
python3 -I tools/gen_swift.py --check

echo "== Swift package: C library"
nice -n 10 cargo build --release --offline --locked -j 2 -p ricemath-circuits-capi
test -f target/release/libricemath_circuits_capi.so || { echo "swift: target/release/libricemath_circuits_capi.so is missing" >&2; exit 1; }
# The replay data is tests/data of the repository (the Java step reads the same files);
# no command writes it, so nothing is made here.
test -d tests/data || { echo "swift: tests/data is missing" >&2; exit 1; }

SCRATCH="$PWD/target/swift"
LIBDIR="$PWD/target/release"
mkdir -p "$SCRATCH"
FLAGS=(--package-path swift --scratch-path "$SCRATCH" -Xswiftc -warnings-as-errors
    -Xlinker -L -Xlinker "$LIBDIR" -Xlinker -rpath -Xlinker "$LIBDIR")

echo "== Swift package: XCTest"
status=0
output=$(swift test "${FLAGS[@]}" 2>&1) || status=$?
printf '%s\n' "$output"
if [ "$status" -ne 0 ]; then
    echo "swift: swift test failed with exit code $status" >&2
    exit 1
fi
if printf '%s\n' "$output" | grep -E -i 'warning:|skipped' >/dev/null; then
    echo "swift: the build or the tests gave a warning or skipped a test" >&2
    exit 1
fi
executed=$(printf '%s\n' "$output" | grep -E -o 'Executed [0-9]+ tests?' | tail -n 1 | grep -E -o '[0-9]+' || true)
if [ -z "$executed" ] || [ "$executed" -eq 0 ]; then
    echo "swift: no XCTest test was executed" >&2
    exit 1
fi
echo "swift: XCTest executed $executed tests"

echo "== Swift package: example of the page"
swift build "${FLAGS[@]}" --product RiceMathCircuitsExample
actual=$("$SCRATCH/debug/RiceMathCircuitsExample")
python3 -I - "$actual" <<'PY'
import pathlib
import sys

page = pathlib.Path("swift/README.md").read_text(encoding="utf-8")
example = pathlib.Path("swift/Sources/RiceMathCircuitsExample/main.swift").read_text(encoding="utf-8")
section = page.partition("\n## Example\n")[2].partition("\n## ")[0]
code = section.partition("```swift\n")[2].partition("\n```")[0]
shown = section.partition("Output:\n\n```text\n")[2].partition("\n```")[0]
if code.strip() != example.strip():
    sys.exit("swift: the example of the page is not the program swift/Sources/RiceMathCircuitsExample/main.swift")
if shown.strip() != sys.argv[1].strip():
    sys.exit("swift: the output of the page differs from the output of the example:\n" + sys.argv[1])
print("swift: the example runs and its output is the output of the page")
PY
echo "swift: ok"
