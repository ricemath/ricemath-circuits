"""Write the Swift wrapper files and the function table of swift/README.md.

Usage: python3 -I tools/gen_swift.py [--check]
With --check a committed file that differs from the generated text is an error.
The files are swift/Sources/RiceMathCircuits/Types.swift and Functions.swift, and the table of
swift/README.md between the two marker comments. The call table comes from tools/gen_python.py
(header) and the units from spec/functions/*.yaml.
"""

from __future__ import annotations

import importlib.util
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ROOT / "swift" / "Sources" / "RiceMathCircuits"
TESTS = ROOT / "swift" / "tests" / "RiceMathCircuitsTests"
README = ROOT / "swift" / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_swift.py) -->"
END = "<!-- functions:end -->"
BANNER = "// Written by tools/gen_swift.py from capi/include/ricemath_circuits.h.\n"
HEAD = "// DO NOT EDIT: this file is generated.\n" + BANNER

# The generator of the Python package holds the call table of the header.
_SPEC = importlib.util.spec_from_file_location("gen_python", ROOT / "tools" / "gen_python.py")
if _SPEC is None or _SPEC.loader is None:
    _MESSAGE = "tools/gen_python.py cannot be loaded"
    raise ImportError(_MESSAGE)
gen_python: Any = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(gen_python)
gen_wasm: Any = gen_python.gen_wasm

KEYWORDS = {"in", "is", "as", "default", "repeat", "func", "let", "var", "init", "self", "where"}
GROUP_NAMES = ("values", "std_devs", "correlation")

# kind of a scalar C input: (Swift type, C call expression)
SCALAR_IN = {
    "f64": ("Double", "{n}"),
    "i32": ("Int32", "{n}"),
    "u32": ("UInt32", "{n}"),
    "u64": ("UInt64", "{n}"),
    "usize": ("Int", "{n}"),
    "measured": ("Measured", "{n}.c"),
    "series": ("ESeries", "{n}.rawValue"),
}
# kind of an array C input: (Swift type, statement before the call)
ARRAY_IN = {
    "f64s": ("[Double]", ""),
    "u64s": ("[UInt64]", ""),
    "colors": ("[Color]", "let c_{n} = {n}.map {{ $0.rawValue }}"),
    "measureds": ("[Measured]", "let c_{n} = {n}.map {{ $0.c }}"),
    "text": ("String", "let c_{n} = Array({n}.utf8)"),
}
# kind of a C output: (Swift type, C type or None, declaration, result expression)
OUT_KIND = {
    "f64": ("Double", None, "var {v}: Double = 0", "{v}"),
    "u32": ("UInt32", None, "var {v}: UInt32 = 0", "{v}"),
    "u64": ("UInt64", None, "var {v}: UInt64 = 0", "{v}"),
    "bool": ("Bool", None, "var {v}: Int32 = 0", "{v} != 0"),
    "f64sOut": ("[Double]", None, "var {v} = [Double](repeating: 0, count: {count})", "{v}"),
    "colors": (
        "[Color]",
        None,
        "var {v} = [Int32](repeating: 0, count: max({count}, 0))",
        "{v}.map(Color.init(code:))",
    ),
    "uncertains": (
        "[Uncertain]",
        "rm_circuits_uncertain_t",
        "var {v} = [{c}](repeating: {c}(), count: {count})",
        "{v}.map(Uncertain.init)",
    ),
}
STRUCT_OUT = {
    "measured": ("Measured", "rm_circuits_measured_t"),
    "uncertain": ("Uncertain", "rm_circuits_uncertain_t"),
    "astable": ("Astable555", "rm_circuits_astable555_t"),
    "impedance": ("Impedance", "rm_circuits_impedance_t"),
    "pair": ("ResistorPair", "rm_circuits_pair_t"),
    "rcolors": ("ResistorColors", "rm_circuits_resistor_colors_t"),
    "ledchoice": ("LedResistorChoice", "rm_circuits_led_resistor_choice_t"),
    "wiredrop": ("WireVoltageDrop", "rm_circuits_wire_voltage_drop_t"),
    "dividerchoice": ("DividerChoice", "rm_circuits_divider_choice_t"),
}
# Result struct of a function with several outputs: kinds of the outputs -> (type, labels).
SHAPES = {
    ("uncertain", "f64sOut"): ("Propagated", ("result", "gradient")),
    ("uncertains", "f64sOut"): ("PropagatedSet", ("results", "jacobian")),
    ("colors", "uncertain"): ("ColorCodeUncertain", ("colors", "result")),
    ("colors", "uncertain", "f64sOut"): ("ColorCodePropagated", ("colors", "result", "gradient")),
    ("f64", "f64"): ("PartPair", ("first", "second")),
    ("u64", "u64"): ("Fraction", ("numerator", "denominator")),
}
OUT_DOC = {
    "f64": "a number",
    "u32": "an integer",
    "u64": "an integer",
    "bool": "true or false",
    "f64sOut": "a list of numbers",
    "colors": "a list of colours",
    "uncertains": "a list of `Uncertain`",
    "u16s": "a list of integers",
}

