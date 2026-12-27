"""Write the generated files of php/ from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_php.py [--check]   (--check fails when a committed file differs)
Files: php/src/declarations.h (the C declarations for FFI::cdef), php/src/Table.php (the call
table), php/src/Circuits.php (one static method for each C function) and the function table of
php/README.md between the two marker lines. It reuses the call table of tools/gen_python.py.
"""

import importlib.util
import sys
from pathlib import Path
from types import ModuleType

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
SRC = ROOT / "php" / "src"
README = ROOT / "php" / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_php.py) -->"
END = "<!-- functions:end -->"
NOTICE = "Written by tools/gen_php.py from capi/include/ricemath_circuits.h. DO NOT EDIT."

PHP_IN = {
    "f64": "float", "u32": "int", "i32": "int", "u64": "int", "usize": "int",
    "series": "ESeries|string", "measured": "Measured", "f64s": "array", "u64s": "array",
    "colors": "array", "measureds": "array", "text": "string",
}
PHP_OUT = {
    "f64": "float", "u32": "int", "i32": "int", "u64": "int", "bool": "bool",
    "measured": "Measured", "uncertain": "Uncertain", "uncertains": "array",
    "astable": "Astable555", "ledchoice": "LedResistorChoice", "dividerchoice": "DividerChoice",
    "wiredrop": "WireVoltageDrop", "impedance": "Impedance", "pair": "ResistorPair",
    "rcolors": "ResistorColors", "f64sOut": "array", "colors": "array", "u16s": "array",
}
OUT_WORDS = {
    "f64": "a float", "u32": "an int", "i32": "an int", "u64": "an int", "bool": "a bool",
    "measured": "a Measured", "uncertain": "an Uncertain", "uncertains": "a list of Uncertain",
    "astable": "an Astable555", "ledchoice": "a LedResistorChoice",
    "dividerchoice": "a DividerChoice", "wiredrop": "a WireVoltageDrop",
    "impedance": "an Impedance", "pair": "a ResistorPair", "rcolors": "a ResistorColors",
    "f64sOut": "a list of floats", "colors": "a list of Color", "u16s": "a list of ints",
}


def load_python() -> ModuleType:
    """Load tools/gen_python.py, which holds the call table of the C library."""
    spec = importlib.util.spec_from_file_location("gen_python", ROOT / "tools" / "gen_python.py")
    if spec is None or spec.loader is None:
        message = "tools/gen_python.py cannot be loaded"
        raise ImportError(message)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


GEN = load_python()


def camel(name: str) -> str:
    """Return the lowerCamelCase form of a snake_case name."""
    head, *rest = name.split("_")
    return head + "".join(part.capitalize() for part in rest)


def header_lines() -> list[str]:
    """Return the typedef and function lines of the C header, in order."""
    lines = HEADER.read_text(encoding="utf-8").splitlines()
    return [x for x in lines if x.startswith(("typedef ", "int32_t rm_circuits_"))]


def declarations() -> str:
    """Return the text of php/src/declarations.h (each type one time, no preprocessor line)."""
    lines = header_lines()
    types = [line for line in lines if line.startswith("typedef ")]
    if len(types) != len(set(types)):
        message = "a type is declared twice in the C header"
        raise ValueError(message)
    head = f"/* declarations.h: C declarations for FFI::cdef. {NOTICE} */"
    return head + "\n" + "\n".join(lines) + "\n"


def table() -> dict[str, dict]:
    """Return the call table: snake name -> symbol, arguments and outputs."""
    funcs = GEN.gen_wasm.parse_header()
    sigs = GEN.gen_wasm.build_signatures(funcs, GEN.gen_wasm.multi_sizes())
    out = {}
    for sig in sigs.values():
        name = GEN.snake(sig["sym"])
        out[name] = {
            "sym": sig["sym"],
            "args": GEN.fix_names(sig["args"]),
            "outs": GEN.fix_names(sig["outs"]),
        }
    return dict(sorted(out.items()))


def base_of(name: str, sigs: dict[str, dict]) -> str:
    """Return the name of the plain form of a function."""
    for tail in ("_u", "_propagate"):
        if name.endswith(tail) and name.removesuffix(tail) in sigs:
            return name.removesuffix(tail)
    return name


def php_literal(value: object) -> str:
    """Return PHP source of a plain value (dict, list, str, int)."""
    if isinstance(value, dict):
        items = ", ".join(f"{php_literal(k)} => {php_literal(v)}" for k, v in value.items())
        return "[" + items + "]"
    if isinstance(value, list):
        return "[" + ", ".join(php_literal(v) for v in value) + "]"
    if isinstance(value, int):
        return str(value)
    text = str(value).replace("\\", "\\\\").replace("'", "\\'")
    return f"'{text}'"


