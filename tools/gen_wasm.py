"""Writes wasm/js/signatures.js and wasm/js/index.d.ts from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_wasm.py [--check]   (--check fails when a committed file differs)
It also writes the function list of wasm/js/README.md between the two marker lines.
"""
import csv
import json
import re
import sys
from copy import deepcopy
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
LIB = ROOT / "capi" / "src" / "lib.rs"
JS = ROOT / "wasm" / "js"
README = JS / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_wasm.py) -->"
END = "<!-- functions:end -->"

SCALAR = {"double": "f64", "int32_t": "i32", "uint32_t": "u32", "uint64_t": "u64", "size_t": "usize",
          "rm_circuits_measured_t": "measured", "int64_t": "i64", "rm_ratio": "ratio"}
ARRAY = {"double": "f64s", "uint64_t": "u64s", "int32_t": "colors", "rm_circuits_measured_t": "measureds",
         "uint8_t": "text", "int64_t": "i64s", "rm_ratio": "ratios"}
OUT = {"double": "f64", "uint32_t": "u32", "uint64_t": "u64", "int32_t": "i32", "uint16_t": "u16s",
       "rm_circuits_measured_t": "measured", "rm_circuits_uncertain_t": "uncertain",
       "rm_circuits_astable555_t": "astable", "rm_circuits_impedance_t": "impedance",
       "rm_circuits_pair_t": "pair", "rm_circuits_resistor_colors_t": "rcolors",
       "rm_circuits_led_resistor_choice_t": "ledchoice", "rm_circuits_wire_voltage_drop_t": "wiredrop",
       "rm_circuits_divider_choice_t": "dividerchoice", "rm_ratio": "ratio"}
TS = {"f64": "number", "i32": "number", "u32": "number", "usize": "number", "u64": "bigint",
      "measured": "Measured", "series": "Series", "f64s": "ArrayLike<number>", "u64s": "ArrayLike<bigint>",
      "measureds": "Measured[]", "colors": "Color[]", "text": "string", "group": "PropagateInput",
      "bool": "boolean", "uncertain": "Uncertain", "astable": "Astable555", "impedance": "Impedance",
      "pair": "ResistorPair", "rcolors": "ResistorColors", "ledchoice": "LedResistorChoice",
      "wiredrop": "WireVoltageDrop", "dividerchoice": "DividerChoice", "u16s": "number[]",
      "f64sOut": "number[]", "uncertains": "Uncertain[]", "batchOut": "Float64Array",
      "i64": "bigint", "i64s": "ArrayLike<bigint>", "ratio": "RatioInput",
      "ratios": "ArrayLike<RatioInput>"}


def camel(name):
    head, *rest = name.split("_")
    return head + "".join(p.capitalize() for p in rest)


def multi_sizes():
    """symbol -> (outputs m, inputs n) of the `multi!` functions of capi/src/lib.rs."""
    src = " ".join(LIB.read_text(encoding="utf-8").split())
    sizes = {}
    for m in re.finditer(r"multi!\( ?(rm_circuits_\w+), \w+, (rm_circuits_\w+), \w+, (\d+), (\d+),", src):
        for sym in m.group(1, 2):
            sizes[sym] = (int(m.group(3)), int(m.group(4)))
    return sizes


def parse_header(*, forms=False, include_batch=False):
    funcs = {}
    text = HEADER.read_text(encoding="utf-8")
    if include_batch:
        text += "\n" + (HEADER.parent / "ricemath_circuits_batch.h").read_text(encoding="utf-8")
    for m in re.finditer(r"^int32_t (rm_circuits_\w+)\((.*)\);$", text, re.MULTILINE):
        if not forms and m.group(1).endswith(("_f32", "_ratio", "_i64")) and (m.group(1)).rsplit("_", 1)[0] + "(" in text:
            continue  # Number forms are supplied by each language task.
        params = []
        for part in m.group(2).split(", "):
            const = part.startswith("const ")
            part = part.removeprefix("const ")
            ctype, _, name = part.rpartition(" ")
            ptr = name.startswith("*") or ctype.endswith("*")
            ctype = ctype.rstrip("*").strip()
            params.append((name.lstrip("*"), ctype, ptr, const))
        funcs[m.group(1)] = params[:-1]  # the last one is the detail
    return funcs


