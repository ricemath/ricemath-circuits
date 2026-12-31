"""Writes capi/include/ricemath_circuits.h from the exports in capi/src/lib.rs.

Usage: python3 -I tools/gen_capi.py [--check]   (--check fails when the committed header differs)
"""
import re
import sys
from itertools import starmap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "capi" / "src" / "lib.rs"
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
BATCH_HEADER = HEADER.with_name("ricemath_circuits_batch.h")

STRUCTS = {
    "RmCircuitsDetail": "rm_circuits_detail_t",
    "RmCircuitsMeasured": "rm_circuits_measured_t",
    "RmCircuitsUncertain": "rm_circuits_uncertain_t",
    "RmCircuitsAstable555": "rm_circuits_astable555_t",
    "RmCircuitsLedResistorChoice": "rm_circuits_led_resistor_choice_t",
    "RmCircuitsDividerChoice": "rm_circuits_divider_choice_t",
    "RmCircuitsWireVoltageDrop": "rm_circuits_wire_voltage_drop_t",
    "RmCircuitsImpedance": "rm_circuits_impedance_t",
    "RmCircuitsPair": "rm_circuits_pair_t",
    "RmCircuitsResistorColors": "rm_circuits_resistor_colors_t",
}
PRIM = {"f64": "double", "i32": "int32_t", "u32": "uint32_t", "u64": "uint64_t", "u16": "uint16_t",
        "u8": "uint8_t", "usize": "size_t"}


def ctype(t):
    t = t.strip()
    m = re.fullmatch(r"\*(const|mut) (.+)", t)
    if m:
        inner = ctype(m.group(2))
        return f"const {inner} *" if m.group(1) == "const" else f"{inner} *"
    return STRUCTS.get(t) or PRIM[t]


def decl(name, params):
    """params: list of (name, rust type). Always returns int32_t."""
    args = ", ".join(f"{ctype(t)}{'' if ctype(t).endswith('*') else ' '}{n}" for n, t in params)
    return f"int32_t {name}({args});"


def parse_params(text):
    out = []
    for part in re.split(r",\s*(?![^<>]*>)", " ".join(text.split())):
        part = part.strip()
        if part:
            n, t = part.split(":", 1)
            out.append((n.strip(), t.strip()))
    return out


DETAIL = ("detail", "*mut RmCircuitsDetail")


def flat(src):
    """One line per item: rustfmt may wrap a macro call over several lines."""
    src = " ".join(src.split())
    src = re.sub(r",\s*([\)\]])", r"\1", src)
    src = re.sub(r"([\(\[])\s+", r"\1", src)
    src = re.sub(r"\s+([\)\]])", r"\1", src)
    return re.sub(r"(?<![\w!])(\w+!\()", r"\n\1", src)


