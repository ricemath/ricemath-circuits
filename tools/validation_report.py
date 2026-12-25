#!/usr/bin/env python3
"""Write docs/validation-report.json: cases and largest relative error for each function.

The numbers come from examples/validation_report.rs, which compares the library with the
fixtures made by tools/oracle. Run again, the file does not change.
Use `--check` to compare the file with a new run and change nothing.
"""
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TARGET = os.path.join(ROOT, "docs", "validation-report.json")


def build():
    run = subprocess.run(
        ["cargo", "run", "--quiet", "--offline", "--locked", "--example", "validation_report"],
        cwd=ROOT, capture_output=True, text=True, check=False)
    if run.returncode != 0:
        sys.exit("validation report: example failed:\n" + run.stderr)
    functions = {}
    for line in run.stdout.splitlines():
        name, cases, err = line.split()
        functions[name] = {"cases": int(cases), "largest_relative_error": float(err)}
    report = {
        "fixtures": "tests/data",
        "functions": functions,
        "total_cases": sum(f["cases"] for f in functions.values()),
    }
    return json.dumps(report, indent=2, sort_keys=True) + "\n"


def main():
    text = build()
    if "--check" in sys.argv:
        with open(TARGET, encoding="utf-8") as handle:
            if handle.read() != text:
                sys.exit("validation report: docs/validation-report.json is out of date")
        print("validation report: up to date")
        return
    with open(TARGET, "w", encoding="utf-8") as handle:
        handle.write(text)


main()
