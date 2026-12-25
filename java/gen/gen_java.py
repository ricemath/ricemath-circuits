"""Writes Circuits.java and the function list of java/README.md from capi/include/ricemath_circuits.h.

Usage: python3 -I java/gen/gen_java.py [--check]   (--check fails when a committed file differs)
It reuses the call table of tools/gen_wasm.py for the outputs, and takes units from spec/functions/*.yaml.
"""
import html
import importlib.util
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
TARGET = ROOT / "java/src/main/java/com/ricemath/circuits/Circuits.java"
README = ROOT / "java/README.md"
BEGIN = "<!-- functions:begin (written by java/gen/gen_java.py) -->"
END = "<!-- functions:end -->"

spec = importlib.util.spec_from_file_location("gen_wasm", ROOT / "tools" / "gen_wasm.py")
gen_wasm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gen_wasm)

IN_JAVA = {"d": "double", "i": "int", "u": "long", "z": "int", "s": "ESeries", "m": "Measured", "D": "double[]",
           "M": "Measured[]", "U": "long[]", "C": "Color[]", "T": "String"}
ARRAY = {"double": "D", "uint64_t": "U", "int32_t": "C", "rm_circuits_measured_t": "M", "uint8_t": "T"}
SCALAR = {"double": "d", "int32_t": "i", "uint32_t": "u", "size_t": "z", "rm_circuits_measured_t": "m"}
OUT_CODE = {"f64": "d", "u32": "u", "i32": "i", "u64": "l", "bool": "b", "measured": "m", "uncertain": "U",
            "astable": "A", "impedance": "I", "pair": "P", "rcolors": "R", "u16s": "H"}
OUT_JAVA = {"d": "double", "u": "long", "i": "int", "l": "long", "b": "boolean", "m": "Measured", "U": "Uncertain",
            "A": "Astable555", "I": "Impedance", "P": "ResistorPair", "R": "ResistorColors", "V": "Uncertain[]",
            "F": "double[]", "C": "Color[]", "H": "int[]"}
OUT_DOC = {"double": "the result", "long": "the result (an unsigned number for the exact forms)", "int": "the result",
           "boolean": "true or false", "Measured": "the value and its standard deviation",
           "Uncertain": "the result with its spread", "Astable555": "the times, the period, the frequency and the duty",
           "Impedance": "the real part, the imaginary part, the magnitude and the phase",
           "ResistorPair": "the kind, the parts and the value", "ResistorColors": "the value, the tolerance and the temperature coefficient",
           "Uncertain[]": "the results with their spread", "double[]": "the numbers", "Color[]": "the colours of the bands",
           "int[]": "the values of the series as integers", "PartPair": "the two parts", "Fraction": "the exact fraction",
           "Propagated": "the result and its gradient", "PropagatedSet": "the results and their Jacobian",
           "ColorCode": "the bands, the result and the gradient"}


def camel(name):
    return gen_wasm.camel(name)


def spec_fields(name):
    path = ROOT / "spec" / "functions" / f"{name}.yaml"
    fields = {}
    if path.exists():
        for line in path.read_text(encoding="utf-8").splitlines():
            key, sep, rest = line.partition(": ")
            if sep and key in ("units", "valid_range"):
                fields[key] = rest.strip()
    return fields


def inputs(base, params, group, is_prop):
    """Returns the list of (code, name) of the Java inputs, in the order of the C header."""
    out = []
    i = 0
    while i < len(params):
        name, ctype, ptr, const = params[i]
        if base == "e_series_values" and name == "out":
            break
        if ptr and const and is_prop and name in ("values", "std_devs", "correlation"):
            if name == "values":
                out.append(("G", str(group)))
        elif ptr and const:
            out.append((ARRAY[ctype], camel(name) if name != "text_ptr" else "text"))
            i += 1
        elif not ptr:
            out.append(("s" if name == "series" else SCALAR[ctype], camel(name)))
        i += 1
    return out


def out_spec(outs):
    codes = []
    for o in outs:
        t = o["t"]
        if t == "uncertains":
            codes.append(f"V{o['count']}")
        elif t == "f64sOut":
            codes.append(f"F{o['count']}")
        elif t == "colors":
            codes.append("C" + o["count"])
        else:
            codes.append(OUT_CODE[t])
    return codes