TYPES_SWIFT = """\
import CRiceMathCircuits

/// The kind of an error of the library.
public enum CircuitsErrorKind: Int32, Sendable, Equatable {
    /// An input is not valid.
    case invalid = 1
    /// A length is wrong.
    case length = 2
    /// A number does not fit.
    case overflow = 3
    /// A required value is missing.
    case null = 4
    /// The library has a fault.
    case `internal` = 5
}

/// The error of every function: the kind, the name of the argument and the reason.
public struct CircuitsError: Error, Sendable, Equatable {
    /// The kind of the error.
    public let kind: CircuitsErrorKind
    /// The name of the argument that was rejected (may be empty).
    public let argument: String
    /// The reason, in plain words.
    public let reason: String

    /// Make an error.
    public init(kind: CircuitsErrorKind, argument: String, reason: String) {
        self.kind = kind
        self.argument = argument
        self.reason = reason
    }
}

extension CircuitsError: CustomStringConvertible {
    /// The kind, the argument and the reason in one line.
    public var description: String { "\\(kind) \\(argument) \\(reason)" }
}

/// A series of standard values (the order of the C library).
public enum ESeries: Int32, Sendable, CaseIterable {
    case e3 = 0, e6, e12, e24, e48, e96, e192
}

/// The colour of a resistor band (the order of the C library).
public enum Color: Int32, Sendable, CaseIterable {
    case black = 0, brown, red, orange, yellow, green, blue, violet, grey, white, gold, silver
    case noBand

    init(code: Int32) { self = Color(rawValue: code) ?? .noBand }
}

/// The warning of an uncertain result.
public enum Warning: Int32, Sendable {
    /// No warning.
    case clear = 0
    /// An input is near a limit of the valid range.
    case nearLimit = 1
    /// An input is outside the range of the calibration.
    case outsideCalibration = 2
}

/// How a pair of parts is joined.
public enum PairKind: Int32, Sendable {
    /// One part.
    case single = 0
    /// Two parts in series.
    case series = 1
    /// Two parts in parallel.
    case parallel = 2
}

/// A value with its standard deviation.
public struct Measured: Sendable, Equatable {
    /// The value.
    public let value: Double
    /// The standard deviation of the value.
    public let stdDev: Double

    /// Make a value with a standard deviation.
    public init(value: Double, stdDev: Double) {
        self.value = value
        self.stdDev = stdDev
    }

    init(_ c: rm_circuits_measured_t) { self.init(value: c.value, stdDev: c.std_dev) }

    var c: rm_circuits_measured_t { rm_circuits_measured_t(value: value, std_dev: stdDev) }
}

/// A result with its standard deviation and a warning.
public struct Uncertain: Sendable, Equatable {
    /// The value.
    public let value: Double
    /// The standard deviation of the value.
    public let stdDev: Double
    /// The warning.
    public let warning: Warning

    init(_ c: rm_circuits_uncertain_t) {
        value = c.value
        stdDev = c.std_dev
        warning = Warning(rawValue: c.warning) ?? .clear
    }
}

/// A result with its standard deviation and the gradient of the inputs.
public struct Propagated: Sendable, Equatable {
    /// The result.
    public let result: Uncertain
    /// The derivative of the result for each input.
    public let gradient: [Double]
}

/// Several results with their standard deviations and the Jacobian matrix (row by row).
public struct PropagatedSet: Sendable, Equatable {
    /// The results.
    public let results: [Uncertain]
    /// The derivatives, row by row.
    public let jacobian: [Double]
}

/// The colour bands and the result with its standard deviation.
public struct ColorCodeUncertain: Sendable, Equatable {
    /// The colour bands.
    public let colors: [Color]
    /// The result.
    public let result: Uncertain
}

/// The colour bands, the result with its standard deviation and the gradient.
public struct ColorCodePropagated: Sendable, Equatable {
    /// The colour bands.
    public let colors: [Color]
    /// The result.
    public let result: Uncertain
    /// The derivative of the result for the input.
    public let gradient: [Double]
}

/// Two part values.
public struct PartPair: Sendable, Equatable {
    /// The first value.
    public let first: Double
    /// The second value.
    public let second: Double
}

/// An exact fraction of two unsigned 64-bit integers.
public struct Fraction: Sendable, Equatable {
    /// The numerator.
    public let numerator: UInt64
    /// The denominator.
    public let denominator: UInt64
}

/// The times and the frequency of a 555 timer in astable mode.
public struct Astable555: Sendable, Equatable {
    public let timeHighS: Double
    public let timeLowS: Double
    public let periodS: Double
    public let frequencyHz: Double
    public let duty: Double

    init(_ c: rm_circuits_astable555_t) {
        timeHighS = c.time_high_s
        timeLowS = c.time_low_s
        periodS = c.period_s
        frequencyHz = c.frequency_hz
        duty = c.duty
    }
}

/// The resistor chosen for an LED, with the power values.
public struct LedResistorChoice: Sendable, Equatable {
    public let exactOhm: Double
    public let resistorOhm: Double
    public let realCurrentA: Double
    public let resistorPowerW: Double
    public let ledPowerW: Double
    public let supplyPowerW: Double
    public let efficiency: Double

    init(_ c: rm_circuits_led_resistor_choice_t) {
        exactOhm = c.exact_ohm
        resistorOhm = c.resistor_ohm
        realCurrentA = c.real_current_a
        resistorPowerW = c.resistor_power_w
        ledPowerW = c.led_power_w
        supplyPowerW = c.supply_power_w
        efficiency = c.efficiency
    }
}

/// The two resistors chosen for a voltage divider, with the real output.
public struct DividerChoice: Sendable, Equatable {
    public let rTop: Double
    public let rBottom: Double
    public let realVOut: Double
    public let errorPercent: Double
    public let currentA: Double
    public let powerTopW: Double
    public let powerBottomW: Double
    public let sourceResistanceOhm: Double

    init(_ c: rm_circuits_divider_choice_t) {
        rTop = c.r_top
        rBottom = c.r_bottom
        realVOut = c.real_v_out
        errorPercent = c.error_percent
        currentA = c.current_a
        powerTopW = c.power_top_w
        powerBottomW = c.power_bottom_w
        sourceResistanceOhm = c.source_resistance_ohm
    }
}

/// The voltage drop of a wire.
public struct WireVoltageDrop: Sendable, Equatable {
    public let resistanceOhm: Double
    public let dropV: Double
    public let dropPercent: Double
    public let loadVoltageV: Double
    public let lossW: Double

    init(_ c: rm_circuits_wire_voltage_drop_t) {
        resistanceOhm = c.resistance_ohm
        dropV = c.drop_v
        dropPercent = c.drop_percent
        loadVoltageV = c.load_voltage_v
        lossW = c.loss_w
    }
}

/// A complex impedance.
public struct Impedance: Sendable, Equatable {
    public let real: Double
    public let imag: Double
    public let magnitude: Double
    public let phaseRad: Double

    init(_ c: rm_circuits_impedance_t) {
        real = c.real
        imag = c.imag
        magnitude = c.magnitude
        phaseRad = c.phase_rad
    }
}

/// The best way to make a resistance from one or two standard parts.
public struct ResistorPair: Sendable, Equatable {
    public let kind: PairKind
    public let first: Double
    public let second: Double
    public let value: Double

    init(_ c: rm_circuits_pair_t) {
        kind = PairKind(rawValue: c.kind) ?? .single
        first = c.first
        second = c.second
        value = c.value
    }
}

/// The value read from the colour bands of a resistor.
public struct ResistorColors: Sendable, Equatable {
    public let value: Double
    public let tolerancePercent: Double
    /// The temperature coefficient in ppm per kelvin (only with 6 bands).
    public let tempCoeffPpm: Double?

    init(_ c: rm_circuits_resistor_colors_t) {
        value = c.value
        tolerancePercent = c.tolerance_percent
        tempCoeffPpm = c.has_temp_coeff != 0 ? c.temp_coeff_ppm : nil
    }
}

func text<T>(of field: T) -> String {
    withUnsafeBytes(of: field) { raw in String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self) }
}

func checkStatus(_ status: Int32, _ detail: rm_circuits_detail_t) throws {
    if status == 0 { return }
    let kind = CircuitsErrorKind(rawValue: status) ?? .internal
    throw CircuitsError(
        kind: kind, argument: text(of: detail.argument), reason: text(of: detail.reason))
}

func requireCount(_ values: [Double], _ count: Int, _ name: String) throws {
    if values.count != count {
        throw CircuitsError(
            kind: .length, argument: name, reason: "needs \\(count) numbers, has \\(values.count)")
    }
}

func flatCorrelation(_ rows: [[Double]]?, _ count: Int) throws -> [Double]? {
    guard let rows else { return nil }
    if rows.count != count || rows.contains(where: { $0.count != count }) {
        throw CircuitsError(
            kind: .length, argument: "correlation",
            reason: "needs \\(count) rows of \\(count) numbers")
    }
    return rows.flatMap { $0 }
}
"""