def exports(src):
    found = []
    src = flat(src)
    for m in re.finditer(r'pub unsafe extern "C" fn (rm_circuits_\w+)\((.*?)\) -> i32', src, re.DOTALL):
        found.append((m.group(1), parse_params(m.group(2))))
    for m in re.finditer(r"^scalar!\((rm_circuits_\w+), (\w+), (rm_circuits_\w+), \w+, (rm_circuits_\w+), \w+, "
                         r"(\d+), \[([^\]]*)\]\);", src, re.MULTILINE):
        cp, _, cu, cg, _n, args = m.groups()
        args = [a.strip() for a in args.split(",")]
        found.append((cp, [(a, "f64") for a in args] + [("out", "*mut f64"), DETAIL]))
        found.append((cu, [(a, "RmCircuitsMeasured") for a in args] + [("out", "*mut RmCircuitsUncertain"), DETAIL]))
        found.append((cg, [("values", "*const f64"), ("std_devs", "*const f64"), ("correlation", "*const f64"),
                           ("out", "*mut RmCircuitsUncertain"), ("gradient", "*mut f64"), DETAIL]))
    for m in re.finditer(r"^one_out!\((rm_circuits_\w+), \w+, \[([^\]]*)\]\);", src, re.MULTILINE):
        found.append((m.group(1), parse_params(m.group(2)) + [("out", "*mut f64"), DETAIL]))
    for m in re.finditer(r"^slice_fn!\((rm_circuits_\w+), \w+, (rm_circuits_\w+), \w+\);", src, re.MULTILINE):
        found.append((m.group(1), [("values", "*const f64"), ("len", "usize"), ("out", "*mut f64"), DETAIL]))
        found.append((m.group(2), [("values", "*const RmCircuitsMeasured"), ("len", "usize"),
                                   ("out", "*mut RmCircuitsUncertain"), DETAIL]))
    for m in re.finditer(r"^series_fn!\((rm_circuits_\w+), \w+\);", src, re.MULTILINE):
        found.append((m.group(1), [("value", "f64"), ("series", "i32"), ("out", "*mut f64"), DETAIL]))
    for m in re.finditer(r"^triple_fn!\((rm_circuits_\w+), \w+, \[(\w+), (\w+), (\w+)\]\);", src, re.MULTILINE):
        found.append((m.group(1), [(g, "f64") for g in m.groups()[1:4]] + [("out", "*mut f64"), DETAIL]))
    for m in re.finditer(r"^impedance_fn!\((rm_circuits_\w+), \w+\);", src, re.MULTILINE):
        found.append((m.group(1), [("frequency_hz", "f64"), ("r", "f64"), ("inductance_h", "f64"),
                                   ("capacitance_f", "f64"), ("out", "*mut RmCircuitsImpedance"), DETAIL]))
    for m in re.finditer(r"^multi!\((rm_circuits_\w+), \w+, (rm_circuits_\w+), \w+, (\d+), (\d+), \[([^\]]*)\]\);", src, re.MULTILINE):
        cu, cg, _, _, args = m.groups()
        args = [a.strip() for a in args.split(",")]
        found.append((cu, [(a, "RmCircuitsMeasured") for a in args] + [("out", "*mut RmCircuitsUncertain"), DETAIL]))
        found.append((cg, [("values", "*const f64"), ("std_devs", "*const f64"), ("correlation", "*const f64"),
                           ("out", "*mut RmCircuitsUncertain"), ("jacobian", "*mut f64"), DETAIL]))
    for m in re.finditer(r"^series_u!\((rm_circuits_\w+), \w+, (rm_circuits_\w+), \w+\);", src, re.MULTILINE):
        found.append((m.group(1), [("value", "RmCircuitsMeasured"), ("series", "i32"),
                                   ("out", "*mut RmCircuitsUncertain"), DETAIL]))
        found.append((m.group(2), [("values", "*const f64"), ("std_devs", "*const f64"), ("correlation", "*const f64"),
                                   ("series", "i32"), ("out", "*mut RmCircuitsUncertain"), ("gradient", "*mut f64"),
                                   DETAIL]))
    return sorted(found)


PROLOGUE = """/* ricemath_circuits.h: C interface of ricemath-circuits.
 * Written by tools/gen_capi.py from capi/src/lib.rs. Do not edit by hand.
 *
 * Every function returns a status: 0 on success, else one of the RM_CIRCUITS_* kinds.
 * The last argument is an optional detail (may be NULL). On an error the outputs are unchanged, except for batch calls (see batch header).
 */
#ifndef RICEMATH_CIRCUITS_H
#define RICEMATH_CIRCUITS_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define RM_CIRCUITS_OK 0
#define RM_CIRCUITS_INVALID 1
#define RM_CIRCUITS_LENGTH 2
#define RM_CIRCUITS_OVERFLOW 3
#define RM_CIRCUITS_NULL 4
#define RM_CIRCUITS_INTERNAL 5

typedef struct { int32_t kind; char argument[32]; char reason[96]; } rm_circuits_detail_t;
typedef struct { double value; double std_dev; } rm_circuits_measured_t;
/* warning: 0 none, 1 near limit, 2 outside calibration */
typedef struct { double value; double std_dev; int32_t warning; } rm_circuits_uncertain_t;
typedef struct { double time_high_s; double time_low_s; double period_s; double frequency_hz; double duty; } rm_circuits_astable555_t;
typedef struct { double exact_ohm; double resistor_ohm; double real_current_a; double resistor_power_w; double led_power_w; double supply_power_w; double efficiency; } rm_circuits_led_resistor_choice_t;
typedef struct { double r_top; double r_bottom; double real_v_out; double error_percent; double current_a; double power_top_w; double power_bottom_w; double source_resistance_ohm; } rm_circuits_divider_choice_t;
typedef struct { double resistance_ohm; double drop_v; double drop_percent; double load_voltage_v; double loss_w; } rm_circuits_wire_voltage_drop_t;
typedef struct { double real; double imag; double magnitude; double phase_rad; } rm_circuits_impedance_t;
/* kind: 0 single, 1 series, 2 parallel */
typedef struct { int32_t kind; double first; double second; double value; } rm_circuits_pair_t;
typedef struct { double value; double tolerance_percent; int32_t has_temp_coeff; double temp_coeff_ppm; } rm_circuits_resistor_colors_t;

"""


