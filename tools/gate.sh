#!/bin/sh
# All checks are offline. Run from any directory.
set -eu
step() { printf '\n== %s\n' "$1"; }
for tool in gprbuild gnatmake; do
    command -v "$tool" >/dev/null 2>&1 || { echo "gate: required tool is not installed: $tool" >&2; exit 1; }
done
cd "$(dirname "$0")/.."
# A review names the base commit of the change: the steps of the languages that the change does not
# touch are left out first. When a step of this shorter gate fails, the whole gate decides.
if [ "$#" -eq 0 ] && [ -n "${SKYBUILD_REVIEW_BASE:-}" ]; then
  mkdir -p target
  if python3 -I tools/gate_scope.py target/gate-scoped.sh; then
    SCOPED=$(cat target/gate-scoped.sh)
    if env -u SKYBUILD_REVIEW_BASE sh -c "$SCOPED" "$PWD/tools/gate.sh"; then exit 0; fi
    printf '\n== A step of the shorter gate failed: the whole gate runs now\n'
  fi
  unset SKYBUILD_REVIEW_BASE
fi
export CARGO_NET_OFFLINE=true
export RUSTUP_AUTO_INSTALL=0
export RICEMATH_REPO_TESTS=1
PATH="$HOME/.local/rlang/bin:$HOME/.cargo/bin:$HOME/.local/bin:$HOME/perl5/bin:$PATH"
export PATH
step "Made files: checks of sources, notices, generators and pages"
python3 -I tools/parts.py --write
python3 -I tools/parts.py --check
python3 -I tools/check_core_snapshot.py
python3 -I tools/check_core_snapshot.py --self-test
python3 -I tools/check_spec_functions.py
python3 -I tools/check_exact_numbers.py
python3 -I tools/check_release_files.py
python3 -I tools/third_party_notices.py --check
python3 -I tools/check_package_notices.py
python3 -I tools/bibliography.py --check
python3 -I tools/gen_capi.py --check
python3 -I tools/gen_matlab.py --check
python3 -I tools/gen_go_tables.py --check
python3 -I tools/check_pages.py --self-test
python3 -I tools/check_pages.py
step "Go: gofmt, go vet, golangci-lint, go test -race"
for tool in go gofmt golangci-lint; do
    command -v "$tool" >/dev/null 2>&1 || { echo "gate stopped: the tool $tool is not installed" >&2; exit 1; }
done
UNFORMATTED=$(gofmt -l go)
if [ -n "$UNFORMATTED" ]; then
    echo "gofmt: not formatted: $UNFORMATTED" >&2
    exit 1
fi
(cd go && go vet ./... && golangci-lint run --config .golangci.yml ./... && go test -race -count=1 ./...)
step "Made files: WebAssembly, Excel and Fortran generators"
python3 -I tools/gen_wasm.py --check
python3 -I tools/gen_excel.py --check
python3 -I tools/gen_fortran.py --check
step "crate package: file list and size"
python3 -I - <<'EOF'
"""crates.io package: only the crate files, the required files, and a small archive."""
import os
import subprocess
import sys
import tarfile
import tempfile

ALLOWED = {"Cargo.toml", "Cargo.toml.orig", "Cargo.lock", ".cargo_vcs_info.json", "README.md",
           "LICENSE-MIT", "LICENSE-APACHE", "NOTICE", "PROVENANCE.md", "CHANGELOG.md",
           "CITATION.cff"}
REQUIRED = ("Cargo.toml", "README.md", "LICENSE-MIT", "LICENSE-APACHE", "src/lib.rs")
LIMIT = 5000000
try:
    run = subprocess.run(["cargo", "package", "--list", "--allow-dirty", "--offline"],
                         capture_output=True, text=True)
except OSError as error:
    sys.exit(f"crates.io package: cargo package --list failed: {error}")
if run.returncode != 0:
    sys.exit("crates.io package: cargo package --list failed:\n" + run.stderr)
paths = [line.strip() for line in run.stdout.splitlines() if line.strip()]
bad = [p for p in paths if p not in ALLOWED and not p.startswith(("src/", "tests/", "examples/"))]
if bad:
    sys.exit("crates.io package: path not allowed in the package: " + ", ".join(bad))
missing = [p for p in REQUIRED if p not in paths]
if missing:
    sys.exit("crates.io package: required file not in the package: " + ", ".join(missing))
handle, archive = tempfile.mkstemp(suffix=".tar.gz")
os.close(handle)
try:
    with tarfile.open(archive, "w:gz") as tar:
        for p in paths:
            source = "Cargo.toml" if p == "Cargo.toml.orig" else p
            if os.path.isfile(source):
                tar.add(source, arcname=p)
    size = os.path.getsize(archive)
