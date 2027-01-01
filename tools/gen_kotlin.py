"""Write the Kotlin wrapper and the function table of kotlin/README.md from the Java sources.

Run `python3 -I tools/gen_kotlin.py` to write the files and `--check` to find a difference.
"""

import pathlib
import re
import sys
from typing import NamedTuple

ROOT = pathlib.Path(__file__).resolve().parent.parent
JAVA = ROOT / "java/src/main/java/com/ricemath/circuits/Circuits.java"
OUT = ROOT / "kotlin/src/main/kotlin/com/ricemath/circuits/kotlin/Circuits.kt"
PAGE = ROOT / "kotlin/README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_kotlin.py) -->"
END = "<!-- functions:end -->"

METHOD = re.compile(
    r"/\*\*((?:(?!\*/).)*)\*/\s*public static (\S+) (\w+)\(([^)]*)\) \{(.*?)\n    \}",
    re.DOTALL,
)
KEYWORDS = frozenset(
    {
        "as",
        "break",
        "class",
        "continue",
        "do",
        "else",
        "false",
        "for",
        "fun",
        "if",
        "in",
        "interface",
        "is",
        "null",
        "object",
        "package",
        "return",
        "super",
        "this",
        "throw",
        "true",
        "try",
        "typealias",
        "typeof",
        "val",
        "var",
        "when",
        "while",
    },
)
SIMPLE = {
    "double": "Double",
    "long": "Long",
    "int": "Int",
    "boolean": "Boolean",
    "String": "String",
    "double[]": "DoubleArray",
    "int[]": "IntArray",
    "long[]": "LongArray",
    "double[][]": "Array<DoubleArray>",
}
HEADER = """\
// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
// A thin layer over com.ricemath.circuits.Circuits: no calculation and no native call here.
@file:Suppress("unused")

package com.ricemath.circuits.kotlin

import com.ricemath.circuits.*
import com.ricemath.circuits.Circuits as JavaCircuits

"""


class Param(NamedTuple):
    """One parameter of a function."""

    name: str
    java: str
    kotlin: str


class Func(NamedTuple):
    """One function of the Java class."""

    name: str
    c_name: str
    result: str
    params: list[Param]
    doc: str


def kotlin_type(java: str) -> str:
    """Return the Kotlin type of a Java type."""
    if java in SIMPLE:
        return SIMPLE[java]
    if java.endswith("[]"):
        return f"Array<{kotlin_type(java[:-2])}>"
    if re.fullmatch(r"[A-Z]\w*", java):
        return java
    msg = f"no Kotlin type for the Java type {java}"
    raise ValueError(msg)


def parse_params(text: str) -> list[Param]:
    """Return the parameters of a parameter list."""
    out = []
    for part in filter(None, (p.strip() for p in text.split(","))):
        java, name = part.rsplit(" ", 1)
        kotlin = kotlin_type(java)
        if name == "correlation":
            kotlin += "? = null"
        out.append(Param(name, java, kotlin))
    return out


def parse_java(text: str) -> list[Func]:
    """Return the functions of the Java class."""
    funcs = []
    for doc, result, name, params, body in METHOD.findall(text):
        c_name = re.search(r'Native\.call\("(\w+)"', body)
        if c_name is None:
            msg = f"{name}: no native call name"
            raise ValueError(msg)
        funcs.append(Func(name, c_name.group(1), kotlin_type(result), parse_params(params), doc))
    return funcs


def kdoc_text(line: str) -> str:
    """Return a line of Javadoc in KDoc form."""
    line = re.sub(r"\{@link #?([\w.]+)\}", r"[\1]", line)
    return re.sub(r"\{@code ([^}]*)\}", r"`\1`", line)


def kdoc(func: Func) -> str:
    """Return the KDoc block of a function."""
    lines = []
    for raw in func.doc.splitlines():
        stripped = raw.strip().removeprefix("*").strip()
        lines.append(kdoc_text(stripped))
    while lines and not lines[0]:
        lines.pop(0)
    while lines and not lines[-1]:
        lines.pop()
    body = "\n".join(f" * {line}".rstrip() for line in lines)
    return f"/**\n{body}\n */"


def pname(name: str) -> str:
    """Return a parameter name that Kotlin accepts."""
    return f"`{name}`" if name in KEYWORDS else name