def java_return(codes):
    letters = [c[0] for c in codes]
    if letters == ["U", "F"]:
        return "Propagated", "new Propagated((Uncertain) outs[0], (double[]) outs[1])"
    if letters == ["V", "F"]:
        return "PropagatedSet", "new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1])"
    if letters == ["d", "d"]:
        return "PartPair", "new PartPair((double) outs[0], (double) outs[1])"
    if letters == ["l", "l"]:
        return "Fraction", "new Fraction((long) outs[0], (long) outs[1])"
    if letters == ["C", "U"]:
        return "ColorCode", "new ColorCode((Color[]) outs[0], (Uncertain) outs[1], new double[0])"
    if letters == ["C", "U", "F"]:
        return "ColorCode", "new ColorCode((Color[]) outs[0], (Uncertain) outs[1], (double[]) outs[2])"
    assert len(letters) == 1, codes
    t = OUT_JAVA[letters[0]]
    return t, f"({t}) outs[0]" if t not in ("double", "long", "int", "boolean") else f"({ {'double': 'Double', 'long': 'Long', 'int': 'Integer', 'boolean': 'Boolean'}[t] }) outs[0]"


def build():
    funcs = gen_wasm.parse_header()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    methods = []
    rows = []
    for sym, params in sorted(funcs.items()):
        base = sym.removeprefix("rm_circuits_")
        entry = table[camel(base)]
        is_prop = base.endswith("_propagate")
        group = next((a["count"] for a in entry["args"] if a["t"] == "group"), 0)
        ins = inputs(base, params, group, is_prop)
        codes = out_spec(entry["outs"])
        rtype, rexpr = java_return(codes)
        jname = camel(base)
        plain = base.removesuffix("_u").removesuffix("_propagate")
        fields = spec_fields(plain)
        java_params = []
        spec_in = []
        for code, name in ins:
            if code == "G":
                java_params += ["double[] values", "double[] stdDevs", "double[][] correlation"]
                spec_in.append(f"G:{name}")
            else:
                java_params.append(f"{IN_JAVA[code]} {name}")
                spec_in.append(f"{code}:{name}")
        doc = []
        if base.endswith("_u"):
            doc.append(f"Like {{@link #{camel(plain)}}}, but each input is a {{@link Measured}} number and the result has a spread.")
        elif is_prop:
            doc.append(f"Like {{@link #{camel(plain)}}}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.")
        else:
            doc.append(f"Calls {{@code {base}}} of the C library.")
        if "units" in fields:
            doc.append(f"Units: {html.escape(fields['units'].replace('->', 'to'))}.")
        if "valid_range" in fields:
            doc.append(f"Valid input: {html.escape(fields['valid_range'])}.")
        lines = ["    /**"]
        lines += [f"     * {d}" for d in doc]
        lines.append("     *")
        for code, name in ins:
            if code == "G":
                lines += ["     * @param values one number for each input",
                          "     * @param stdDevs the standard deviation of each input",
                          "     * @param correlation a square matrix with one row for each input, or null for independent inputs"]
            else:
                lines.append(f"     * @param {name} the input {name}")
        lines.append(f"     * @return {OUT_DOC[rtype]}")
        lines.append("     * @throws CircuitsException when the library rejects an input")
        lines.append("     */")
        lines.append(f"    public static {rtype} {jname}({', '.join(java_params)}) {{")
        argnames = []
        for code, name in ins:
            argnames += ["values", "stdDevs", "correlation"] if code == "G" else [name]
        call = f'Native.call("{base}", "{" ".join(spec_in)}", "{" ".join(codes)}"' + ", new Object[] {" + ", ".join(argnames) + "})"
        lines.append(f"        Object[] outs = {call};")
        lines.append(f"        return {rexpr};")
        lines.append("    }")
        methods.append("\n".join(lines))
        shown = ", ".join(a if True else a for a in argnames)
        units = fields.get("units", "").replace("|", "/")
        rows.append(f"| `{jname}({', '.join(j.split(' ', 1)[0] + ' ' + j.split(' ', 1)[1] for j in java_params)})` | `{rtype}` | {units} |")
    java = ("package com.ricemath.circuits;\n\n"
            "/**\n * All functions of the library, one static method for each function of the C library.\n"
            " * Written by java/gen/gen_java.py from the header of the C library. Do not edit by hand.\n"
            " *\n * <p>Each method may be called from several threads at the same time.\n */\n"
            "public final class Circuits {\n    private Circuits() { }\n\n" + "\n\n".join(methods) + "\n}\n")
    table_md = "\n".join(["| Method | Result | Units |", "| --- | --- | --- |"] + rows)
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    return {TARGET: java, README: before + BEGIN + "\n" + table_md + "\n" + END + after}


def main():
    files = build()
    if "--check" in sys.argv:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"{path.relative_to(ROOT)} differs from java/gen/gen_java.py output: run python3 -I java/gen/gen_java.py")
        print(f"java files: up to date ({len(files)} files)")
        return
    for path, text in files.items():
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