finally:
    os.remove(archive)
if size > LIMIT:
    sys.exit(f"crates.io package: archive is {size} bytes, more than {LIMIT}")
print(f"crates.io package: {len(paths)} files, {size} bytes")
EOF
step "crate package: unpack it in a new folder and run its tests with no python3, node or git"
python3 -I - <<'EOF'
"""Tests the package as a user gets it: cargo test in the unpacked .crate with a thin PATH."""
import glob
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile

PATCH = ["--config", 'patch.crates-io.ricemath-core.path="vendor/generated/num-core"']
repo = os.getcwd()
for old in glob.glob(os.path.join("target", "package", "ricemath-circuits-*.crate")):
    os.remove(old)
run = subprocess.run(["cargo", "package", "--no-verify", "--allow-dirty", "--offline"] + PATCH,
                     capture_output=True, text=True)
if run.returncode != 0:
    sys.exit("package test: cargo package failed:\n" + run.stderr)
crates = glob.glob(os.path.join("target", "package", "ricemath-circuits-*.crate"))
if len(crates) != 1:
    sys.exit("package test: expected exactly one .crate file, found %d" % len(crates))
work = tempfile.mkdtemp(prefix="package-test-")
try:
    with tarfile.open(crates[0], "r:gz") as tar:
        tar.extractall(work, filter="data")
    unpacked = glob.glob(os.path.join(work, "ricemath-circuits-*"))
    if len(unpacked) != 1:
        sys.exit("package test: the .crate file has no single package folder")
    unpacked = unpacked[0]
    os.makedirs(os.path.join(unpacked, "vendor", "generated"))
    shutil.copytree(os.path.join(repo, "vendor", "generated", "num-core"),
                    os.path.join(unpacked, "vendor", "generated", "num-core"))
    thin = os.path.join(work, "thin-path")
    os.mkdir(thin)
    for tool in ("cargo", "rustc", "cc", "gcc", "ld", "as", "ar"):
        found = shutil.which(tool)
        if found:
            os.symlink(found, os.path.join(thin, tool))
    for tool in ("python3", "node", "git"):
        path = os.path.join(thin, tool)
        with open(path, "w", encoding="utf-8") as script:
            script.write("#!/bin/sh\necho 'package test: %s is not available here' >&2\nexit 127\n" % tool)
        os.chmod(path, 0o755)
    env = dict(os.environ, PATH=thin, CARGO_TARGET_DIR=os.path.join(repo, "target", "package-test"))
    test = subprocess.run(["cargo", "test", "--offline", "-j", "2"] + PATCH, cwd=unpacked, env=env,
                          capture_output=True, text=True)
    if test.returncode != 0:
        sys.stdout.write(test.stdout)
        sys.stderr.write(test.stderr)
        sys.exit("package test: cargo test failed in the unpacked package")
    total = sum(int(n) for n in re.findall(r"test result: ok\. (\d+) passed", test.stdout))
    print("package test: %d tests passed in the unpacked package" % total)
    if total == 0:
        sys.exit("package test: no test ran in the unpacked package")
finally:
    shutil.rmtree(work, ignore_errors=True)
EOF
step "lint standard v1: tables, exceptions, ruff"
python3 -I tools/lint/check_lints.py
command -v ruff >/dev/null 2>&1 || { echo "gate: ruff is not installed; the lint step needs it" >&2; exit 1; }
ruff check --no-cache --config tools/lint/ruff-baseline.toml tools tests
nice -n 10 cargo fmt --all --check
step "cargo clippy: all targets, warnings are errors"
nice -n 10 cargo clippy --workspace --offline --locked -j 2 --all-targets -- -D warnings
step "cargo test: workspace"
nice -n 10 cargo test --workspace --offline --locked -j 2
step "no_std: the library builds without the standard library"
if ! rustup target list --installed | grep -qx thumbv7em-none-eabihf; then
    echo "gate: missing Rust target: thumbv7em-none-eabihf" >&2
    exit 1