def output_signature(sym, name, ctype, n, sizes):
    """Return an output descriptor and the number of following ABI slots to skip."""
    base = re.sub(r"_(f32|ratio|i64)$", "", sym.removeprefix("rm_circuits_"))
    kind = OUT[ctype]
    out = {"n": camel(name), "t": kind}
    if name == "colors" or (name == "out" and ctype == "int32_t" and "color_code" in base):
        return {"n": "colors", "t": "colors", "count": "bands"}, 0
    if name == "out" and base == "is_e_series":
        out["t"] = "bool"
    elif name == "out" and base in ("delta_to_wye", "wye_to_delta"):
        out = {"n": "out", "t": "f64sOut", "count": 3}
    elif name == "gradient":
        out = {"n": "gradient", "t": "f64sOut", "count": n}
    elif name == "jacobian":
        out = {"n": "jacobian", "t": "f64sOut", "count": sizes[sym][0] * n}
    elif kind == "uncertain" and sym in sizes:
        out["count"] = sizes[sym][0]
        out["t"] = "uncertains"
    elif base == "e_series_values":
        return {"n": "values", "t": "u16s"}, 2
    return out, 0


def signature(sym, params, funcs, sizes):
    """Returns (args, outs) for one export."""
    base = re.sub(r"_(f32|ratio|i64)$", "", sym.removeprefix("rm_circuits_"))
    args, outs = [], []
    if base.endswith("_batch"):
        args = [{"n": camel(name), "t": "f64s"}
                for name, _ctype, ptr, const in params if ptr and const]
        return [*args, {"n": "out", "t": "batchOut"}], []
    is_prop = sym.endswith("_propagate")
    n = 0
    if is_prop:
        sibling = funcs[sym.removesuffix("_propagate") + "_u"]
        n = sum(1 for _, t, p, _c in sibling if t == "rm_circuits_measured_t" and not p)
    i = 0
    while i < len(params):
        name, ctype, ptr, const = params[i]
        js = camel(name)
        if ptr and const and is_prop and name in ("values", "std_devs", "correlation"):
            if not any(a["t"] == "group" for a in args):
                args.append({"n": "input", "t": "group", "count": n})
        elif ptr and const:
            kind = ARRAY[ctype]
            args.append({"n": "text" if kind == "text" else js, "t": kind})
            i += 1  # the length
        elif not ptr:
            kind = "series" if name == "series" else SCALAR[ctype]
            args.append({"n": js, "t": kind})
        else:
            out, skip = output_signature(sym, name, ctype, n, sizes)
            outs.append(out)
            i += skip
        i += 1
    group = [a for a in args if a["t"] == "group"]
    args = [a for a in args if a["t"] != "group"] + group
    if is_prop or len(outs) > 1:
        outs = [{**o, "n": "result"} if o["n"] == "out" else o for o in outs]
    return args, outs


def build_signatures(funcs, sizes):
    table = {}
    for sym, params in sorted(funcs.items()):
        name = camel(sym.removeprefix("rm_circuits_"))
        args, outs = signature(sym, params, funcs, sizes)
        table[name] = {"sym": sym, "args": args, "outs": outs}
        if sym.endswith("_batch"):
            table[name]["batch"] = True
    return table


def ts_out(outs):
    if not outs:
        return "void"
    def one(o):
        t = o["t"]
        if o["t"] == "colors":
            return "Color[]"
        return "Ratio" if t == "ratio" else TS[t]
    if len(outs) == 1:
        return one(outs[0])
    return "{ " + "; ".join(f"{o['n']}: {one(o)}" for o in outs) + " }"