def camel(name: str) -> str:
    """Return the lowerCamelCase form of a snake_case name."""
    head, *rest = name.split("_")
    return head + "".join(part.capitalize() for part in rest)


def label(name: str) -> str:
    """Return a Swift identifier for a parameter name."""
    return f"`{name}`" if name in KEYWORDS else name


def swift_name(sym: str) -> str:
    """Return the Swift function name of a C function."""
    base = sym.removeprefix("rm_circuits_")
    if base.endswith("_u"):
        return camel(base.removesuffix("_u")) + "Uncertain"
    return camel(base)


def parse() -> dict[str, list[tuple[str, str, bool, bool]]]:
    """Return the C parameters (name, type, pointer, const) of each function."""
    return dict(sorted(gen_wasm.parse_header().items()))


def input_param(param: tuple[str, str, bool, bool]) -> tuple[str, str, str, str]:
    """Return the Swift name, Swift type, statement and C argument of one C input."""
    name, ctype, ptr, const = param
    swift = label(camel("text" if name == "text_ptr" else name))
    if ptr and const:
        kind = gen_wasm.ARRAY[ctype]
        swift_type, pre = ARRAY_IN[kind]
        arg = f"c_{swift}, c_{swift}.count" if pre else f"{swift}, {swift}.count"
        return swift, swift_type, pre.format(n=swift), arg
    kind = "series" if name == "series" else gen_wasm.SCALAR[ctype]
    swift_type, call = SCALAR_IN[kind]
    return swift, swift_type, "", call.format(n=swift)


