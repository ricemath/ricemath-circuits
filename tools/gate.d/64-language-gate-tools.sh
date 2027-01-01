# Check: the Kotlin, PHP, Swift and Visual Basic gate scripts stop with status 1 and name the
# missing tool when that tool is not on the PATH, and none of them prints a skipped check.
# The folder of links holds only the programs the scripts may call before their tool check.
LANG_TOOLS_BIN="$PWD/target/language-gate-tools/bin"
mkdir -p "$LANG_TOOLS_BIN"
for lang_prog in bash dirname readlink; do
    ln -sf "$(command -v "$lang_prog")" "$LANG_TOOLS_BIN/$lang_prog"
done
lang_red=0
for lang_pair in kotlin/gate.sh:kotlinc php/gate.sh:php swift/gate.sh:swift vb/gate.sh:dotnet; do
    lang_script=${lang_pair%%:*}
    lang_tool=${lang_pair#*:}
    lang_status=0
    lang_out=$(PATH="$LANG_TOOLS_BIN" "$LANG_TOOLS_BIN/bash" "$lang_script" 2>&1) || lang_status=$?
    if [ "$lang_status" -ne 1 ]; then
        echo "language gate tools: $lang_script ends with status $lang_status, want 1" >&2
        lang_red=1
    fi
    if ! printf '%s\n' "$lang_out" | grep -Fx "MISSING TOOL: $lang_tool" >/dev/null; then
        echo "language gate tools: $lang_script does not print MISSING TOOL: $lang_tool" >&2
        lang_red=1
    fi
done
for lang_script in kotlin/gate.sh php/gate.sh swift/gate.sh vb/gate.sh; do
    if grep -n 'S[K]IPPED' "$lang_script" >/dev/null; then
        echo "language gate tools: $lang_script has a skipped check" >&2
        lang_red=1
    fi
done
if [ "$lang_red" -ne 0 ]; then
    exit 1
fi
echo "language gate tools: the four gate scripts stop on a missing tool and print no skipped check"
