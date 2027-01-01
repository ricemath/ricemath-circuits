"""Writes python/pyrmathcircuits/_signatures.py and _functions.py from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_python.py [--check]   (--check fails when a committed file differs)
It reuses the call table of tools/gen_wasm.py, takes units from spec/functions/*.yaml and the example
inputs from tests/data/*.tsv (generated fixtures), and writes the function list of python/README.md
between the two marker lines.
"""
import csv
import importlib.util
import pprint
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PKG = ROOT / "python" / "pyrmathcircuits"
README = ROOT / "python" / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_python.py) -->"
END = "<!-- functions:end -->"

spec = importlib.util.spec_from_file_location("gen_wasm", ROOT / "tools" / "gen_wasm.py")
gen_wasm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gen_wasm)

HINT = {"f64": "float", "i32": "int", "u32": "int", "usize": "int", "u64": "int", "series": "str",
        "measured": "tuple[float, float]", "f64s": "Sequence[float]", "u64s": "Sequence[int]",
        "measureds": "Sequence[tuple[float, float]]", "colors": "Sequence[str]", "text": "str"}
UNIT = {"f64": "float", "u32": "int", "i32": "int", "u64": "int", "bool": "bool", "measured": "list[float]",
        "uncertain": "list[Any]", "uncertains": "list[list[Any]]", "astable": "list[float]",
        "ledchoice": "list[float]", "wiredrop": "list[float]", "dividerchoice": "list[float]", "impedance": "complex", "pair": "list[Any]", "rcolors": "list[Any]", "f64sOut": "list[float]",
        "colors": "list[str]"}
OUTDOC = {"f64": "float", "u32": "int", "i32": "int", "u64": "int", "bool": "bool",
          "measured": "[value, std_dev]", "uncertain": "[value, std_dev, warning] (warning: 'none', 'near_limit' or 'outside_calibration')",
          "uncertains": "list of [value, std_dev, warning]",
          "astable": "[time_high_s, time_low_s, period_s, frequency_hz, duty]",
          "ledchoice": "[exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency]",
          "dividerchoice": "[r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm]",
          "wiredrop": "[resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w]",
          "impedance": "complex (real, imag)",
          "pair": "[kind ('single', 'series' or 'parallel'), first, second, value]",
          "rcolors": "[value, tolerance_percent, temp_coeff_ppm or None]",
          "f64sOut": "list of float", "colors": "list of colour names"}


def ret_hint(sym, outs):
    if sym.endswith("_parallel_exact"):
        return "Fraction"
    if len(outs) == 1:
        return UNIT[outs[0]["t"]]
    return "list[Any]"


def ret_doc(sym, outs):
    if sym.endswith("_parallel_exact"):
        return "fractions.Fraction (the exact value)"
    if len(outs) == 1:
        return OUTDOC[outs[0]["t"]]
    return "list of: " + "; ".join(f"{o['n']}: {OUTDOC[o['t']]}" for o in outs)


def spec_fields(name):
    path = ROOT / "spec" / "functions" / f"{name}.yaml"
    fields = {}
    if path.exists():
        for line in path.read_text(encoding="utf-8").splitlines():
            key, sep, rest = line.partition(": ")
            if sep and key in ("units", "valid_range"):
                fields[key] = rest.strip()
    return fields


def fixtures():
    """name -> (inputs, outputs) of the first `fn` row of each generated fixture file."""
    rows = {}
    for path in sorted((ROOT / "tests" / "data").glob("*.tsv")):
        for line in path.read_text(encoding="utf-8").splitlines():
            parts = line.split("\t")
            if len(parts) >= 4 and parts[0] == "fn" and parts[1] not in rows:
                rows[parts[1]] = (parts[2].split(), parts[3].split())
    return rows


def sig_for(table, name):
    return table[gen_wasm.camel(name)]


