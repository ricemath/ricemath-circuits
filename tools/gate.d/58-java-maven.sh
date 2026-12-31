#!/bin/sh
# Offline jar replay for this platform. Also runs directly from the repository.
set -eu
if [ ! -f java/pom.xml ]; then
    cd "$(dirname "$0")/../.."
fi
python3 -I tools/check_java_version.py
for java_tool in javac java jar; do
    command -v "$java_tool" >/dev/null 2>&1 || { echo "Java jar gate needs $java_tool" >&2; exit 1; }
done
nice -n 10 cargo build -j 2 --offline --locked -p ricemath-circuits-capi
JAVA_JAR_TMP=$(mktemp -d "$PWD/target/java-jar-XXXXXX")
JAVA_JAR_PLATFORM=$(python3 - <<'PY'
import platform
system = {'Linux': 'linux', 'Darwin': 'macos', 'Windows': 'windows'}[platform.system()]
arch = {'AMD64': 'x86_64', 'amd64': 'x86_64', 'x86_64': 'x86_64', 'arm64': 'aarch64', 'aarch64': 'aarch64'}[platform.machine()]
print(system + '-' + arch)
PY
)
case "$JAVA_JAR_PLATFORM" in
    windows-*) JAVA_JAR_NATIVE=ricemath_circuits_capi.dll ;;
    macos-*) JAVA_JAR_NATIVE=libricemath_circuits_capi.dylib ;;
    *) JAVA_JAR_NATIVE=libricemath_circuits_capi.so ;;
esac
mkdir -p "$JAVA_JAR_TMP/main/native/$JAVA_JAR_PLATFORM" "$JAVA_JAR_TMP/main/META-INF" "$JAVA_JAR_TMP/tests" "$JAVA_JAR_TMP/tmp"
# shellcheck disable=SC2046
javac --release 22 -Xlint:all -Werror -d "$JAVA_JAR_TMP/main" $(find java/src/main -name '*.java')
cp "target/debug/$JAVA_JAR_NATIVE" "$JAVA_JAR_TMP/main/native/$JAVA_JAR_PLATFORM/"
cp LICENSE-MIT LICENSE-APACHE NOTICE "$JAVA_JAR_TMP/main/META-INF/"
jar --create --file "$JAVA_JAR_TMP/circuits.jar" -C "$JAVA_JAR_TMP/main" .
# shellcheck disable=SC2046
javac --release 22 -Xlint:all -Werror -cp "$JAVA_JAR_TMP/circuits.jar" -d "$JAVA_JAR_TMP/tests" $(find java/src/test -name '*.java')
JAVA_JAR_SEPARATOR=:
case "$JAVA_JAR_PLATFORM" in windows-*) JAVA_JAR_SEPARATOR=';' ;; esac
for java_test in ReplayTest CoverageTest ErrorTest ThreadTest ExampleTest LoaderTest; do
    set --
    if [ "$java_test" = ReplayTest ]; then set -- tests/data; fi
    env -u RICEMATH_CIRCUITS_LIB -u LD_LIBRARY_PATH -u DYLD_LIBRARY_PATH -u JAVA_TOOL_OPTIONS -u JDK_JAVA_OPTIONS -u _JAVA_OPTIONS \
        java --enable-native-access=ALL-UNNAMED -Djava.library.path= -Djava.io.tmpdir="$JAVA_JAR_TMP/tmp" \
        -cp "$JAVA_JAR_TMP/circuits.jar$JAVA_JAR_SEPARATOR$JAVA_JAR_TMP/tests" "com.ricemath.circuits.$java_test" "$@"
done
env -u RICEMATH_CIRCUITS_LIB -u JAVA_TOOL_OPTIONS -u JDK_JAVA_OPTIONS -u _JAVA_OPTIONS \
    java --enable-native-access=ALL-UNNAMED -cp "$JAVA_JAR_TMP/circuits.jar$JAVA_JAR_SEPARATOR$JAVA_JAR_TMP/tests" \
    com.ricemath.circuits.LoaderTest unsupported
python3 - "$JAVA_JAR_TMP/tmp" <<'PY'
from pathlib import Path
import sys
assert not list(Path(sys.argv[1]).iterdir()), 'Java native temporary files were not removed'
print('Java jar replay and native cleanup OK')
PY