def render(func: Func) -> str:
    """Return the Kotlin source of one function."""
    params = ", ".join(f"{pname(p.name)}: {p.kotlin}" for p in func.params)
    args = ", ".join(pname(p.name) for p in func.params)
    head = f"fun {func.name}({params}): {func.result} =\n"
    return f"{kdoc(func)}\n{head}    JavaCircuits.{func.name}({args})\n"


def render_source(funcs: list[Func]) -> str:
    """Return the whole Kotlin source file."""
    return HEADER + "\n".join(render(f) for f in funcs)


def split_units(units: str) -> list[str]:
    """Split a unit list at the commas that are outside brackets."""
    out, depth, cur = [], 0, ""
    for ch in units:
        depth += ch == "("
        depth -= ch == ")"
        if ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    out.append(cur.strip())
    return out


def units_of(func: Func) -> tuple[str, str]:
    """Return the input text and the result text of a function."""
    match = re.search(r"^\s*\*\s*Units: (.*?)\.?\s*$", func.doc, re.MULTILINE)
    units = match.group(1) if match else ""
    left, sep, right = units.partition(" to ")
    if not sep:
        left, right = "", units
    names = [p for p in func.params if p.kotlin != "Array<DoubleArray>? = null"]
    parts = split_units(left) if left else []
    if len(parts) == len(names):
        shown = ", ".join(f"{p.name} ({u})" for p, u in zip(names, parts, strict=True))
    else:
        shown = left or ", ".join(p.name for p in names)
    return shown.replace("|", "/"), right.replace("|", "/")


def base_name(name: str, names: set[str]) -> str:
    """Return the name of the plain form of a function."""
    for suffix in ("Propagate", "U"):
        if name.endswith(suffix) and name[: -len(suffix)] in names:
            return name[: -len(suffix)]
    return name


def table(funcs: list[Func]) -> str:
    """Return the function table of the page, one line for each plain function."""
    names = {f.name for f in funcs}
    forms: dict[str, list[str]] = {}
    for func in funcs:
        forms.setdefault(base_name(func.name, names), []).append(func.name)
    rows = [
        "| Function | Inputs, with units | Result, with unit | Other forms |",
        "| --- | --- | --- | --- |",
    ]
    for func in funcs:
        if base_name(func.name, names) != func.name:
            continue
        params = ", ".join(f"{p.name}: {p.kotlin.split('?')[0]}" for p in func.params)
        shown, result = units_of(func)
        others = ", ".join(f"`{n}`" for n in forms[func.name] if n != func.name) or "none"
        rows.append(
            f"| `{func.name}({params})` | {shown} | `{func.result}`: {result} | {others} |",
        )
    return "\n".join(rows)


def page_text(funcs: list[Func]) -> str:
    """Return the page with the function table in its place."""
    page = PAGE.read_text(encoding="utf-8")
    head, sep, rest = page.partition(BEGIN)
    if not sep or END not in rest:
        msg = f"{PAGE.name}: the two marker comments of the function table are missing"
        raise ValueError(msg)
    tail = rest.partition(END)[2]
    rows = [
        "C functions without a Kotlin call:",
        "",
        "| C function | Reason |",
        "| --- | --- |",
    ]
    omissions = (ROOT / "kotlin/not-in-this-package.tsv").read_text(encoding="utf-8")
    for line in omissions.splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        name, reason = line.split("\t", 1)
        name = name.removeprefix("rm_circuits_")
        rows.append(f"| `{name}` | {reason} |")
    deferred = "\n\n" + "\n".join(rows) if len(rows) > 4 else ""
    return f"{head}{BEGIN}\n{table(funcs)}{deferred}\n{END}{tail}"


def main() -> None:
    """Write the generated files, or with --check report a difference."""
    funcs = parse_java(JAVA.read_text(encoding="utf-8"))
    wanted = {OUT: render_source(funcs), PAGE: page_text(funcs)}
    if "--check" in sys.argv[1:]:
        bad = [
            str(p.relative_to(ROOT))
            for p, t in wanted.items()
            if not p.is_file() or p.read_text(encoding="utf-8") != t
        ]
        if bad:
            msg = "gen_kotlin: out of date: " + ", ".join(bad) + "; run tools/gen_kotlin.py"
            sys.exit(msg)
        print(f"gen_kotlin: ok, {len(funcs)} functions")
        return
    for path, text in wanted.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
    print(f"gen_kotlin: wrote {len(funcs)} functions")


if __name__ == "__main__":
    main()