def params(args):
    """Python parameters of a table entry. The group becomes values, std_devs and correlation."""
    out = []
    for a in args:
        if a["t"] == "group":
            out += [("values", "Sequence[float]", False), ("std_devs", "Sequence[float]", False),
                    ("correlation", "Sequence[float] | Sequence[Sequence[float]] | None", True)]
        else:
            out.append((a["n"], HINT[a["t"]], False))
    return out


def decamel(name):
    return re.sub(r"([A-Z])", lambda m: "_" + m.group(1).lower(), name)


def fix_names(items):
    out = []
    for item in items:
        item = item | {"n": decamel(item["n"])}
        if isinstance(item.get("count"), str):
            item["count"] = decamel(item["count"])
        out.append(item)
    return out


def snake(sym):
    return sym.removeprefix("rm_circuits_")


def example(name, base, args, fx):
    """One example line for the docstring. Inputs come from the generated fixture when there is one."""
    kinds = [a for a in args if a["t"] in ("f64", "u32", "i32", "usize", "u64", "series")]
    if base in fx and len(fx[base][0]) == len(args) == len(kinds):
        ins = fx[base][0]
        pieces = []
        for a, v in zip(args, ins):
            if a["t"] == "f64":
                pieces.append(f"{a['n']}={float(v)!r}")
            elif a["t"] == "series":
                pieces.append(f"{a['n']}={v!r}")
            else:
                pieces.append(f"{a['n']}={int(float(v))}")
        return f"{name}({', '.join(pieces)})"
    return None


def form_outputs(outs, suffix, ratio):
    """Translate plain output kinds to the C layouts of a number form."""
    if suffix != "f32":
        return [o | {"t": "ratio" if ratio == "exact" else o["t"]} for o in outs]
    kinds = {"f64": "f32", "f64sOut": "f32sOut"}
    kinds.update({kind: kind + "_f32" for kind in
                  ("measured", "astable", "ledchoice", "dividerchoice", "wiredrop", "impedance", "pair", "rcolors")})
    return [o | {"t": kinds.get(o["t"], o["t"])} for o in outs]


def number_forms(sigs):
    """Read the authoritative index and derive each form from its plain binding."""
    forms = {}
    with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            name = row["function"]
            if name not in sigs:
                continue
            entry = forms.setdefault(name, {})
            for suffix, column in (("f32", "f32"), ("ratio", "ratio"), ("i64", "integer")):
                if row[column] == "-":
                    continue
                plain = sigs[name]
                kinds = {"f64": suffix, "f64s": suffix + "s"}
                args = [a | {"t": kinds.get(a["t"], a["t"])} for a in plain["args"]]
                outs = form_outputs(plain["outs"], suffix, row["ratio"])
                entry[suffix] = {"sym": plain["sym"] + "_" + suffix, "args": args, "outs": outs}
    return forms


def form_function(name, sig, suffix, form):
    """Write a typed wrapper without duplicating the shared marshalling code."""
    real_hint = {"f32": "float | _Float32", "ratio": "int | Fraction", "i64": "int"}[suffix]
    kinds = {"f64": real_hint, "f64s": f"Sequence[{real_hint}]"}
    ps = ", ".join(f"{a['n']}: {kinds.get(a['t'], HINT[a['t']])}" for a in sig["args"])
    result = ret_hint(sig["sym"], sig["outs"])
    if form["outs"][0]["t"] == "ratio":
        result = "Fraction"
    given = ", ".join(a["n"] for a in sig["args"])
    return (f"def {name}_{suffix}({ps}) -> {result}:\n"
            f'    """The {suffix} form of `{name}`. Example: `{name}_{suffix}` uses the same arguments."""\n'
            f"    return cast({result!r}, call(_NUMBER_FORMS[{name!r}][{suffix!r}], "
            f"({given}{',' if len(sig['args']) == 1 else ''})))")