def group_inputs(count: int) -> tuple[list[str], list[str], list[str]]:
    """Return the parameters, statements and C arguments of a propagate group."""
    params = ["values: [Double]", "stdDevs: [Double]", "correlation: [[Double]]? = nil"]
    pre = [
        f'try requireCount(values, {count}, "values")',
        f'try requireCount(stdDevs, {count}, "stdDevs")',
        f"let cCorrelation = try flatCorrelation(correlation, {count})",
    ]
    return params, pre, ["values", "stdDevs", "cCorrelation"]


def build_inputs(
    params: list[tuple[str, str, bool, bool]], group_count: int
) -> tuple[list[str], list[str], list[str], int]:
    """Return the Swift parameters, statements, C arguments and the C inputs used."""
    swift_params: list[str] = []
    pre: list[str] = []
    call: list[str] = []
    i = 0
    while i < len(params):
        name, _ctype, ptr, const = params[i]
        if ptr and not const:
            break
        if ptr and name in GROUP_NAMES and group_count:
            g_params, g_pre, g_call = group_inputs(group_count)
            swift_params += g_params
            pre += g_pre
            call += g_call
            i += 3
            continue
        swift, swift_type, statement, arg = input_param(params[i])
        swift_params.append(f"{swift}: {swift_type}")
        pre += [statement] if statement else []
        call.append(arg)
        i += 2 if ptr else 1
    return swift_params, pre, call, i


def output_parts(kind: str, index: int, count: object) -> tuple[str, str, str, str]:
    """Return the Swift type, declaration, C arguments and result expression of one output."""
    var = f"out{index}"
    if kind == "u16s":
        decl = f"var {var} = [UInt16](repeating: 0, count: 1024)\n    var {var}Needed = 0"
        return (
            "[UInt16]",
            decl,
            f"&{var}, {var}.count, &{var}Needed",
            f"Array({var}.prefix({var}Needed))",
        )
    if kind in STRUCT_OUT:
        swift_type, c_type = STRUCT_OUT[kind]
        return swift_type, f"var {var} = {c_type}()", f"&{var}", f"{swift_type}({var})"
    swift_type, c_type, decl, expr = OUT_KIND[kind]
    decl = decl.format(v=var, c=c_type, count=count)
    return swift_type, decl, f"&{var}", expr.format(v=var)