fi
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits --target thumbv7em-none-eabihf
step "ARM64: the tests of the library under the emulator"
if [ "${RICEMATH_ARM64:-}" = 1 ]; then
    for tool in qemu-aarch64 aarch64-linux-gnu-gcc; do
        command -v "$tool" >/dev/null 2>&1 || { echo "gate: missing tool: $tool" >&2; exit 1; }
    done
    if ! rustup target list --installed | grep -qx aarch64-unknown-linux-gnu; then
        echo "gate: missing Rust target: aarch64-unknown-linux-gnu" >&2
        exit 1
    fi
    CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc \
    CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_RUNNER="qemu-aarch64 -L /usr/aarch64-linux-gnu" \
        nice -n 10 cargo test --offline --locked -j 2 -p ricemath-circuits --target aarch64-unknown-linux-gnu
else
    echo "ARM64 tests: not run here, they run in the release gate"
fi
step "cargo doc: no warnings"
RUSTDOCFLAGS="-D warnings" nice -n 10 cargo doc --workspace --offline --locked -j 2 --no-deps
step "Ada: build with all warnings as errors, then the replay program, coverage and page tests"
(cd ada && nice -n 10 gprbuild -q -P ricemath_circuits.gpr)
(cd ada/tests && nice -n 10 gprbuild -q -P circuits_checks.gpr)
ada/tests/obj/circuits_checks
nice -n 10 cargo test --offline --locked -j 2 --test ada_port_replay --test ada_port_page
step "C library: smoke test and the example of docs/c-api.md"
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits-capi
nice -n 10 cargo test --offline --locked -j 2 -p ricemath-circuits-capi --test soname
CAPI_TMP=$(mktemp -d)
trap 'rm -rf "$CAPI_TMP"' EXIT
CAPI_LIB=target/debug/libricemath_circuits_capi.a
cc -std=c99 -Wall -Wextra -Werror -pedantic -o "$CAPI_TMP/smoke" capi/tests/smoke.c "$CAPI_LIB" -lm -lpthread -ldl
"$CAPI_TMP/smoke"
python3 -I - "$CAPI_TMP" <<'EOF'
"""Writes the C example and its expected output from docs/c-api.md."""
import re
import sys

text = open("docs/c-api.md", encoding="utf-8").read()
tail = text.split("## Example", 1)[1]
code = re.search(r"```c\n(.*?)```", tail, re.S).group(1)
expected = re.search(r"```text\n(.*?)```", tail, re.S).group(1)
open(sys.argv[1] + "/example.c", "w", encoding="utf-8").write(code)
open(sys.argv[1] + "/expected.txt", "w", encoding="utf-8").write(expected)
EOF
cc -std=c99 -Wall -Wextra -Werror -pedantic -Icapi/include -o "$CAPI_TMP/example" "$CAPI_TMP/example.c" "$CAPI_LIB" -lm -lpthread -ldl
"$CAPI_TMP/example" > "$CAPI_TMP/actual.txt"
diff "$CAPI_TMP/expected.txt" "$CAPI_TMP/actual.txt"
step "MATLAB: generate, build the MEX gateway, run the tests under Octave"
sh tools/build_matlab.sh "$CAPI_LIB"
step "XLL: build the Excel add-in for x86_64-pc-windows-gnu and check the exports"
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits-xll --target x86_64-pc-windows-gnu
XLL_DLL=target/x86_64-pc-windows-gnu/debug/ricemath_circuits_xll.dll
for symbol in xlAutoOpen xlAutoClose xlAutoFree12 xll_led_resistor xll_last_error; do
    grep -aq "$symbol" "$XLL_DLL" || { echo "Excel add-in: export $symbol missing"; exit 1; }
done
step "WebAssembly: node and the wasm target must be installed; bits of the native calls"
command -v node >/dev/null 2>&1 || { echo "gate: missing tool: node" >&2; exit 1; }
rustup target list --installed | grep -qx wasm32-unknown-unknown || { echo "gate: missing Rust target: wasm32-unknown-unknown" >&2; exit 1; }
nice -n 10 cargo test --offline --locked -j 2 -p ricemath-circuits --test wasm_bits
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits-wasm --target wasm32-unknown-unknown --release
cp target/wasm32-unknown-unknown/release/ricemath_circuits_wasm.wasm wasm/js/ricemath_circuits.wasm
tsc -p wasm/js
node wasm/js/test/replay.mjs
step "Excel: strict TypeScript, eslint, fixtures under Node"
tsc -p excel
ESLINT=""
if command -v eslint >/dev/null 2>&1; then
  ESLINT="eslint"
elif [ -x excel/node_modules/.bin/eslint ]; then
  ESLINT="$PWD/excel/node_modules/.bin/eslint"
elif [ -f "${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}/node_modules/eslint/bin/eslint.js" ]; then
  ESLINT="node ${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}/node_modules/eslint/bin/eslint.js"