def function_hints(name, sig, forms):
    """Widen the real input and exact result hints only for available forms."""
    ps = params(sig["args"])
    if name in forms:
        kinds = {"float": "_Real", "Sequence[float]": "Sequence[_Real]"}
        ps = [(n, kinds.get(h, h), d) for n, h, d in ps]
    result = ret_hint(sig["sym"], sig["outs"])
    if forms.get(name, {}).get("ratio", {}).get("outs", [{}])[0].get("t") == "ratio":
        result += " | Fraction"
    return ps, result


def build_function(name, sig, fx, table, forms):
    sym = sig["sym"]
    base = name
    suffix = ""
    for tail in ("_u", "_propagate"):
        if name.endswith(tail) and (name.removesuffix(tail) in fx or gen_wasm.camel(name.removesuffix(tail)) in table):
            base, suffix = name.removesuffix(tail), tail
            break
    fields = spec_fields(base)
    args, outs = sig["args"], sig["outs"]
    ps, result_hint = function_hints(name, sig, forms)
    plain = ", ".join(f"{n}: {h}" + (" = None" if d else "") for n, h, d in ps)
    dispatcher = "dispatch" if name in forms else "call"
    extra = f", forms=_NUMBER_FORMS[{name!r}]" if name in forms else ""
    lines = [f"_call_{name} = partial({dispatcher}, _SIGNATURES[{name!r}]{extra})",
             "", "", f"def {name}({plain}) -> {result_hint}:"]
    doc = []
    if suffix == "_u":
        doc.append(f"Like `{base}`, but each input is a pair (value, std_dev) and the result has a spread.")
    elif suffix == "_propagate":
        doc.append(f"Like `{base}`, with a list of values, a list of standard deviations and an optional")
        doc.append("correlation matrix (row by row). Gives [result, gradient].")
    else:
        doc.append(f"Calls `{name}` of the Rust crate.")
    if "units" in fields:
        doc.append("")
        doc.append(f"Units: {fields['units']}.")
    if "valid_range" in fields:
        doc.append(f"Valid input: {fields['valid_range']}.")
    doc.append("")
    doc.append(f"Returns: {ret_doc(sym, outs)}.")
    doc.append("Raises: CircuitsError (also a ValueError) with the fields kind, name and reason;")
    doc.append("CircuitsOverflowError (also an OverflowError) when a number does not fit.")
    doc.append("")
    ex = example(name, base, args, fx) if not suffix else None
    doc.append("Example:")
    if ex:
        doc.append(f"    >>> {ex}")
        got = fx[base][1]
        if len(outs) == 1 and outs[0]["t"] == "f64" and len(got) >= 1:
            doc.append(f"    # about {float(got[0]):.6g}")
    else:
        names = ", ".join(f"{n}=..." for n, _, d in ps if not d)
        doc.append(f"    >>> {name}({names})")
    lines.append('    """' + doc[0])
    lines += [("    " + d).rstrip() for d in doc[1:]]
    lines.append('    """')
    given = ", ".join(a["n"] if a["t"] != "group" else "(values, std_devs, correlation)" for a in args)
    lines.append(f"    return cast({result_hint!r}, _call_{name}(({given}{',' if len(args) == 1 else ''})))")
    return "\n".join(lines)



def build_batch():
    """Batch wrappers use a separate buffer ABI, outside the scalar signature table."""
    header = (ROOT / "capi/include/ricemath_circuits_batch.h").read_text(encoding="utf-8")
    body = ['"""Written by tools/gen_python.py. Do not edit by hand."""',
            "from ._batch_core import call_batch", "", ""]
    names = []
    for symbol, params_text in re.findall(r"int32_t (rm_circuits_\w+_batch)\((.*?)\);", header):
        args = re.findall(r"const double \*(\w+)", params_text)
        name = snake(symbol)
        names.append(name)
        parameters = ", ".join(f"{arg}: object" for arg in args)
        given = ", ".join(args) + ("," if len(args) == 1 else "")
        body.extend([f"def {name}({parameters}, out: object) -> None:",
                     f'    """Write `{name.removesuffix("_batch")}` rows to a writable double buffer.',
                     "", "    Inputs accept double buffers, including read-only and strided buffers.",
                     "    Invalid rows get NaN; raises CircuitsBatchError with the first row index.",
                     "    Length errors leave out unchanged.", '    """',
                     f'    call_batch("{symbol}", ({given}), out)', "", ""])
    body.extend(["__all__ = [", *(f'    "{name}",' for name in sorted(names)), "]", ""])
    return "\n".join(body)