def build_outputs(outs: list[dict[str, Any]]) -> tuple[str, list[str], list[str], str]:
    """Return the Swift result type, declarations, C arguments and the return expression."""
    types: list[str] = []
    decls: list[str] = []
    args: list[str] = []
    exprs: list[str] = []
    for index, out in enumerate(outs):
        swift_type, decl, arg, expr = output_parts(out["t"], index, out.get("count"))
        types.append(swift_type)
        decls.append(decl)
        args.append(arg)
        exprs.append(expr)
    if len(outs) == 1:
        return types[0], decls, args, exprs[0]
    shape = SHAPES[tuple(out["t"] for out in outs)]
    fields = ", ".join(f"{name}: {expr}" for name, expr in zip(shape[1], exprs, strict=True))
    return shape[0], decls, args, f"{shape[0]}({fields})"


def doc_lines(sym: str, units: str, result_type: str) -> list[str]:
    """Return the documentation comment of a function."""
    lines = [f"/// Call `{sym}` of the C library."]
    if units:
        lines.append(f"/// Units: {units}.")
    lines.append(f"/// - Returns: {result_type}.")
    lines.append("/// - Throws: `CircuitsError` when the library rejects an input.")
    return lines


def float_form(name: str, swift_params: list[str], outs: list[dict[str, Any]]) -> list[str]:
    """Return the Float overload of a function with numbers only, or an empty list."""
    simple = all(
        p.split(": ")[1] in ("Double", "Int32", "UInt32", "Int", "ESeries") for p in swift_params
    )
    if not simple or [o["t"] for o in outs] != ["f64"] or "Double" not in "".join(swift_params):
        return []
    params = ", ".join(p.replace("Double", "Float") for p in swift_params)
    calls = []
    for p in swift_params:
        arg, _, kind = p.partition(": ")
        calls.append(
            f"{arg.strip('`')}: Double({arg})" if kind == "Double" else f"{arg.strip('`')}: {arg}"
        )
    return [
        "",
        f"/// The `Float` form of `{name}`: the library works in `Double`.",
        f"public func {name}({params}) throws -> Float {{",
        f"    Float(try {name}({', '.join(calls)}))",
        "}",
    ]


def group_count(entry: dict[str, Any]) -> int:
    """Return the number of inputs of a propagate group, or 0 when there is none."""
    return next((a["count"] for a in entry["args"] if a["t"] == "group"), 0)


def function_text(
    sym: str, params: list[tuple[str, str, bool, bool]], table: dict[str, Any]
) -> str:
    """Return the Swift text of one function."""
    name = swift_name(sym)
    entry = table[gen_wasm.camel(sym.removeprefix("rm_circuits_"))]
    swift_params, pre, call, used = build_inputs(params, group_count(entry))
    result, decls, out_args, expr = build_outputs(entry["outs"])
    body = [f"    {line}" for line in [*pre, "var detail = rm_circuits_detail_t()", *decls]]
    call_args = ", ".join([*call, *out_args, "&detail"])
    body.append(f"    let status = {sym}({call_args})")
    body.append("    try checkStatus(status, detail)")
    body.append(f"    return {expr}")
    units = gen_python.spec_fields(sym.removeprefix("rm_circuits_").removesuffix("_u")).get(
        "units", ""
    )
    head = f"public func {name}({', '.join(swift_params)}) throws -> {result} {{"
    lines = [*doc_lines(sym, units, result), head, *body, "}"]
    lines += float_form(name, swift_params, entry["outs"])
    del used
    return "\n".join(lines) + "\n"


