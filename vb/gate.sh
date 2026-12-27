#!/usr/bin/env bash
# Gate of the Visual Basic package: build with warnings as errors, tests and the example of the page.
set -euo pipefail
command -v dotnet >/dev/null 2>&1 || { echo "SKIPPED: Visual Basic: dotnet is not installed, nothing was tested"; exit 0; }
cd "${BASH_SOURCE[0]%/*}/.."

export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1

echo "== Visual Basic: C library"
nice -n 10 cargo build --release --offline --locked -j 2 -p ricemath-circuits-capi
VB_LIB="$PWD/target/release/libricemath_circuits_capi.so"
[ -f "$VB_LIB" ] || { echo "vb gate: $VB_LIB was not built" >&2; exit 1; }

# The replay data is tests/data/*.tsv (committed; the C# step reads the same files and writes none).
[ -d tests/data ] || { echo "vb gate: tests/data is missing" >&2; exit 1; }
mkdir -p target/vb/nosrc

echo "== Visual Basic: restore and build"
for project in vb/example/Example.vbproj vb/tests/RiceMath.Circuits.Vb.Tests.vbproj; do
    dotnet restore "$project" -p:RestoreSources="$PWD/target/vb/nosrc" --configfile csharp/nuget.config
    dotnet build "$project" -c Release --no-restore -warnaserror -nologo
done

echo "== Visual Basic: tests"
export RICEMATH_CIRCUITS_LIB="$VB_LIB"
dotnet run -c Release --no-build --project vb/tests/RiceMath.Circuits.Vb.Tests.vbproj

echo "== Visual Basic: example of the page"
python3 -I - <<'PY'
import pathlib
import re
import sys

page = pathlib.Path("vb/README.md").read_text(encoding="utf-8")
found = re.search(r"## Example\n\n```vb\n(.*?)```\n\nOutput:\n\n```text\n(.*?)```", page, re.S)
if not found:
    sys.exit("vb gate: the page has no example with its output")
pathlib.Path("target/vb/example-page.vb").write_text(found.group(1), encoding="utf-8")
pathlib.Path("target/vb/example-want.txt").write_text(found.group(2), encoding="utf-8")
program = pathlib.Path("vb/example/Program.vb").read_text(encoding="utf-8")
if program != found.group(1):
    sys.exit("vb gate: vb/example/Program.vb differs from the example of the page")
PY
dotnet run -c Release --no-build --project vb/example/Example.vbproj > target/vb/example-got.txt
diff target/vb/example-want.txt target/vb/example-got.txt || { echo "vb gate: the example output differs from the page" >&2; exit 1; }
echo "Visual Basic package: ok"