elif [ -f /usr/share/nodejs/eslint/bin/eslint.js ]; then
  ESLINT="node /usr/share/nodejs/eslint/bin/eslint.js"
fi
if [ -z "$ESLINT" ]; then
  echo "gate: eslint is not installed; the Excel add-in step needs it" >&2
  exit 1
fi
(cd excel && $ESLINT test/replay.mjs)
node excel/test/replay.mjs
step "COBOL: copybooks, fixture replay, API tests"
if ! command -v cobc >/dev/null 2>&1; then
    echo "cobc (GnuCOBOL 3 or later) is required and is not installed" >&2
    exit 1
fi
case "$(cobc --version | head -n 1)" in
    *" 3."*|*" 4."*|*" 5."*) ;;
    *) echo "cobc must be GnuCOBOL 3 or later" >&2; exit 1 ;;
esac
python3 -I tools/gen_cobol.py --check
# cobc output includes gmp.h; use the system C compiler, which finds it (a
# toolchain earlier in PATH can lack the system include folders).
if [ -z "${COB_CC:-}" ] && [ -x /usr/bin/gcc ]; then
    export COB_CC=/usr/bin/gcc
fi
for COBOL_TEST in REPLAY API; do
    cobc -x -free -fstatic-call -I cobol/copy -o "$CAPI_TMP/cobol_$COBOL_TEST" "cobol/tests/$COBOL_TEST.cob" "$CAPI_LIB" -lm -lpthread -ldl
    "$CAPI_TMP/cobol_$COBOL_TEST"
done
step "Python: generated files, ruff, mypy, tests"
python3 -I tools/gen_python.py --check
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits-capi
if command -v ruff >/dev/null 2>&1; then ruff check python; fi
command -v mypy >/dev/null 2>&1 || { echo "gate: mypy is not installed; install it and run again" >&2; exit 1; }
mypy --strict python/pyrmathcircuits
RICEMATH_CIRCUITS_LIB="$PWD/target/debug/libricemath_circuits_capi.so" python3 -I -m unittest discover -s python/tests
step "Java: generated files, javac, tests, javadoc"
python3 -I java/gen/gen_java.py --check
for tool in javac java javadoc; do
    command -v "$tool" >/dev/null 2>&1 || { echo "gate: $tool is not installed (a JDK of version 22 or newer is required); install it and run again" >&2; exit 1; }
done
JAVA_CLASSES="$CAPI_TMP/java-classes"
mkdir -p "$JAVA_CLASSES" "$CAPI_TMP/java-doc"
javac -Xlint:all -Werror --release 22 -d "$JAVA_CLASSES" $(find java/src -name '*.java')
JAVA_LIB="$PWD/target/debug/libricemath_circuits_capi.so"
for test in CoverageTest ReplayTest ErrorTest ThreadTest ExampleTest; do
    java --enable-native-access=ALL-UNNAMED -Dricemath.circuits.lib="$JAVA_LIB" -cp "$JAVA_CLASSES" "com.ricemath.circuits.$test"
done
env -u RICEMATH_CIRCUITS_LIB java --enable-native-access=ALL-UNNAMED -cp "$JAVA_CLASSES" com.ricemath.circuits.LoaderTest
javadoc -quiet -Xdoclint:all --release 22 -d "$CAPI_TMP/java-doc" $(find java/src/main -name '*.java') > "$CAPI_TMP/javadoc.txt" 2>&1 || { cat "$CAPI_TMP/javadoc.txt"; exit 1; }
if grep -qi "warning" "$CAPI_TMP/javadoc.txt"; then cat "$CAPI_TMP/javadoc.txt"; echo "javadoc: warnings found" >&2; exit 1; fi
step "R: generated files, install, testthat"
python3 -I tools/gen_r.py --check
for tool in R Rscript; do
  command -v "$tool" >/dev/null 2>&1 || { echo "R package: $tool not found (looked in \$HOME/.local/rlang/bin and PATH)"; exit 1; }
done
Rscript -e 'if (!requireNamespace("testthat", quietly = TRUE)) quit(status = 1)' || { echo "R package: testthat is not installed"; exit 1; }
R_LIB_TMP=$(mktemp -d)
trap 'rm -rf "$CAPI_TMP" "$R_LIB_TMP" r/src/*.o r/src/*.so' EXIT
R CMD INSTALL --no-docs --library="$R_LIB_TMP" r
R_LIBS="$R_LIB_TMP" Rscript -e 'library(testthat); library(ricemathcircuits); res <- as.data.frame(test_dir("r/tests/testthat", package = "ricemathcircuits", load_package = "installed", reporter = "summary", stop_on_failure = FALSE)); if (any(res$failed > 0 | res$error)) quit(status = 1)'
step "C#: generated files, build, format, tests"
python3 -I tools/gen_csharp.py --check
if ! command -v dotnet >/dev/null 2>&1; then
    echo "dotnet is not installed: the C# steps of the gate cannot run. Install the .NET SDK 10; this gate does not skip them." >&2
    exit 1