def replay_entry(sym: str, params: list[tuple[str, str, bool, bool]], table: dict[str, Any]) -> str:
    """Return one line of the replay table, or an empty string when the inputs are not numbers."""
    entry = table[gen_wasm.camel(sym.removeprefix("rm_circuits_"))]
    if sym.endswith(("_u", "_propagate")):
        return ""
    swift_params, _pre, _call, used = build_inputs(params, 0)
    types = [p.partition(": ")[2] for p in swift_params]
    if any(t not in ("Double", "Int32", "UInt32", "Int") for t in types):
        return ""
    name = swift_name(sym)
    labels = [p.partition(": ")[0].strip("`") for p in swift_params]
    ints = [f"{lab}: int(a[{i}])" for i, lab in enumerate(labels)]
    args = [
        f"{lab}: a[{i}]" if t == "Double" else ints[i]
        for i, (lab, t) in enumerate(zip(labels, types, strict=True))
    ]
    fargs = [
        f"{lab}: Float(a[{i}])" if t == "Double" else ints[i]
        for i, (lab, t) in enumerate(zip(labels, types, strict=True))
    ]
    has_float = bool(float_form(name, swift_params, entry["outs"]))
    float_text = f"{{ a in flat(try {name}({', '.join(fargs)})) }}" if has_float else "nil"
    short = sym.removeprefix("rm_circuits_")
    return (
        f'    "{short}": Replay(arity: {used}, double: '
        f"{{ a in flat(try {name}({', '.join(args)})) }}, float: {float_text}),"
    )


def build_replay() -> str:
    """Return the text of ReplayTable.swift."""
    funcs = parse()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    lines = [replay_entry(sym, params, table) for sym, params in funcs.items()]
    head = HEAD + "\n@testable import RiceMathCircuits\n\n"
    head += "/// The functions with numbers only, by C name, for the replay of the fixtures.\n"
    head += "let replayTable: [String: Replay] = [\n"
    return head + "\n".join(line for line in lines if line) + "\n]\n"


def build_functions() -> str:
    """Return the text of Functions.swift."""
    funcs = parse()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    parts = [HEAD + "\nimport CRiceMathCircuits\n"]
    parts += [function_text(sym, params, table) for sym, params in funcs.items()]
    return "\n".join(parts)


def result_doc(sym: str, entry: dict[str, Any]) -> str:
    """Return the result of a function for the table of the page."""
    outs = entry["outs"]
    if len(outs) > 1:
        shape = SHAPES[tuple(o["t"] for o in outs)][0]
        return f"`{shape}`"
    kind = outs[0]["t"]
    swift_type = STRUCT_OUT[kind][0] if kind in STRUCT_OUT else OUT_KIND.get(kind, ("[UInt16]",))[0]
    del sym
    return f"`{swift_type}`"


def table_rows() -> list[str]:
    """Return the lines of the function table of the page."""
    funcs = parse()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    rows = [
        "| Function | Inputs | Units (inputs -> result) | Result |",
        "| --- | --- | --- | --- |",
    ]
    for sym, params in funcs.items():
        entry = table[gen_wasm.camel(sym.removeprefix("rm_circuits_"))]
        names, _pre, _call, _used = build_inputs(params, group_count(entry))
        labels = ", ".join(f"`{p.split(': ')[0].strip('`')}`" for p in names) or "none"
        units = gen_python.spec_fields(sym.removeprefix("rm_circuits_").removesuffix("_u"))
        unit = units.get("units", "SI units or none").replace("|", "/")
        result = result_doc(sym, entry)
        float_text = ""
        if float_form(swift_name(sym), names, entry["outs"]):
            float_text = " (also `Float`)"
        rows.append(f"| `{swift_name(sym)}` | {labels} | {unit} | {result}{float_text} |")
    return rows


def page_text() -> str:
    """Return the page with the new function table."""
    page = README.read_text(encoding="utf-8")
    before, _, rest = page.partition(BEGIN)
    _, _, after = rest.partition(END)
    return before + BEGIN + "\n" + "\n".join(table_rows()) + "\n" + END + after


def files() -> dict[Path, str]:
    """Return the path and the text of each generated file."""
    out = {
        SOURCES / "Types.swift": HEAD + "\n" + TYPES_SWIFT,
        SOURCES / "Functions.swift": build_functions(),
        TESTS / "ReplayTable.swift": build_replay(),
    }
    if README.exists() and BEGIN in README.read_text(encoding="utf-8"):
        out[README] = page_text()
    return out


def main() -> None:
    """Write the files, or with --check compare them."""
    generated = files()
    if "--check" in sys.argv[1:]:
        for path, text in generated.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                message = f"{path.relative_to(ROOT)} differs from the output of tools/gen_swift.py"
                sys.exit(message)
        print(f"swift generated files: up to date ({len(generated)} files)")
        return
    SOURCES.mkdir(parents=True, exist_ok=True)
    for path, text in generated.items():
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