def build():
    src = SRC.read_text(encoding="utf-8")
    lines = list(starmap(decl, exports(src)))
    return (PROLOGUE + "\n".join(lines)
            + '\n\n#ifdef __cplusplus\n}\n#endif\n\n#include "ricemath_circuits_batch.h"\n\n#endif\n')


CALLS = ROOT / "capi" / "tests" / "smoke_calls.h"


def default(ctype_text):
    if "rm_circuits_measured_t" in ctype_text and "*" not in ctype_text:
        return "(rm_circuits_measured_t){1.0, 0.0}"
    if "*" in ctype_text:
        return "NULL"
    return "1"


def build_calls():
    """One call per export with every pointer NULL: each must answer RM_CIRCUITS_NULL."""
    src = SRC.read_text(encoding="utf-8")
    lines = ["/* Written by tools/gen_capi.py. Do not edit by hand. */"]
    for name, params in exports(src):
        args = ", ".join(default(ctype(t)) for _, t in params)
        lines.append(f"CALL_NULL({name}({args}));")
    return "\n".join(lines) + "\n"



def build_batch():
    src = flat((ROOT / "capi/src/batch.rs").read_text(encoding="utf-8"))
    lines = []
    for match in re.finditer(r"^batch!\((rm_circuits_\w+), \w+, \[(.*?)\]\);", src, re.MULTILINE):
        params = []
        for name, length in re.findall(r"\((\w+), (\w+)\)", match[2]):
            params += [(name, "*const f64"), (length, "usize")]
        params += [("out", "*mut f64"), ("out_len", "usize"), ("first_error", "*mut usize"), DETAIL]
        lines.append(decl(match[1], params))
    return ("/* Written by tools/gen_capi.py. Do not edit by hand.\n"
            " * All pointers must be aligned and valid, including empty arrays.\n"
            " * Output, first_error and detail must be disjoint from each other and all inputs.\n"
            " * Length errors leave output unchanged. Otherwise all rows are written; invalid rows get NaN.\n"
            " * Return status/detail describe the first invalid row. first_error receives its index,\n"
            " * or SIZE_MAX for success and length errors. Null/oversized arguments leave it unchanged.\n"
            " */\n#ifndef RICEMATH_CIRCUITS_BATCH_H\n#define RICEMATH_CIRCUITS_BATCH_H\n"
            '#include "ricemath_circuits.h"\n#ifdef __cplusplus\nextern "C" {\n#endif\n'
            + "\n".join(lines) + "\n#ifdef __cplusplus\n}\n#endif\n#endif\n")


def main():
    text = build()
    calls = build_calls()
    batch = build_batch()
    if "--check" in sys.argv:
        current = HEADER.read_text(encoding="utf-8") if HEADER.exists() else ""
        old = CALLS.read_text(encoding="utf-8") if CALLS.exists() else ""
        old_batch = BATCH_HEADER.read_text(encoding="utf-8") if BATCH_HEADER.exists() else ""
        if current != text or old != calls or old_batch != batch:
            sys.exit("capi header differs from tools/gen_capi.py output: run python3 -I tools/gen_capi.py")
        print(f"capi header: up to date ({text.count(chr(10))} lines)")
        return
    HEADER.write_text(text, encoding="utf-8")
    CALLS.write_text(calls, encoding="utf-8")
    BATCH_HEADER.write_text(batch, encoding="utf-8")


main()
