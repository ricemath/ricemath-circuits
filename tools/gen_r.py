"""Writes the generated files of the R package in r/ from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_r.py [--check]   (--check fails when a committed file differs)
Files: r/src/wrappers.c (one .Call entry per C function), r/R/functions.R, r/NAMESPACE, r/man/*.Rd and the
function list of r/README.md between the two marker lines. It reuses the call table of tools/gen_wasm.py and
the helpers of tools/gen_python.py (units from spec/functions/*.yaml).
"""
import importlib.util
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PKG = ROOT / "r"
BEGIN = "<!-- functions:begin (written by tools/gen_r.py) -->"
END = "<!-- functions:end -->"


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / (name + ".py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gen_wasm = load("gen_wasm")
gen_python = load("gen_python")

OUTDOC = {"f64": "a number", "u32": "a whole number", "i32": "a whole number", "u64": "a whole number",
          "bool": "TRUE or FALSE", "measured": "c(value, std_dev)",
          "uncertain": "list(value, std_dev, warning); warning is \"none\", \"near_limit\" or \"outside_calibration\"",
          "uncertains": "a list of list(value, std_dev, warning)",
          "astable": "c(time_high_s, time_low_s, period_s, frequency_hz, duty)",
          "ledchoice": "c(exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency)",
          "dividerchoice": "c(r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm)",
          "wiredrop": "c(resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w)",
          "impedance": "a complex number (real, imag)",
          "pair": "list(kind, first, second, value); kind is \"single\", \"series\" or \"parallel\"",
          "rcolors": "list(value, tolerance_percent, temp_coeff_ppm); temp_coeff_ppm is NA when there is none",
          "f64sOut": "a numeric vector", "colors": "a character vector of colour names",
          "u16s": "an integer vector"}

DECL = {  # type -> (C declaration of the output, expression that passes it, expression that builds the R value)
    "f64": ("double {v} = 0;", "&{v}", "ScalarReal({v})"),
    "u32": ("uint32_t {v} = 0;", "&{v}", "ScalarReal((double){v})"),
    "i32": ("int32_t {v} = 0;", "&{v}", "ScalarInteger({v})"),
    "u64": ("uint64_t {v} = 0;", "&{v}", "ScalarReal((double){v})"),
    "bool": ("int32_t {v} = 0;", "&{v}", "ScalarLogical({v} != 0)"),
    "measured": ("rm_circuits_measured_t {v} = {{0}};", "&{v}", "rm_out_measured(&{v})"),
    "uncertain": ("rm_circuits_uncertain_t {v} = {{0}};", "&{v}", "rm_out_uncertain(&{v})"),
    "astable": ("rm_circuits_astable555_t {v} = {{0}};", "&{v}", "rm_out_astable(&{v})"),
    "ledchoice": ("rm_circuits_led_resistor_choice_t {v} = {{0}};", "&{v}", "rm_out_ledchoice(&{v})"),
    "dividerchoice": ("rm_circuits_divider_choice_t {v} = {{0}};", "&{v}", "rm_out_dividerchoice(&{v})"),
    "wiredrop": ("rm_circuits_wire_voltage_drop_t {v} = {{0}};", "&{v}", "rm_out_wiredrop(&{v})"),
    "impedance": ("rm_circuits_impedance_t {v} = {{0}};", "&{v}", "rm_out_impedance(&{v})"),
    "pair": ("rm_circuits_pair_t {v} = {{0}};", "&{v}", "rm_out_pair(&{v})"),
    "rcolors": ("rm_circuits_resistor_colors_t {v} = {{0}};", "&{v}", "rm_out_rcolors(&{v})"),
}


RENAME = {"identity": "circuits_identity"}  # base R has `identity`; a package must not mask it


def rname(name):
    return RENAME.get(name, name)


def snake_sig(sig):
    return {"sym": sig["sym"], "args": gen_python.fix_names(sig["args"]), "outs": gen_python.fix_names(sig["outs"])}


def count_expr(spec):
    count = spec["count"]
    return f"(size_t){count}" if isinstance(count, int) else f"rm_band_count({count})"


def emit_function(name, sig, group_first_in):
    """C source of one entry. The R arguments are the table arguments, a group is one list."""
    params = ", ".join(f"SEXP s_{a['n']}" for a in sig["args"]) or "void"
    lines = [f"static SEXP rm_r_{name}({params}) {{"]
    call = []
    for a in sig["args"]:
        n, t, s = a["n"], a["t"], f"s_{a['n']}"
        if t == "f64":
            lines.append(f'  double {n} = rm_num({s}, "{n}");')
            call.append(n)
        elif t == "u32":
            lines.append(f'  uint32_t {n} = (uint32_t)rm_uint({s}, "{n}", 4294967295.0);')
            call.append(n)
        elif t == "i32":
            lines.append(f'  int32_t {n} = (int32_t)rm_int({s}, "{n}");')
            call.append(n)
        elif t == "usize":
            lines.append(f'  size_t {n} = (size_t)rm_uint({s}, "{n}", 9007199254740992.0);')
            call.append(n)
        elif t == "series":
            lines.append(f'  int32_t {n} = rm_series({s}, "{n}");')
            call.append(n)
        elif t == "measured":
            lines.append(f'  rm_circuits_measured_t {n} = rm_measured({s}, "{n}");')
            call.append(n)
        elif t == "f64s":
            lines.append(f"  size_t {n}_n = 0;")
            lines.append(f'  const double *{n} = rm_doubles({s}, "{n}", &{n}_n);')
            call += [n, f"{n}_n"]
        elif t == "u64s":
            lines.append(f"  size_t {n}_n = 0;")
            lines.append(f'  const uint64_t *{n} = rm_u64s({s}, "{n}", &{n}_n);')
            call += [n, f"{n}_n"]
        elif t == "colors":
            lines.append(f"  size_t {n}_n = 0;")
            lines.append(f'  const int32_t *{n} = rm_colors_in({s}, "{n}", &{n}_n);')
            call += [n, f"{n}_n"]
        elif t == "measureds":
            lines.append(f"  size_t {n}_n = 0;")
            lines.append(f'  const rm_circuits_measured_t *{n} = rm_measureds({s}, "{n}", &{n}_n);')
            call += [n, f"{n}_n"]
        elif t == "text":
            lines.append(f"  size_t {n}_n = 0;")
            lines.append(f'  const uint8_t *{n} = rm_text({s}, "{n}", &{n}_n);')
            call += [n, f"{n}_n"]
        elif t == "group":
            lines.append(f"  const double *{n}_v, *{n}_d, *{n}_c;")
            lines.append(f"  rm_group({s}, {a['count']}, &{n}_v, &{n}_d, &{n}_c);")
            call += [f"{n}_v", f"{n}_d", f"{n}_c"]
            group_first = group_first_in.get(sig["sym"], False)
            if group_first:
                call[:] = call[-3:] + call[:-3]
        else:
            raise AssertionError(t)
    outs = []
    for i, o in enumerate(sig["outs"]):
        v, t = f"o{i}", o["t"]
        if t in DECL:
            decl, passed, build = DECL[t]
            lines.append("  " + decl.format(v=v))
            call.append(passed.format(v=v))
            outs.append((o, build.format(v=v)))
        elif t in ("uncertains", "f64sOut", "colors"):
            lines.append(f"  size_t {v}_n = {count_expr(o)};")
            ctype = {"uncertains": "rm_circuits_uncertain_t", "f64sOut": "double", "colors": "int32_t"}[t]
            lines.append(f"  {ctype} *{v} = ({ctype} *)R_alloc({v}_n + 1, sizeof({ctype}));")
            call.append(v)
            build = {"uncertains": f"rm_out_uncertains({v}, {v}_n)", "f64sOut": f"rm_out_doubles({v}, {v}_n)",
                     "colors": f"rm_out_colors({v}, {v}_n)"}[t]
            outs.append((o, build))
        else:
            raise AssertionError(t)
    lines.append("  rm_circuits_detail_t detail = {0};")
    lines.append(f"  int32_t status = {sig['sym']}({', '.join(call + ['&detail'])});")
    lines.append("  if (status != 0) rm_fail(status, &detail);")
    if sig["sym"].endswith("_parallel_exact"):
        lines.append("  SEXP result = PROTECT(allocVector(VECSXP, 2));")
        lines.append("  SET_VECTOR_ELT(result, 0, ScalarReal((double)o0));")
        lines.append("  SET_VECTOR_ELT(result, 1, ScalarReal((double)o1));")
        lines.append('  rm_names(result, 2, "numerator", "denominator");')
        lines.append("  UNPROTECT(1);")
        lines.append("  return result;")
    elif len(outs) == 1:
        lines.append(f"  return {outs[0][1]};")
    else:
        lines.append(f"  SEXP result = PROTECT(allocVector(VECSXP, {len(outs)}));")
        for i, (_, build) in enumerate(outs):
            lines.append(f"  SET_VECTOR_ELT(result, {i}, {build});")
        names = ", ".join(f'"{o["n"]}"' for o, _ in outs)
        lines.append(f"  rm_names(result, {len(outs)}, {names});")
        lines.append("  UNPROTECT(1);")
        lines.append("  return result;")
    lines.append("}")
    return "\n".join(lines)


E_SERIES = '''static SEXP rm_r_e_series_values(SEXP s_series) {
  int32_t series = rm_series(s_series, "series");
  uint16_t buffer[192];
  size_t needed = 0;
  rm_circuits_detail_t detail = {0};
  int32_t status = rm_circuits_e_series_values(series, buffer, 192, &needed, &detail);
  if (status != 0) rm_fail(status, &detail);
  if (needed > 192) needed = 192;
  SEXP result = PROTECT(allocVector(INTSXP, (R_xlen_t)needed));
  for (size_t i = 0; i < needed; i++) INTEGER(result)[i] = (int)buffer[i];
  UNPROTECT(1);
  return result;
}'''


def r_params(sig):
    out = []
    for a in sig["args"]:
        if a["t"] == "group":
            out += ["values", "std_devs", "correlation = NULL"]
        else:
            out.append(a["n"])
    return out


def r_call(name, sig):
    given = []
    for a in sig["args"]:
        if a["t"] == "group":
            given.append("list(values, std_devs, .rm_corr(correlation))")
        else:
            given.append(a["n"])
    return f".Call(C_rm_{name}" + "".join(", " + g for g in given) + ")"


def ret_doc(sig):
    outs = sig["outs"]
    if sig["sym"].endswith("_parallel_exact"):
        return "list(numerator, denominator), the exact value as a fraction"
    if len(outs) == 1:
        return OUTDOC[outs[0]["t"]]
    return "a named list: " + "; ".join(f"{o['n']}: {OUTDOC[o['t']]}" for o in outs)


def build_rd(name, sig, fields):
    ps = r_params(sig)
    items = "\n".join(f"\\item{{{p.split(' ')[0]}}}{{An input of the function; see the units above.}}" for p in ps)
    extra = ""
    if "units" in fields:
        extra += f"Units: {fields['units']}.\n"
    if "valid_range" in fields:
        extra += f"Valid input: {fields['valid_range']}.\n"
    esc = ret_doc(sig).replace("%", "\\%").replace("{", "(").replace("}", ")")
    return (f"\\name{{{rname(name)}}}\n\\alias{{{rname(name)}}}\n\\title{{{rname(name)}}}\n"
            f"\\description{{Calls the C function {sig['sym']} of ricemath-circuits.\n{extra}}}\n"
            f"\\usage{{{rname(name)}({', '.join(ps)})}}\n\\arguments{{\n{items}\n}}\n"
            f"\\value{{{esc}. A rejected input stops with an error of class ricemath_circuits_error "
            "(fields kind, name and reason).}\n"
            f"\\examples{{\n\\dontrun{{{rname(name)}({', '.join(p.split(' ')[0] + '=...' for p in ps)})}}\n}}\n")


def build_function(name, sig, fields):
    ps = r_params(sig)
    lines = [f"#' Calls `{sig['sym']}` of the C library.", "#'"]
    if "units" in fields:
        lines.append(f"#' Units: {fields['units']}.")
    if "valid_range" in fields:
        lines.append(f"#' Valid input: {fields['valid_range']}.")
    lines.append(f"#' @return {ret_doc(sig)}.")
    lines.append("#' @export")
    lines.append(f"{rname(name)} <- function({', '.join(ps)}) {{")
    lines.append(f"  {r_call(name, sig)}")
    lines.append("}")
    return "\n".join(lines)


def build():
    funcs = gen_wasm.parse_header()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    group_first_in = {sym: params[0][0] == "values" for sym, params in funcs.items() if params}
    sigs = {}
    for sig in table.values():
        sigs[gen_python.snake(sig["sym"])] = snake_sig(sig)
    names = sorted(sigs)
    c = ["/* The .Call entries of the R package. Written by tools/gen_r.py. Do not edit by hand. */",
         '#include "core.h"', ""]
    for name in names:
        c.append(E_SERIES if name == "e_series_values" else emit_function(name, sigs[name], group_first_in))
        c.append("")
    c.append("static const R_CallMethodDef rm_call_table[] = {")
    for name in names:
        c.append(f'  {{"rm_{name}", (DL_FUNC)&rm_r_{name}, {len(sigs[name]["args"])}}},')
    c.append('  {"rm_set_env", (DL_FUNC)&rm_set_env, 1},')
    c.append("  {NULL, NULL, 0}")
    c.append("};")
    c.append("")
    c.append("void R_init_ricemathcircuits(DllInfo *dll) {")
    c.append("  R_registerRoutines(dll, NULL, rm_call_table, NULL, NULL);")
    c.append("  R_useDynamicSymbols(dll, FALSE);")
    c.append("}")
    c.append("")
    r = ["# One R function for each C function. Written by tools/gen_r.py. Do not edit by hand.", ""]
    rd = {}
    rows = ["| Function | Arguments | Result |", "| --- | --- | --- |"]
    for name in names:
        sig = sigs[name]
        base = name
        for tail in ("_u", "_propagate"):
            if name.endswith(tail) and name.removesuffix(tail) in sigs:
                base = name.removesuffix(tail)
        fields = gen_python.spec_fields(base)
        r.append(build_function(name, sig, fields))
        r.append("")
        rd[PKG / "man" / f"{name}.Rd"] = build_rd(name, sig, fields)
        args = ", ".join(p.split(" ")[0] for p in r_params(sig))
        rows.append(f"| `{rname(name)}` | `{args}` | {ret_doc(sig).replace('|', '/')} |")
    namespace = ("# Written by tools/gen_r.py. Do not edit by hand.\nuseDynLib(ricemathcircuits, .registration = TRUE, "
                 ".fixes = \"C_\")\n" + "".join(f"export({rname(n)})\n" for n in names))
    readme_path = PKG / "README.md"
    readme = readme_path.read_text(encoding="utf-8") if readme_path.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    files = {PKG / "src" / "wrappers.c": "\n".join(c), PKG / "R" / "functions.R": "\n".join(r),
             PKG / "NAMESPACE": namespace, readme_path: before + BEGIN + "\n" + "\n".join(rows) + "\n" + END + after}
    files.update(rd)
    return files


def main():
    files = build()
    if "--check" in sys.argv:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"{path.relative_to(ROOT)} differs from tools/gen_r.py output: run python3 -I tools/gen_r.py")
        print(f"R package files: up to date ({len(files)} files)")
        return
    for path, text in files.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