def build():
    funcs = gen_wasm.parse_header()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    fx = fixtures()
    sigs = {}
    for camel_name, sig in table.items():
        sigs[snake(sig["sym"])] = {"sym": sig["sym"], "args": fix_names(sig["args"]), "outs": fix_names(sig["outs"])}
    forms = number_forms(sigs)
    head = ('"""@generated by tools/gen_python.py. The call table of pyrmathcircuits. Written by tools/gen_python.py. Do not edit by hand."""\n'
            "from typing import Any\n\nSIGNATURES: dict[str, dict[str, Any]] = " + pprint.pformat(sigs, width=110) + "\n\nNUMBER_FORMS: dict[str, dict[str, Any]] = " + pprint.pformat(forms, width=110) + "\n")
    body = ['"""@generated by tools/gen_python.py. One Python function for each C function. Written by tools/gen_python.py. Do not edit by hand."""',
            "from __future__ import annotations", "", "from fractions import Fraction", "from functools import partial",
            "from typing import Any, Sequence, cast", "", "from ._core import _Float32, _Real, call, dispatch, e_series_values as _e_series_values",
            "from ._signatures import SIGNATURES as _SIGNATURES, NUMBER_FORMS as _NUMBER_FORMS", "", ""]
    names = []
    for name, sig in sigs.items():
        if name == "e_series_values":
            continue
        body.append(build_function(name, sig, fx, table, forms))
        body += ["", ""]
        names.append(name)
        for suffix in forms.get(name, {}):
            body += [form_function(name, sig, suffix, forms[name][suffix]), "", ""]
            names.append(name + "_" + suffix)
    body.append('''def e_series_values(series: str) -> list[int]:
    """Calls `e_series_values` of the Rust crate: the values of a series as integers.

    Units: none (the values are the digits of the series, for example 100 to 999).

    Returns: list of int.
    Raises: CircuitsError (also a ValueError) with the fields kind, name and reason.

    Example:
        >>> e_series_values(series="E12")
    """
    return _e_series_values(series)
''')
    names.append("e_series_values")
    body += ["", f"__all__ = {sorted(names)!r}".replace("[", "[\n    ").replace("', '", "',\n    '").replace("]", ",\n]"), ""]
    functions = "\n".join(body)
    rows = ["| Function | Arguments | Result |", "| --- | --- | --- |"]
    for name in sorted(sigs):
        if name == "e_series_values":
            rows.append("| `e_series_values` | `series` | `list[int]` |")
            continue
        sig = sigs[name]
        ps = ", ".join(n for n, _, _d in params(sig["args"]))
        rows.append(f"| `{name}` | `{ps}` | {ret_doc(sig['sym'], sig['outs']).replace('|', '/')} |")
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    return {PKG / "_batch.py": build_batch(), PKG / "_signatures.py": head, PKG / "_functions.py": functions,
            README: before + BEGIN + "\n" + "\n".join(rows) + "\n" + END + after}


def write_or_check(files, tool, label):
    """Write the generated files, or with --check fail when a committed file differs."""
    if "--check" in sys.argv:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"{path.relative_to(ROOT)} differs from tools/{tool} output: run python3 -I tools/{tool}")
        print(f"{label}: up to date ({len(files)} files)")
        return
    for path, text in files.items():
        path.write_text(text, encoding="utf-8")


def main():
    write_or_check(build(), "gen_python.py", "python package files")


if __name__ == "__main__":
    main()