DTS_HEAD = """// @generated index.d.ts: types of @ricemath/circuits. Written by tools/gen_wasm.py. Do not edit by hand.

export type Series = "E3" | "E6" | "E12" | "E24" | "E48" | "E96" | "E192";
export type Color =
  | "black" | "brown" | "red" | "orange" | "yellow" | "green" | "blue" | "violet" | "grey" | "white"
  | "gold" | "silver" | "none";
export type ErrorKind = "invalid" | "length" | "overflow" | "null" | "internal";

/** A value with its standard deviation. */
export interface Ratio { num: bigint; den: bigint }
export type RatioInput = bigint | Ratio;

export interface Measured { value: number; stdDev: number }
/** A result with its standard deviation and a warning. */
export interface Uncertain { value: number; stdDev: number; warning: "none" | "nearLimit" | "outsideCalibration" }
/** Inputs of a `...Propagate` function: values, standard deviations and an optional row-by-row correlation matrix. */
export interface PropagateInput {
  values: ArrayLike<number>;
  stdDevs: ArrayLike<number>;
  correlation?: ArrayLike<number> | null;
}
export interface Astable555 { timeHighS: number; timeLowS: number; periodS: number; frequencyHz: number; duty: number }
/** The answer of `ledResistorFromESeries`. */
export interface LedResistorChoice { exactOhm: number; resistorOhm: number; realCurrentA: number; resistorPowerW: number; ledPowerW: number; supplyPowerW: number; efficiency: number }
/** The answer of `wireVoltageDrop`. */
export interface DividerChoice { rTop: number; rBottom: number; realVOut: number; errorPercent: number; currentA: number; powerTopW: number; powerBottomW: number; sourceResistanceOhm: number }
export interface WireVoltageDrop { resistanceOhm: number; dropV: number; dropPercent: number; loadVoltageV: number; lossW: number }
export interface Impedance { real: number; imag: number; magnitude: number; phaseRad: number }
export interface ResistorPair { kind: "single" | "series" | "parallel"; first: number; second: number; value: number }
export interface ResistorColors { value: number; tolerancePercent: number; tempCoeffPpm: number | null }

/** The error of every function: the kind, the name of the argument and the reason. */
export class CircuitsError extends Error {
  readonly kind: ErrorKind;
  readonly argument: string;
  readonly reason: string;
  readonly status: number;
  /** First invalid row for a batch call, or null for a batch shape error. */
  readonly index?: number | null;
}

/** The wasm file of the package, as bytes. */
export type WasmSource = BufferSource | WebAssembly.Module;

/** Starts the adjacent module, or uses supplied bytes or a compiled WebAssembly.Module. */
export function init(source?: WasmSource): Promise<void>;
/** Alias of init. Call once before the functions. */
export { init as load };
/** Bytes of work memory given out and not given back. Zero between calls. */
export function liveBytes(): number;
"""


def build_dts(table):
    lines = [DTS_HEAD]
    for name, sig in table.items():
        params = []
        for a in sig["args"]:
            t = TS[a["t"]]
            params.append(f"{a['n']}: {t}")
        lines.append(f"export function {name}({', '.join(params)}): {ts_out(sig['outs'])};")
    return "\n".join(lines) + "\n"


def readme_functions(table):
    rows = ["| Function | Arguments | Result |", "| --- | --- | --- |"]
    for name, sig in table.items():
        if "form" in sig:
            continue
        args = ", ".join(a["n"] for a in sig["args"])
        res = ts_out(sig["outs"]).replace("|", "\\|")
        rows.append(f"| `{name}` | `{args}` | `{res}` |")
    return "\n".join(rows)


def add_forms(table, funcs):
    """Generate the forms present in the shared index, retaining the plain signatures."""
    header = parse_header(forms=True)
    with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as source:
        rows = list(csv.DictReader(source, delimiter="\t"))
    for row in rows:
        base = camel(row["function"])
        for column, ending in (("f32", "F32"), ("ratio", "Ratio"), ("integer", "I64")):
            if row[column] == "-":
                continue
            suffix = {"f32": "f32", "ratio": "ratio", "integer": "i64"}[column]
            sym = "rm_circuits_" + row["function"] + "_" + suffix
            if sym not in header:
                msg = f"no C form for {sym}"
                raise ValueError(msg)
            if column == "f32":
                sig = deepcopy(table[base])
                sig["plain"] = deepcopy(table[base])
            else:
                args, outs = signature(sym, header[sym], funcs, {})
                sig = {"args": args, "outs": outs}
            sig.update(sym=sym, form=suffix, base=base)
            table[base + ending] = sig


def build():
    funcs = parse_header(include_batch=True)
    table = build_signatures(funcs, multi_sizes())
    add_forms(table, funcs)
    js = ("// @generated signatures.js: the call table of @ricemath/circuits. Written by tools/gen_wasm.py. Do not edit by hand.\n"
          "export const signatures = " + json.dumps(table, indent=1) + ";\n")
    fns = ("// @generated functions.js: one exported function for each export of the wasm file. Written by tools/gen_wasm.py.\n"
           "// Do not edit by hand.\nimport { call } from \"./core.js\";\nimport { signatures } from \"./signatures.js\";\n\n")
    fns += "".join(f"export const {n} = (...given) => call(signatures.{n}, given);\n"
                   for n in table if n != "eSeriesValues")
    files = {JS / "functions.js": fns, JS / "signatures.js": js, JS / "index.d.ts": build_dts(table)}
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    head, _, rest = readme.partition(BEGIN)
    _, _, tail = rest.partition(END)
    files[README] = head + BEGIN + "\n" + readme_functions(table) + "\n" + END + tail
    return files


def main():
    files = build()
    if "--check" in sys.argv:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"{path.relative_to(ROOT)} differs from tools/gen_wasm.py output: run python3 -I tools/gen_wasm.py")
        print(f"wasm package files: up to date ({len(files)} files)")
        return
    for path, text in files.items():
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
