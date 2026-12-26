#!/usr/bin/env python3
"""Check the copy of the shared number crate against its SNAPSHOT file.

Each `file <sha256> <path>` line must match a regular file. A missing, extra, changed or linked
file is refused and named. Usage: check_core_snapshot.py [folder] | --self-test
"""
import hashlib
import shutil
import sys
from pathlib import Path

DEFAULT = "vendor/generated/num-core"


def read_listed(folder):
    """Return {path: sha256} from SNAPSHOT."""
    listed = {}
    for line in (folder / "SNAPSHOT").read_text(encoding="utf-8").splitlines():
        parts = line.split(" ", 2)
        if len(parts) == 3 and parts[0] == "file":
            listed[parts[2]] = parts[1]
    return listed


def listed_problem(folder, rel, digest):
    """Return the problem of one listed file, or None."""
    path = folder / rel
    if path.is_symlink():
        return f"{rel}: is a link"
    if not path.is_file():
        return f"{rel}: missing"
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        return f"{rel}: changed"
    return None


def extra_problem(folder, path, listed):
    """Return the problem of one found path, or None."""
    rel = path.relative_to(folder).as_posix()
    if rel in listed or rel == "SNAPSHOT":
        return None
    if path.is_symlink():
        return f"{rel}: is a link"
    return f"{rel}: extra" if path.is_file() else None


def check(folder):
    """Return a list of problems (each names a file)."""
    folder = Path(folder)
    try:
        listed = read_listed(folder)
    except OSError as error:
        return [f"SNAPSHOT: {error}"]
    found = [listed_problem(folder, rel, d) for rel, d in sorted(listed.items())]
    found += [extra_problem(folder, p, listed) for p in sorted(folder.rglob("*"))]
    return [p for p in found if p]


def mutate(kind, copy, first):
    """Damage one copy in the way named by kind."""
    target = copy / "src" / first
    if kind == "changed":
        with target.open("ab") as handle:
            handle.write(b"x")
    elif kind == "extra":
        (copy / "extra.txt").write_bytes(b"x")
    else:
        target.unlink()
        if kind == "linked":
            target.symlink_to("../Cargo.toml")


def self_test(folder):
    """Change, add, remove and link a file in copies below target/; each must fail by name."""
    folder = Path(folder)
    base = Path("target") / "core_snapshot_selftest"
    shutil.rmtree(base, ignore_errors=True)
    first = sorted(p.name for p in (folder / "src").iterdir())[0]
    ok = not check(folder)
    for name in ("changed", "extra", "missing", "linked"):
        copy = base / name
        shutil.copytree(folder, copy)
        mutate(name, copy, first)
        found = check(copy)
        if not any(name in p or first in p or "extra" in p for p in found):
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
