#!/bin/sh
# Self-test of tools/lint.sh in a temporary git repository with two language folders and a false linter.
# It needs no real lint tool: a small PATH of its own holds fake tools.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$here/tools/lint.sh" ] || { echo "lint self-test: no tools/lint.sh here, skipped"; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo/tools" "$tmp/repo/go" "$tmp/repo/cobol"
git_bin=$(command -v git)
ln -s "$git_bin" "$tmp/bin/git"
for t in gofmt go golangci-lint; do
    printf '#!/bin/sh\n[ ! -e "$LINT_FAIL" ] || { echo "finding"; exit 1; }\n' > "$tmp/bin/$t"
    chmod +x "$tmp/bin/$t"
done
printf '#!/bin/sh\nexit 0\n' > "$tmp/bin/cobc"
chmod +x "$tmp/bin/cobc"
cp "$here/tools/lint.sh" "$tmp/repo/tools/lint.sh"
echo "a" > "$tmp/repo/go/a.go"
echo "a" > "$tmp/repo/cobol/a.cob"
cd "$tmp/repo"
git init -q .
git add -A
git -c user.name=t -c user.email=t@example.invalid commit -q -m base
git update-ref refs/remotes/origin/main HEAD
export HOME="$tmp/home" LINT_FAIL="$tmp/fail"
run() { PATH="$tmp/bin:/usr/bin:/bin" sh tools/lint.sh "$@"; }

out=$(run 2>&1) || { echo "lint self-test: a clean branch must exit 0: $out"; exit 1; }
case "$out" in *"is done"*) echo "lint self-test: a clean branch must name no language: $out"; exit 1 ;; esac

echo "b" > cobol/new.cob
out=$(run 2>&1) || { echo "lint self-test: a new file must pass: $out"; exit 1; }
case "$out" in *"lint: cobol is done"*) ;; *) echo "lint self-test: cobol not linted: $out"; exit 1 ;; esac
case "$out" in *"lint: go "*) echo "lint self-test: go must not be linted: $out"; exit 1 ;; esac

: > "$LINT_FAIL"
if out=$(run go 2>&1); then echo "lint self-test: a finding must exit 1"; exit 1; fi
case "$out" in *"lint: go has findings"*) ;; *) echo "lint self-test: the language is not named: $out"; exit 1 ;; esac
rm -f "$LINT_FAIL"

# A missing tool is an error.
rm "$tmp/bin/cobc"
if out=$(run cobol 2>&1); then echo "lint self-test: a missing tool must fail"; exit 1; fi
case "$out" in *"lint: cobol has findings"*) ;; *) echo "lint self-test: missing tool not reported: $out"; exit 1 ;; esac
echo "lint self-test: ok"