fi
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
dotnet restore csharp/tests/RiceMath.Circuits.Tests.csproj --configfile csharp/nuget.config
dotnet build csharp/tests/RiceMath.Circuits.Tests.csproj --no-restore -nologo
dotnet format csharp/src/RiceMath.Circuits.csproj --verify-no-changes --no-restore
dotnet format csharp/tests/RiceMath.Circuits.Tests.csproj --verify-no-changes --no-restore
RICEMATH_CIRCUITS_LIB="$PWD/target/debug/libricemath_circuits_capi.so" dotnet run --no-build --project csharp/tests/RiceMath.Circuits.Tests.csproj
step "Fortran: gfortran, fpm, fixtures"
for tool in gfortran fpm; do
  command -v "$tool" >/dev/null 2>&1 || { echo "gate: $tool is required (PATH or HOME/.local/rlang/bin)" >&2; exit 1; }
done
FORTRAN_LIB="$CAPI_TMP/fortran-lib"
mkdir -p "$FORTRAN_LIB"
cp "$CAPI_LIB" "$FORTRAN_LIB/"
(cd fortran && nice -n 10 fpm test --link-flag "-L$FORTRAN_LIB")
step "Perl: generated files, perl -c, perlcritic, podchecker, prove"
python3 -I tools/gen_perl.py --check
for tool in perl perlcritic podchecker prove; do
  command -v "$tool" >/dev/null 2>&1 || { echo "gate: $tool is required for the Perl package and is not installed (PATH or HOME/perl5/bin)" >&2; exit 1; }
done
if [ -d "$HOME/perl5/lib/perl5" ]; then
  PERL5LIB="$HOME/perl5/lib/perl5:$(perl -MConfig -e 'print "$ENV{HOME}/perl5/lib/perl5/$Config::Config{archname}"')${PERL5LIB:+:$PERL5LIB}"
  export PERL5LIB
fi
perl -MFFI::Platypus -e1 2>/dev/null || { echo "gate: the Perl module FFI::Platypus is required and is not installed" >&2; exit 1; }
for PERL_FILE in $(find perl/lib perl/t -name '*.pm' -o -name '*.t'); do
  perl -Iperl/lib -c "$PERL_FILE" 2>&1 | grep -qx "$PERL_FILE syntax OK" || { echo "perl -c failed: $PERL_FILE" >&2; exit 1; }
done
perlcritic --profile perl/.perlcriticrc perl/lib
perlcritic --profile perl/.perlcriticrc --exclude RequireExplicitPackage --exclude RequireEndWithOne perl/t
podchecker $(find perl/lib -name '*.pm') 2>&1 | grep -v "does not contain any pod commands" | grep -v "pod syntax OK" && { echo "podchecker found a problem" >&2; exit 1; }
RICEMATH_CIRCUITS_LIB="$PWD/target/debug/libricemath_circuits_capi.so" prove -I perl/lib perl/t
step "Made files: validation report"
nice -n 10 python3 -I tools/validation_report.py --check
step "Kotlin: package tests"
if [ -f kotlin/gate.sh ]; then bash kotlin/gate.sh; else echo "Kotlin: no kotlin/gate.sh, the package is in preparation"; fi
step "PHP: package tests"
if [ -f php/gate.sh ]; then bash php/gate.sh; else echo "PHP: no php/gate.sh, the package is in preparation"; fi
step "Swift: package tests"
if [ -f swift/gate.sh ]; then bash swift/gate.sh; else echo "Swift: no swift/gate.sh, the package is in preparation"; fi
step "Visual Basic: package tests"
if [ -f vb/gate.sh ]; then bash vb/gate.sh; else echo "Visual Basic: no vb/gate.sh, the package is in preparation"; fi
# A step of a task is a file of its own: tools/gate.d/NN-WRITER.sh, in the order of the numbers. It runs in a shell of its own.
for part in tools/gate.d/[0-9][0-9]-*.sh; do
    [ -f "$part" ] || continue
    (. "./$part")
done
python3 -I tools/check_pages.py --self-test
python3 -I tools/check_pages.py
printf '\nGATE GREEN\n'
