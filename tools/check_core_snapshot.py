#!/usr/bin/env python3
"""Check the copy of the shared number crate against its SNAPSHOT file.

Each `file <sha256> <path>` line must match a regular file. A missing, extra, changed or linked
file is refused and named. Usage: check_core_snapshot.py [folder] | --self-test
"""
import hashlib
import os
import shutil
import sys

DEFAULT = "vendor/generated/num-core"


def check(folder):
    """Return a list of problems (each names a file)."""
    problems = []
    listed = {}
    try:
        with open(os.path.join(folder, "SNAPSHOT"), encoding="utf-8") as handle:
            for line in handle:
                parts = line.rstrip("\n").split(" ", 2)
                if len(parts) == 3 and parts[0] == "file":
                    listed[parts[2]] = parts[1]
    except OSError as error:
        return [f"SNAPSHOT: {error}"]
    for rel, digest in sorted(listed.items()):
        path = os.path.join(folder, rel)
        if os.path.islink(path):
            problems.append(f"{rel}: is a link")
        elif not os.path.isfile(path):
            problems.append(f"{rel}: missing")
        else:
            with open(path, "rb") as handle:
                if hashlib.sha256(handle.read()).hexdigest() != digest:
                    problems.append(f"{rel}: changed")
    for root, dirs, files in os.walk(folder):
        for name in dirs + files:
            path = os.path.join(root, name)
            rel = os.path.relpath(path, folder).replace(os.sep, "/")
            if os.path.islink(path):
                if rel not in listed:
                    problems.append(f"{rel}: is a link")
            elif os.path.isfile(path) and rel not in listed and rel != "SNAPSHOT":
                problems.append(f"{rel}: extra")
    return problems


def self_test(folder):
    """Change, add, remove and link a file in copies below target/; each must fail by name."""
    base = os.path.join("target", "core_snapshot_selftest")
    shutil.rmtree(base, ignore_errors=True)
    first = next(rel for rel in sorted(os.listdir(os.path.join(folder, "src"))))
    cases = {
        "changed": lambda d: open(os.path.join(d, "src", first), "ab").write(b"x"),
        "extra": lambda d: open(os.path.join(d, "extra.txt"), "wb").write(b"x"),
        "missing": lambda d: os.remove(os.path.join(d, "src", first)),
        "linked": lambda d: (os.remove(os.path.join(d, "src", first)),
                             os.symlink("../Cargo.toml", os.path.join(d, "src", first))),
    }
    ok = not check(folder)
    for name, mutate in cases.items():
        copy = os.path.join(base, name)
        shutil.copytree(folder, copy)
        mutate(copy)
        found = check(copy)
        if not found or not any(name in p or first in p or "extra" in p for p in found):
            print(f"self-test: case {name} was not refused", file=sys.stderr)
            ok = False
    shutil.rmtree(base, ignore_errors=True)
    return ok


def main():
    args = sys.argv[1:]
    if args and args[0] == "--self-test":
        if self_test(args[1] if len(args) > 1 else DEFAULT):
            print("check_core_snapshot self-test: ok")
            return 0
        return 1
    problems = check(args[0] if args else DEFAULT)
    for problem in problems:
        print(f"check_core_snapshot: {problem}", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
