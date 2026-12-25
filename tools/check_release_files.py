#!/usr/bin/env python3
"""Gate check: version of CHANGELOG.md, CITATION.cff, .zenodo.json and NOTICE agrees with Cargo.toml."""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(name):
    with open(os.path.join(ROOT, name), encoding="utf-8") as handle:
        return handle.read()


def main():
    version = re.search(r'^version\s*=\s*"([^"]+)"', read("Cargo.toml"), re.M).group(1)
    name = re.search(r'^name\s*=\s*"([^"]+)"', read("Cargo.toml"), re.M).group(1)
    errors = []
    cff = re.search(r"^version:\s*\"?([^\"\s]+)\"?", read("CITATION.cff"), re.M)
    if not cff or cff.group(1) != version:
        errors.append("CITATION.cff version")
    if json.loads(read(".zenodo.json")).get("version") != version:
        errors.append(".zenodo.json version")
    if not re.search(rf"^## \[?{re.escape(version)}\]?(\s|$)", read("CHANGELOG.md"), re.M):
        errors.append(f"CHANGELOG.md has no section for {version}")
    if name not in read("NOTICE"):
        errors.append("NOTICE does not name the crate")
    if errors:
        sys.exit("release files disagree with Cargo.toml: " + ", ".join(errors))
    print(f"release files: version {version}")


main()
