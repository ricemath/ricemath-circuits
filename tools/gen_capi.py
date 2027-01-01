"""Writes capi/include/ricemath_circuits.h from the exports in capi/src/lib.rs.

Usage: python3 -I tools/gen_capi.py [--check]   (--check fails when the committed header differs)
"""
import csv
import re
import shutil
import struct
import subprocess
import sys
from fractions import Fraction
from itertools import starmap
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "capi" / "src" / "lib.rs"
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
BATCH_HEADER = HEADER.with_name("ricemath_circuits_batch.h")

STRUCTS = {
    "RmRatio": "rm_ratio",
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
PRIM = {"f32": "float", "i64": "int64_t", "f64": "double", "i32": "int32_t", "u32": "uint32_t", "u64": "uint64_t", "u16": "uint16_t",
        "u8": "uint8_t", "usize": "size_t"}


STRUCTS.update({k + "F32": v.removesuffix("_t") + "_f32_t" for k, v in list(STRUCTS.items()) if k not in ("RmRatio", "RmCircuitsDetail")})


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


PROLOGUE = """/* @generated ricemath_circuits.h: C interface of ricemath-circuits.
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

typedef struct rm_ratio { int64_t num; int64_t den; } rm_ratio;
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
    lines = list(starmap(decl, exports(src) + exports(forms_text())))
    return PROLOGUE + single_header() + "\n".join(lines) + "\n\n#ifdef __cplusplus\n}\n#endif\n\n#endif\n"


CALLS = ROOT / "capi" / "tests" / "smoke_calls.h"


def default(ctype_text):
    if ctype_text == "rm_ratio":
        return "(rm_ratio){1, 1}"
    if "rm_circuits_measured_t" in ctype_text and "*" not in ctype_text:
        return "(rm_circuits_measured_t){1.0, 0.0}"
    if "*" in ctype_text:
        return "NULL"
    return "1"


def build_calls():
    """One call per export with every pointer NULL: each must answer RM_CIRCUITS_NULL."""
    src = SRC.read_text(encoding="utf-8")
    lines = ["/* @generated by tools/gen_capi.py. Do not edit by hand. */"]
    for name, params in exports(src) + exports(forms_text()):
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
    check = "--check" in sys.argv
    write_examples(check, ROOT / "capi/src/number_forms.rs", forms_text())
    write_examples(check, ROOT / "capi/tests/number_form_examples.rs", example_tests())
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




def index_rows():
    """Read the authoritative forms and examples."""
    with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as stream:
        return list(csv.DictReader(stream, delimiter="\t", quoting=csv.QUOTE_NONE))


def structs():
    """Read the existing C record layouts for single precision outputs."""
    found = {}
    for fields, name in re.findall(r"typedef struct \{ ([^}]+) \} (\w+);", PROLOGUE):
        if "char " not in fields:
            found[name] = [tuple(field.strip().split()) for field in fields.split(";") if field.strip()]
    return found


def form_params(params, form, exact):
    """Replace real inputs and outputs, keeping the C calling pattern."""
    out = []
    for name, type_ in params:
        if type_ == "f64":
            type_ = {"f32": "f32", "ratio": "RmRatio", "i64": "i64"}[form]
        elif type_ == "*const f64":
            type_ = "*const " + {"f32": "f32", "ratio": "RmRatio", "i64": "i64"}[form]
        elif type_ == "*mut f64":
            type_ = "*mut " + ("f32" if form == "f32" else "RmRatio" if exact else "f64")
        elif form == "f32" and type_.startswith("*mut RmCircuits") and name != "detail":
            type_ += "F32"
        out.append((name, type_))
    return out


def choices():
    """Select forms that the existing binding can carry."""
    plain = dict(exports(SRC.read_text(encoding="utf-8")))
    batch_header = build_batch()
    for row in index_rows():
        name = "rm_circuits_" + row["function"]
        if name not in plain:
            # Validate batch-only rows against their own ABI before omitting number forms.
            if (f"int32_t {name}(" in batch_header
                    and all(row[column] == "-" for column in ("f32", "ratio", "integer"))):
                continue
            sys.exit(f"no plain C export for {name}")
        for form, column in (("f32", "f32"), ("ratio", "ratio"), ("i64", "integer")):
            if row[column] != "-":
                yield row, name, plain[name], form


def single_header():
    """Declare records whose real fields use float."""
    return "\n".join("typedef struct { " + " ".join(("float" if t == "double" else t) + " " + n + ";" for t, n in fields) + " } " + name.removesuffix("_t") + "_f32_t;" for name, fields in structs().items()) + "\n\n"


def wrapper_inputs(params, form, exact):
    """Stage the real inputs without heap allocation."""
    lines = []
    args = []
    for n, t in params:
        if n == "detail" or t.startswith("*mut "):
            continue
        if t == "f64":
            convert = f"f64::from({n})" if form == "f32" else f'{n}.pair("{n}")?' if form == "ratio" and exact else n if exact else f'ratio_real({n}, "{n}")?' if form == "ratio" else f'integer_real({n}, "{n}")?'
            args.append(convert)
        elif t == "*const f64":
            lines += [f'        let {n}_input = input({n}, len, "{n}")?;',
                      "        let mut work = [0.0; 64];",
                      '        if len > work.len() { return Err(Fail { kind: STATUS_LENGTH, argument: "len", reason: "number forms accept at most 64 items" }); }',
                      f"        for (to, from) in work.iter_mut().zip({n}_input) {{"]
            convert = "f64::from(*from)" if form == "f32" else f'{"ratio" if form == "ratio" else "integer"}_real(*from, "{n}")?'
            lines += [f"            *to = {convert};", "        }"]
            args.append("work.as_ptr()")
        else:
            args.append(n)
    return args, lines


def single_structs():
    """Generate single precision record layouts."""
    lines = []
    for rust, c in STRUCTS.items():
        if rust.endswith("F32"):
            fields = structs()[c.removesuffix("_f32_t") + "_t"]
            body = "\n".join("/// " + n.replace("_", " ").capitalize() + ".\npub " + n + ": " + ("f32" if t == "double" else "i32") + "," for t, n in fields)
            lines += [f"/// Single precision layout of `{rust.removesuffix('F32')}`.",
                      "#[repr(C)]", "#[derive(Clone, Copy, Debug)]", f"pub struct {rust} {{\n{body}\n}}"]
    return lines


def output_params(params):
    """Return the output names and element types, excluding error details."""
    return [(n, t.removeprefix("*mut ")) for n, t in params
            if t.startswith("*mut ") and n != "detail"]


def output_count(function):
    """Return the storage capacity required by the existing C binding."""
    if function in ("delta_to_wye", "wye_to_delta"):
        return 3
    return 5 if function == "resistor_color_code" else 1


def output_init(type_):
    """Initialize an output without reading caller memory."""
    if type_ == "RmRatio":
        return "RmRatio { num: 0, den: 1 }"
    if type_ in STRUCTS:
        fields = structs()[STRUCTS[type_].replace("_f32_t", "_t")]
        body = ", ".join(field + ": " + ("0.0" if typ == "double" else "0")
                         for typ, field in fields)
        return type_ + " { " + body + " }"
    return "0.0" if type_ in ("f32", "f64") else "0"


def single_output(name, type_, count):
    """Convert one staged output to single precision before writing it."""
    if type_ == "f64":
        return [f"        let mut {name}_single = [0.0_f32; {count}];",
                f"        for (to, from) in {name}_single.iter_mut().zip({name}_value) {{ *to = single(from)?; }}"]
    if type_ in STRUCTS:
        fields = structs()[STRUCTS[type_]]
        body = ", ".join(f"{field}: " + (f"single(value.{field})?" if typ == "double" else f"value.{field}")
                         for typ, field in fields)
        return [f"        let value = {name}_value[0];",
                f"        let {name}_single = [{type_}F32 {{ {body} }}];"]
    return []


def plain_wrapper(row, name, outputs, form, args):
    """Stage, call and convert the plain C outputs as one atomic operation."""
    lines = []
    count = output_count(row["function"])
    for n, t in outputs:
        lines.append(f"        let mut {n}_value = [{output_init(t)}; {count}];")
        args.append(f"{n}_value.as_mut_ptr()")
    args.append("detail")
    lines += ["        // SAFETY: inputs were checked; outputs point to local storage; detail follows the C contract.",
              f'        let status = unsafe {{ {name}({", ".join(args)}) }};',
              '        if status != STATUS_OK { return Err(Fail { kind: status, argument: "input", reason: "plain function rejected the input" }); }']
    if form == "f32":
        for n, t in outputs:
            lines += single_output(n, t, count)
    for n, t in outputs:
        storage = f"{n}_single" if form == "f32" and (t == "f64" or t in STRUCTS) else f"{n}_value"
        length = "bands" if row["function"] == "resistor_color_code" else f"{storage}.len()"
        lines += ["        // SAFETY: the caller supplies enough writable output elements, as in the plain call.",
                  f"        unsafe {{ core::ptr::copy_nonoverlapping({storage}.as_ptr(), {n}, {length}); }}"]
    return [*lines, "        Ok(())"]


def form_wrapper(row, name, params, form):
    """Generate the boundary wrapper for a single indexed form."""
    exact = form != "f32" and row["ratio"] == "exact"
    signature = ", ".join(f"{n}: {t}" for n, t in form_params(params, form, exact))
    lines = [f"/// The `{form}` form of `{name}`.", "///", "/// # Safety",
             "/// Input pointers must cover their stated lengths; output pointers must be writable",
             "/// for the same element counts as the plain function. All pointers must be aligned",
             "/// and valid for their types. A non-null `detail` must be writable. Output buffers",
             "/// and error details must not overlap each other or input storage.",
             "#[unsafe(no_mangle)]", f'pub unsafe extern "C" fn {name}_{form}({signature}) -> i32 {{',
             "    guard(detail, || {"]
    outputs = output_params(params)
    lines += [f'        nn({n}.cast_const(), "{n}")?;' for n, _ in outputs]
    args, input_lines = wrapper_inputs(params, form, exact)
    lines += input_lines
    if exact:
        call = f'rc::{row["function"]}_ratio({", ".join(args)})?'
        lines += [f"        let value = {call};", "        let value = RmRatio::from_fraction(value)?;", '        put(out, value, "out")']
    else:
        lines += plain_wrapper(row, name, outputs, form, args)
    return [*lines, "    })", "}"]


def format_rust(text):
    """Format generated Rust, requiring an available formatter executable."""
    formatter = shutil.which("rustfmt")
    if formatter is None:
        sys.exit("gen_capi: rustfmt is required")
    # executable selects the resolved tool; argv[0] only names it.
    return subprocess.run(["/rustfmt", "--edition", "2024"], executable=formatter, input=text, text=True,
                          capture_output=True, check=True).stdout


def forms_text():
    """Generate each boundary wrapper; all arithmetic remains in the Rust library."""
    lines = ["// @generated by tools/gen_capi.py. Do not edit.", "", *single_structs()]
    for choice in choices():
        lines += form_wrapper(*choice)
    text = "\n".join(lines) + "\n"
    for old, new in (("ra_value", "first_output"), ("rb_value", "second_output"), ("ra_single", "first_single"), ("rb_single", "second_single")):
        text = text.replace(old, new)
    candidates = set(STRUCTS) | {"guard", "nn", "input", "put", "single", "ratio_real", "integer_real", "rc", "Fail", "STATUS_OK", "STATUS_LENGTH"} | {name for _, name, _, _ in choices()}
    used = sorted(word for word in candidates if re.search(r"\b" + word + r"\b", re.sub(r"///[^\n]*", "", text)) and not word.endswith("F32"))
    text = text.replace("\n\n", "\nuse super::{" + ", ".join(used) + "};\n", 1)
    return format_rust(text)


def example_arguments(row, params, form):
    """Translate an index example without inventing fixture values."""
    values = re.split(r",\s*(?![^\[]*\])", row["example"])
    args, plain, setup = [], [], []
    position = 0
    for name, type_ in params:
        if type_.startswith("*mut ") or name == "detail":
            continue
        if name == "len":
            args.append("values.len()")
            plain.append("values_plain.len()" if "values_plain" in " ".join(setup) else "values.len()")
            continue
        value = values[position].strip()
        position += 1
        if type_ == "*const u8":
            setup.append(f"let values = b{value};")
            args.append("values.as_ptr()")
            plain.append("values.as_ptr()")
        elif type_ == "*const f64":
            items = value.removeprefix("&[").removesuffix("]").split(",")
            pairs = [example_number(item, form) for item in items]
            setup += ["let values = [" + ", ".join(a for a, _ in pairs) + "];", "let values_plain = [" + ", ".join(b for _, b in pairs) + "];"]
            args.append("values.as_ptr()")
            plain.append("values_plain.as_ptr()")
        elif type_ == "f64":
            a, b = example_number(value, form)
            args.append(a)
            plain.append(b)
        else:
            value = "2" if value == "Series::E12" else "3" if value == "Series::E24" else value
            args.append(value)
            plain.append(value)
    return args, plain, setup


def example_number(text, form):
    """Keep ratio literals exact and round single precision inputs once."""
    value = Fraction(text.replace("_", ""))
    if form == "f32":
        bits = struct.unpack("!I", struct.pack("!f", float(value)))[0]
        number = f"f32::from_bits({bits:_})"
        return number, f"f64::from({number})"
    if form == "ratio":
        return f"RmRatio {{ num: {value.numerator:_}, den: {value.denominator:_} }}", f"f64::from_bits({struct.unpack("!Q", struct.pack("!d", float(value)))[0]:_})"
    return f"{value.numerator:_}_i64", f"f64::from_bits({struct.unpack("!Q", struct.pack("!d", float(value.numerator)))[0]:_})"


def output_checks(name, type_, form, exact):
    """Compare a generated output to its plain counterpart."""
    if type_ == "f64":
        expression = "ratio_value(*a)" if exact else "f64::from(*a)" if form == "f32" else "*a"
        return [f"for (a, b) in {name}_actual.iter().zip({name}_plain) {{ let a = {expression}; assert_close(a, b); }}"]
    if type_ not in STRUCTS:
        return [f"assert_eq!({name}_actual, {name}_plain);"]
    checks = [f"for (a, b) in {name}_actual.iter().zip({name}_plain) {{"]
    for field_type, field in structs()[STRUCTS[type_]]:
        if field_type == "double":
            expression = f"f64::from(a.{field})" if form == "f32" else f"a.{field}"
            checks.append(f"assert_close({expression}, b.{field});")
    return [*checks, "}"]


def example_outputs(choice, args, plain):
    """Declare test outputs and produce their comparison expressions."""
    row, _, params, form = choice
    exact = form != "f32" and row["ratio"] == "exact"
    lines, checks = [], []
    count = output_count(row["function"])
    for n, t in output_params(params):
        output_type = "RmRatio" if exact else "f32" if form == "f32" and t == "f64" else t + "F32" if form == "f32" and t in STRUCTS else t
        for local, typ in ((n + "_actual", output_type), (n + "_plain", t)):
            lines.append(f"let mut {local} = [{output_init(typ)}; {count}];")
        args.append(n + "_actual.as_mut_ptr()")
        plain.append(n + "_plain.as_mut_ptr()")
        checks += output_checks(n, t, form, exact)
    return lines, checks


def example_tests():
    """Exercise every export using its index example and plain counterpart."""
    lines = ["// @generated by tools/gen_capi.py. Do not edit.", "//! Calls every indexed form through the C boundary.", "use ricemath_circuits_capi as capi;", "use core::ptr;", '#[expect(clippy::cast_precision_loss, reason = "reference comparison rounds a ratio to double")]', "fn ratio_value(x: RmRatio) -> f64 { (x.num as f64) / (x.den as f64) }", "fn assert_close(a: f64, b: f64) { assert!((a - b).abs() <= b.abs().max(1.0) / 1e6); }"]
    for row, name, params, form in choices():
        args, plain, setup = example_arguments(row, params, form)
        outputs, checks = example_outputs((row, name, params, form), args, plain)
        prelude = ["#[test]", f"fn {row['function']}_{form}_example() {{", *setup, *outputs]
        args.append("ptr::null_mut()")
        plain.append("ptr::null_mut()")
        lines += [*prelude, "// SAFETY: inputs and outputs point to live local buffers of the required lengths.", f"let actual = unsafe {{ {name}_{form}({', '.join(args)}) }};", "// SAFETY: the same valid buffers and lengths are supplied to the plain call.", f"let expected = unsafe {{ {name}({', '.join(plain)}) }};", "assert_eq!(actual, expected);", "if actual == STATUS_OK {", *checks, "}", "}"]
        lines += rejection_tests((row, name, params, form), args, prelude)
    return format_rust(test_imports("\n".join(lines)))


def rejection_tests(choice, args, prelude):
    """Check zero denominators and unrepresentable integers at each real input."""
    row, name, params, form = choice
    lines = []
    if form == "f32":
        return lines
    for i, (n, t) in enumerate(params):
        if t not in ("f64", "*const f64"):
            continue
        tests = [("zero_denominator", "RmRatio { num: 1, den: 0 }")] if form == "ratio" else []
        if row["ratio"] != "exact":
            tests.append(("large_integer", "RmRatio { num: (1_i64 << 53) + 1, den: 1 }" if form == "ratio" else "(1_i64 << 53) + 1"))
        for label, value in tests:
            prefix = [line.replace("_example()", f"_{n}_{label}()") for line in prelude if "_plain" not in line]
            call = list(args)
            if t == "*const f64":
                call[i] = f"[{value}].as_ptr()"
                call[i + 1] = "1"
                prefix = [line for line in prefix if not line.startswith("let values =")]
            else:
                call[i] = value
            lines += prefix + ["// SAFETY: local buffers have sufficient capacity; invalid numbers are values, not pointers.", f"let status = unsafe {{ {name}_{form}({', '.join(call)}) }};", "assert_eq!(status, STATUS_INVALID);", "}"]
    return lines


def test_imports(text):
    """Import only names used by the generated test."""
    names = sorted(set(re.findall(r"\b(?:rm_circuits_\w+|Rm\w+|STATUS_\w+)\b", text)))
    return text.replace("use ricemath_circuits_capi as capi;", "use ricemath_circuits_capi::{" + ", ".join(names) + "};").replace("ra_actual", "first_actual").replace("rb_actual", "second_actual").replace("ra_plain", "first_plain").replace("rb_plain", "second_plain")


def write_examples(check, path, text):
    """Write a generated artifact or check that the committed text matches."""
    if check:
        if not path.exists() or path.read_text(encoding="utf-8") != text:
            sys.exit(f"{path.relative_to(ROOT)} differs: run python3 -I tools/gen_capi.py")
    else:
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