def table_php(sigs: dict[str, dict]) -> str:
    """Return the text of php/src/Table.php."""
    lines = [
        "<?php",
        f"// Table.php: the call table of the C library. {NOTICE}",
        "",
        "declare(strict_types=1);",
        "",
        "namespace RiceMath\\Circuits;",
        "",
        "/** The call table: PHP name, C symbol, inputs and outputs of each function. */",
        "final class Table",
        "{",
        "    /** @return array<string, array<string, mixed>> */",
        "    public static function all(): array",
        "    {",
        "        return [",
    ]
    for name, sig in sigs.items():
        lines.append(f"            {php_literal(camel(name))} => {php_literal(sig)},")
    lines += ["        ];", "    }", "}", ""]
    return "\n".join(lines)


def params(args: list[dict]) -> list[tuple[str, str, str]]:
    """Return the PHP parameters (type, variable, call expression) of a table entry."""
    out = []
    for arg in args:
        if arg["t"] == "group":
            out += [
                ("array", "$values", "$values"),
                ("array", "$stdDevs", "$stdDevs"),
                ("?array", "$correlation = null", "$correlation"),
            ]
        else:
            variable = "$" + camel(arg["n"])
            out.append((PHP_IN[arg["t"]], variable, variable))
    return out


def return_type(name: str, outs: list[dict]) -> str:
    """Return the PHP return type of a function."""
    if name.endswith("_propagate"):
        return "Propagated"
    if name == "parallel_exact":
        return "Fraction"
    if len(outs) == 1:
        return PHP_OUT[outs[0]["t"]]
    return "PartPair"


def return_words(name: str, outs: list[dict]) -> str:
    """Return the words that tell what a function gives back."""
    kind = return_type(name, outs)
    if len(outs) == 1 and kind == PHP_OUT[outs[0]["t"]]:
        return OUT_WORDS[outs[0]["t"]]
    return f"a {kind}"


def build_method(name: str, sig: dict, sigs: dict[str, dict]) -> list[str]:
    """Return the lines of the static method of one function."""
    base = base_of(name, sigs)
    fields = GEN.spec_fields(base)
    if name.endswith("_u") and base != name:
        what = f"Like {camel(base)}, with a Measured for each input; gives an Uncertain."
    elif base != name:
        what = f"Like {camel(base)}, with lists of values and standard deviations."
    else:
        what = f"Call {sig['sym']} of the library."
    notes = []
    if "units" in fields:
        notes.append(f"Units: {fields['units']}.")
    if "valid_range" in fields:
        notes.append(f"Valid input: {fields['valid_range']}.")
    notes.append(f"Returns {return_words(name, sig['outs'])}.")
    plist = params(sig["args"])
    head = ", ".join(f"{t} {v}" for t, v, _ in plist)
    call = ", ".join(c for _, _, c in plist)
    return [
        "    /**",
        f"     * {what} " + " ".join(notes),
        "     *",
        "     * @throws CircuitsException when the library rejects an input",
        "     */",
        f"    public static function {camel(name)}({head}): {return_type(name, sig['outs'])}",
        "    {",
        f"        return Native::call('{camel(name)}', [{call}]);",
        "    }",
        "",
    ]


def circuits_php(sigs: dict[str, dict]) -> str:
    """Return the text of php/src/Circuits.php."""
    lines = [
        "<?php",
        f"// Circuits.php: one static method for each C function. {NOTICE}",
        "",
        "declare(strict_types=1);",
        "",
        "namespace RiceMath\\Circuits;",
        "",
        "/** The functions of the circuits library. */",
        "final class Circuits",
        "{",
    ]
    for name, sig in sigs.items():
        lines += build_method(name, sig, sigs)
    while lines[-1] == "":
        lines.pop()
    lines += ["}", ""]
    return "\n".join(lines)


def inputs_text(args: list[dict]) -> str:
    """Return the input names of a function for the page table."""
    names = [p[1].split(" ")[0] for p in params(args)]
    return ", ".join(f"`{n}`" for n in names) or "none"


def readme_table(sigs: dict[str, dict]) -> str:
    """Return the function table of the page: one line for each plain function."""
    rows = [
        "| Function and forms | Inputs | Units | Result |",
        "| --- | --- | --- | --- |",
    ]
    for name, sig in sigs.items():
        if base_of(name, sigs) != name:
            continue
        forms = [f"`{camel(name)}`"]
        forms += [f"`{camel(f)}`" for f in (name + "_u", name + "_propagate") if f in sigs]
        units = GEN.spec_fields(name).get("units", "SI units or none").replace("|", "/")
        result = return_words(name, sig["outs"])
        rows.append(f"| {', '.join(forms)} | {inputs_text(sig['args'])} | {units} | {result} |")
    return "\n".join(rows)


def build() -> dict[Path, str]:
    """Return every generated file, by path."""
    sigs = table()
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    page = before + BEGIN + "\n" + readme_table(sigs) + "\n" + END + after
    return {
        SRC / "declarations.h": declarations(),
        SRC / "Table.php": table_php(sigs),
        SRC / "Circuits.php": circuits_php(sigs),
        README: page,
    }


def main() -> None:
    """Write the generated files, or with --check fail when one differs."""
    files = build()
    if "--check" in sys.argv:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                message = f"{path.relative_to(ROOT)} differs from tools/gen_php.py output"
                sys.exit(message)
        print(f"php package files: up to date ({len(files)} files)")
        return
    for path, text in files.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
