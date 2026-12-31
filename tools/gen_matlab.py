"""Writes the MATLAB and Octave package from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_matlab.py [--check]

Writes:
  matlab/src/ricemath_circuits_mex.c        the MEX gateway (committed)
  matlab/README.md                          the user page (committed)
  matlab/+ricemath/+circuits/<name>.m       one file for each function (generated at build time, not committed)
--check fails when the committed gateway or the page differs; it writes no file.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
MATLAB = ROOT / "matlab"
PACKAGE = MATLAB / "+ricemath" / "+circuits"
GATEWAY = MATLAB / "src" / "ricemath_circuits_mex.c"
PAGE = MATLAB / "README.md"

DESC = {
    "adc_code": "Converts a voltage to the code of an ideal converter.",
    "adc_voltage": "Converts a converter code to the voltage at the lower edge of the code.",
    "amplitude_ratio_from_db": "Converts decibel to an amplitude ratio.",
    "awg_area_mm2": "Gives the area of a wire of an AWG gauge.",
    "awg_diameter_mm": "Gives the diameter of a wire of an AWG gauge.",
    "awg_from_diameter_mm": "Gives the (fractional) AWG gauge of a wire diameter.",
    "bandwidth_hz": "Gives the bandwidth of a resonance from its centre frequency and quality factor.",
    "battery_life_h": "Gives the ideal run time of a battery.",
    "capacitor_energy_j": "Gives the energy stored in a capacitor.",
    "capacitor_from_mark": "Reads the value of a capacitor from its mark (47, 104, 4n7, 4p7, 4u7).",
    "capacitors_parallel": "Gives the capacitance of capacitors in parallel.",
    "capacitors_series": "Gives the capacitance of capacitors in series.",
    "current_divider": "Gives the current in one branch of a current divider.",
    "db_from_amplitude_ratio": "Converts an amplitude ratio to decibel (20 log10).",
    "db_from_power_ratio": "Converts a power ratio to decibel (10 log10).",
    "dbm_from_watt": "Converts watt to dBm (0 dBm is 1 mW).",
    "delta_to_wye": "Converts a delta network to the equivalent wye network.",
    "divider_best_pair": "Finds the pair of standard values that gives a voltage divider ratio.",
    "e_series_above": "Gives the smallest standard value at least the given value.",
    "e_series_below": "Gives the largest standard value at most the given value.",
    "e_series_values": "Lists the digits of one decade of an E series (mantissa times 100).",
    "identity": "Returns its input. Use it to test the installation.",
    "impedance_rlc_parallel": "Gives the impedance of a resistor, inductor and capacitor in parallel.",
    "impedance_rlc_series": "Gives the impedance of a resistor, inductor and capacitor in series.",
    "inductor_energy_j": "Gives the energy stored in an inductor.",
    "is_e_series": "Tells if a value is a standard value of the series (1 yes, 0 no).",
    "lc_resonance_hz": "Gives the resonance frequency of an inductor and a capacitor.",
    "led_resistor": "Gives the series resistor of an LED.",
    "led_resistor_power_w": "Gives the heat in the series resistor of an LED.",
    "nearest_e_series": "Gives the standard value nearest to a value (by ratio).",
    "ohms_law_current": "Gives the current: voltage over resistance.",
    "ohms_law_resistance": "Gives the resistance: voltage over current.",
    "ohms_law_voltage": "Gives the voltage: current times resistance.",
    "opamp_bandwidth_hz": "Gives the bandwidth of an amplifier stage.",
    "opamp_gain_inverting": "Gives the gain of an inverting amplifier.",
    "opamp_gain_noninverting": "Gives the gain of a non-inverting amplifier.",
    "opamp_output_difference": "Gives the ideal output of a difference input (not clipped to the supply).",
    "parallel": "Gives the resistance of resistors in parallel.",
    "parallel_exact": "Gives the exact parallel value of whole numbers as numerator and denominator.",
    "power_from_current": "Gives the power in a resistor from its current.",
    "power_from_voltage": "Gives the power in a resistor from its voltage.",
    "power_ratio_from_db": "Converts decibel to a power ratio.",
    "quality_factor_parallel": "Gives the quality factor of a parallel resonance.",
    "quality_factor_series": "Gives the quality factor of a series resonance.",
    "rc_charge_voltage": "Gives the capacitor voltage while it charges through a resistor.",
    "rc_cutoff_hz": "Gives the cutoff frequency of an RC filter.",
    "rc_discharge_voltage": "Gives the capacitor voltage while it discharges through a resistor.",
    "rc_highpass_gain": "Gives the gain of an RC high-pass filter.",
    "rc_highpass_phase_rad": "Gives the phase of an RC high-pass filter.",
    "rc_lowpass_gain": "Gives the gain of an RC low-pass filter.",
    "rc_lowpass_phase_rad": "Gives the phase of an RC low-pass filter.",
    "rc_pair_for_cutoff": "Finds the standard resistor and a capacitor in range for a cutoff frequency.",
    "rc_time_constant": "Gives the time constant of a resistor and a capacitor.",
    "rc_time_to_voltage": "Gives the time to charge a capacitor from 0 V to a target voltage.",
    "reactance_capacitor": "Gives the reactance of a capacitor.",
    "reactance_inductor": "Gives the reactance of an inductor.",
    "resistor_best_pair": "Finds one part, or two in series or in parallel, nearest to a value.",
    "resistor_color_code": "Gives the colour bands of an exact resistor value.",
    "resistor_from_colors": "Reads the value, tolerance and temperature coefficient from colour bands.",
    "resistor_from_mark": "Reads the value of a resistor from its mark (472, 4702, 4R7, 4K7, 4M7).",
    "rl_cutoff_hz": "Gives the cutoff frequency of an RL filter.",
    "rl_time_constant": "Gives the time constant of an inductor and a resistor.",
    "series": "Gives the resistance of resistors in series.",
    "series_tolerance_percent": "Gives the usual tolerance of an E series.",
    "divider_from_e_series": "Gives the two resistors of a voltage divider from an E series with the real output, the current and the powers.",
    "led_resistor_from_e_series": "Gives the LED resistor from an E series with the real current and the powers.",
    "wire_voltage_drop": "Gives the voltage drop, the load voltage and the loss of a wire.",
    "timer_555_astable": "Gives the timing of a 555 timer that runs free.",
    "timer_555_monostable": "Gives the pulse length of a 555 timer in one-shot mode.",
    "timer_555_parts": "Finds standard resistors for a 555 frequency and duty with a given capacitor.",
    "tolerance": "Makes a part value with a tolerance: the value and its standard deviation.",
    "voltage_divider": "Gives the output voltage of a divider.",
    "voltage_divider_loaded": "Gives the output voltage of a divider with a load on the lower resistor.",
    "watt_from_dbm": "Converts dBm to watt.",
    "wheatstone_unknown": "Gives the unknown resistor of a balanced bridge.",
    "wheatstone_voltage": "Gives the output voltage of a Wheatstone bridge.",
    "wire_resistance": "Gives the resistance of a wire.",
    "wye_to_delta": "Converts a wye network to the equivalent delta network.",
}

# Fields of results that are arrays in the C library.
ARRAY_OUT = {
    "delta_to_wye": ["r_a", "r_b", "r_c"],
    "wye_to_delta": ["r_ab", "r_bc", "r_ca"],
}
RESULT_TEXT = {
    "tolerance": "struct with `value` (ohm or the unit of the part) and `std_dev`",
    "impedance_rlc_parallel": "struct with `real`, `imag`, `magnitude` (ohm) and `phase_rad`",
    "impedance_rlc_series": "struct with `real`, `imag`, `magnitude` (ohm) and `phase_rad`",
    "divider_from_e_series": "struct with `r_top`, `r_bottom`, `real_v_out`, `error_percent`, `current_a`, `power_top_w`, `power_bottom_w` and `source_resistance_ohm`",
    "led_resistor_from_e_series": "struct with `exact_ohm`, `resistor_ohm`, `real_current_a`, `resistor_power_w`, `led_power_w`, `supply_power_w` and `efficiency`",
    "wire_voltage_drop": "struct with `resistance_ohm`, `drop_v`, `drop_percent`, `load_voltage_v` and `loss_w`",
    "timer_555_astable": "struct with `time_high_s`, `time_low_s`, `period_s`, `frequency_hz` and `duty`",
    "resistor_best_pair": "struct with `kind` (0 single, 1 series, 2 parallel), `first`, `second` and `value` (ohm)",
    "resistor_from_colors": "struct with `value` (ohm), `tolerance_percent`, `has_temp_coeff` and `temp_coeff_ppm`",
    "divider_best_pair": "struct with `top` and `bottom` (ohm)",
    "rc_pair_for_cutoff": "struct with `r` (ohm) and `c` (farad)",
    "timer_555_parts": "struct with `ra` and `rb` (ohm)",
    "parallel_exact": "struct with `numerator` and `denominator`",
    "delta_to_wye": "struct with `r_a`, `r_b` and `r_c` (ohm)",
    "wye_to_delta": "struct with `r_ab`, `r_bc` and `r_ca` (ohm)",
    "resistor_color_code": "row vector of the colour codes of the bands",
    "e_series_values": "row vector of the digits",
    "capacitor_from_mark": "capacitance in picofarad",
    "resistor_from_mark": "resistance in ohm",
    "adc_code": "code (a whole number)",
    "is_e_series": "1 or 0",
}

UNIT_EXACT = {
    "ratio": "ratio (above 0; for divider_best_pair, the output over the input, 0 to 1)",
    "resistance": "ohm", "voltage": "volt", "current": "ampere", "capacitance_f": "farad", "c": "farad",
    "total_min": "ohm", "total_max": "ohm", "db": "decibel", "dbm": "dBm", "watt": "watt", "percent": "percent",
    "tolerance_percent": "percent", "series": "E series: 3, 6, 12, 24, 48, 96 or 192", "gauge": "AWG gauge (-3 is 4/0)",
    "bits": "bits (1 to 24)", "code": "converter code (whole number)", "bands": "number of bands",
    "q": "none (quality factor)", "gain": "none", "noise_gain": "none", "duty": "none (0.5 to 1)",
    "text": "text", "values": "list of numbers", "value": "unit of the part", "resistivity_ohm_m": "ohm metre",
    "gauge_": "", "diameter_mm": "millimetre", "area_m2": "square metre", "length_m": "metre",
}
UNIT_SUFFIX = [("_hz", "hertz"), ("_ah", "ampere hour"), ("_mm", "millimetre"), ("_rad", "radian"),
               ("_percent", "percent"), ("_ppm", "ppm"), ("_f", "farad"), ("_h", "henry"), ("_s", "second"),
               ("_w", "watt"), ("_j", "joule"), ("_a", "ampere"), ("_m", "metre")]

EXAMPLE = {"r": "1000", "c": "1e-6", "v_in": "5", "v_ref": "3.3", "v_supply": "5", "v_forward": "2",
           "v_start": "5", "v_target": "3", "v_plus": "1", "v_minus": "0.9", "v_load": "5", "frequency_hz": "1000",
           "inductance_h": "0.01", "capacitance_f": "1e-6", "current": "0.01", "current_a": "0.02", "i_in": "0.01",
           "time_s": "0.001", "series": "12", "ratio": "0.5", "length_m": "10", "area_m2": "1e-6",
           "resistivity_ohm_m": "1.68e-8", "gauge": "10", "diameter_mm": "1", "bits": "8", "code": "100",
           "gain": "100", "gain_bandwidth_hz": "1e6", "noise_gain": "10", "center_hz": "1000", "q": "10",
           "capacity_ah": "2", "db": "20", "dbm": "10", "watt": "0.001", "percent": "5", "tolerance_percent": "5",
           "total_min": "1000", "total_max": "100000", "c_min_f": "1e-9", "c_max_f": "1e-6", "duty": "0.6",
           "value": "4700", "voltage": "5", "resistance": "1000", "values": "[10 20 30]", "text": "'4K7'",
           "bands": "[1 2 3 4]", "ra": "1000", "rb": "2000", "r_ab": "10", "r_bc": "20", "r_ca": "30",
           "r_a": "10", "r_b": "20", "r_c": "30", "r1": "100", "r2": "200", "r3": "300", "r4": "400",
           "r_f": "10000", "r_in": "1000", "r_g": "1000", "r_top": "1000", "r_bottom": "1000",
           "r_load": "10000", "r_branch": "1000", "r_other": "2000"}
EXAMPLE_FN = {
    "adc_code": {"v_in": "1"}, "adc_voltage": {"code": "100"}, "capacitor_from_mark": {"text": "'104'"},
    "db_from_power_ratio": {"ratio": "10"}, "db_from_amplitude_ratio": {"ratio": "10"},
    "parallel_exact": {"values": "[2 3]"}, "resistor_color_code": {"bands": "4", "value": "4700"},
    "resistor_from_colors": {"bands": "[4 7 2 10]"}, "e_series_values": {},
    "timer_555_parts": {"c": "1e-6", "frequency_hz": "1000"}, "rc_pair_for_cutoff": {"frequency_hz": "1000"},
    "led_resistor": {"v_supply": "5", "v_forward": "2", "current_a": "0.02"},
    "rc_time_to_voltage": {"v_in": "5", "v_target": "3"}, "tolerance": {"value": "4700", "percent": "5"},
    "wire_resistance": {},
    "divider_from_e_series": {"v_in": "12", "v_out": "5", "series": "12", "total_min": "10000", "total_max": "50000"},
    "led_resistor_from_e_series": {"v_supply": "12", "v_forward": "3.2", "current_a": "0.02",
                                   "leds_in_series": "1"},
    "wire_voltage_drop": {"current_a": "10", "length_m": "25", "area_mm2": "2.5", "resistivity_ohm_m": "1.7e-8",
                          "v_supply": "230", "circuit": "0"}, "awg_from_diameter_mm": {"diameter_mm": "1"},
}


def unit_of(name):
    if name in UNIT_EXACT:
        return UNIT_EXACT[name]
    if re.fullmatch(r"r\d?|r_[a-z]+|ra|rb", name):
        return "ohm"
    if name.startswith("v_"):
        return "volt"
    if name.startswith("i_"):
        return "ampere"
    for suffix, unit in UNIT_SUFFIX:
        if name.endswith(suffix):
            return unit
    return "none"


def parse_header(text):
    structs = {}
    for m in re.finditer(r"typedef struct \{(.*?)\} (\w+);", text):
        names = re.findall(r"(\w+)(?:\[\d+\])?;", m.group(1))
        structs[m.group(2)] = names
    funcs = []
    for m in re.finditer(r"int32_t rm_circuits_(\w+)\((.*?)\);", text):
        if m.group(1).endswith(("_f32", "_ratio", "_i64")) and ("rm_circuits_" + m.group(1)).rsplit("_", 1)[0] + "(" in text:
            continue  # Number forms are supplied by the MATLAB task.
        params = []
        for part in m.group(2).split(","):
            part = part.strip()
            mm = re.fullmatch(r"(const )?([\w ]+?)\s*(\*?)\s*(\w+)", part)
            if mm is None:
                raise ValueError(f"cannot parse parameter: {part}")
            params.append((bool(mm.group(1)), mm.group(2).strip(), bool(mm.group(3)), mm.group(4)))
        funcs.append((m.group(1), params[:-1]))
    return structs, funcs


def classify(name, params, structs):
    """Returns (inputs, outputs). inputs: (kind, arg, ctype); outputs: (decl, call, fields)."""
    inputs, outs = [], []
    if name == "e_series_values":
        return [("num", "series", "int32_t")], []
    i = 0
    while i < len(params):
        const, ctype, ptr, arg = params[i]
        if ptr and const:
            nxt = params[i + 1]
            kind = "text" if ctype == "uint8_t" else "vec"
            inputs.append((kind, arg.replace("_ptr", ""), ctype))
            i += 2
            if nxt[3] != "len":
                raise ValueError(name)
            continue
        if ptr:
            outs.append((ctype, arg))
        else:
            inputs.append(("num", arg, ctype))
        i += 1
    return inputs, outs


def build_out(name, outs, structs):
    """Returns the C declarations, call arguments and the fields (field, C expression)."""
    decl, call, fields = [], [], []
    if name in ARRAY_OUT:
        return ["double o0[3];"], ["o0"], [(f, f"o0[{k}]") for k, f in enumerate(ARRAY_OUT[name])]
    for j, (ctype, arg) in enumerate(outs):
        if ctype in structs:
            decl.append(f"{ctype} o{j};")
            fields += [(f, f"o{j}.{f}") for f in structs[ctype]]
        else:
            decl.append(f"{ctype} o{j};")
            fields.append((arg, f"o{j}"))
        call.append(f"&o{j}")
    return decl, call, fields


PRELUDE = '''/* ricemath_circuits_mex.c: MEX gateway of the MATLAB and Octave package over capi/.
 * Written by tools/gen_matlab.py. Do not edit by hand.
 * Call: ricemath_circuits_mex("name", arg1, arg2, ...). Arrays work element by element. */
#include <math.h>
#include <stdio.h>
#include <string.h>
#include "mex.h"
#include "ricemath_circuits.h"

static const char *const KINDS[] = {"ok", "invalid", "length", "overflow", "null", "internal"};

static void fail(int32_t status, const rm_circuits_detail_t *d) {
    char id[64];
    int k = (status >= 1 && status <= 5) ? (int)status : 5;
    (void)sprintf(id, "ricemath:circuits:%s", KINDS[k]);
    mexErrMsgIdAndTxt(id, "%s: %s", d->argument, d->reason);
}

static void bad(const char *fn, const char *arg, const char *why) {
    mexErrMsgIdAndTxt("ricemath:circuits:invalid", "%s: %s: %s", fn, arg, why);
}

/* Reads a whole number argument from a double. */
static double whole(const char *fn, const char *arg, double x, double lo, double hi) {
    if (!(x == floor(x)) || x < lo || x > hi) {
        bad(fn, arg, "must be a whole number in range");
    }
    return x;
}

static int32_t series_index(const char *fn, double x) {
    static const double S[] = {3, 6, 12, 24, 48, 96, 192};
    int i;
    for (i = 0; i < 7; i++) {
        if (x == S[i]) {
            return (int32_t)i;
        }
    }
    bad(fn, "series", "must be 3, 6, 12, 24, 48, 96 or 192");
    return 0;
}

/* Checks the inputs and finds the shape of the result: all inputs have one size or are scalars. */
static const mxArray *shape(const char *fn, const char *const *names, int count, int nrhs, const mxArray **in,
                            size_t *n) {
    const mxArray *src = in[0];
    int i;
    *n = 1;
    if (nrhs != count) {
        mexErrMsgIdAndTxt("ricemath:circuits:arguments", "%s: expected %d inputs", fn, count);
    }
    for (i = 0; i < count; i++) {
        size_t m;
        if (!mxIsChar(in[i]) && (!mxIsDouble(in[i]) || mxIsComplex(in[i]))) {
            bad(fn, names[i], "must be a real double array");
        }
        m = mxGetNumberOfElements(in[i]);
        if (m != 1) {
            if (*n != 1 && m != *n) {
                bad(fn, names[i], "must have the same size as the other array inputs");
            }
            *n = m;
            src = in[i];
        }
    }
    return src;
}

static mxArray *make(const mxArray *src, size_t n) {
    return n == 1 ? mxCreateDoubleScalar(0.0)
                  : mxCreateNumericArray(mxGetNumberOfDimensions(src), mxGetDimensions(src), mxDOUBLE_CLASS, mxREAL);
}
'''


MEX_FUNCTION = '''void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[]) {
    char *name;
    size_t i;
    (void)nlhs;
    if (nrhs < 1 || !mxIsChar(prhs[0])) {
        mexErrMsgIdAndTxt("ricemath:circuits:arguments", "the first input must be the function name");
    }
    name = mxArrayToString(prhs[0]);
    for (i = 0; i < sizeof TABLE / sizeof TABLE[0]; i++) {
        if (strcmp(TABLE[i].name, name) == 0) {
            TABLE[i].fn(nrhs - 1, prhs + 1, plhs);
            return;
        }
    }
    mexErrMsgIdAndTxt("ricemath:circuits:arguments", "unknown function %s", name);
}
'''



def _special_resistor(body):
    body += ['    size_t n; int32_t o[8]; rm_circuits_detail_t d; size_t b, k; mxArray *r; double *p;',
             '    (void)shape("resistor_color_code", names, 3, nrhs, in, &n);',
             '    b = (size_t)whole("resistor_color_code", "bands", mxGetScalar(in[2]), 0, 5);',
             '    memset(&d, 0, sizeof d);',
             '    {',
             '        int32_t st = rm_circuits_resistor_color_code(mxGetScalar(in[0]), mxGetScalar(in[1]), b, o, &d);',
             '        if (st) { fail(st, &d); }',
             '    }',
             '    r = mxCreateDoubleMatrix(1, (mwSize)b, mxREAL); p = mxGetPr(r);',
             '    for (k = 0; k < b; k++) { p[k] = (double)o[k]; }',
             '    res[0] = r;', "}\n"]


def _special_series(body):
    body += ['    size_t n, needed = 0, k; uint16_t o[256]; rm_circuits_detail_t d; mxArray *r; double *p;',
             '    (void)shape("e_series_values", names, 1, nrhs, in, &n);',
             '    memset(&d, 0, sizeof d);',
             '    {',
             '        int32_t st = rm_circuits_e_series_values(series_index("e_series_values", mxGetScalar(in[0])), o, 256, &needed, &d);',
             '        if (st) { fail(st, &d); }',
             '    }',
             '    r = mxCreateDoubleMatrix(1, (mwSize)needed, mxREAL); p = mxGetPr(r);',
             '    for (k = 0; k < needed; k++) { p[k] = (double)o[k]; }',
             '    res[0] = r;', "}\n"]


SPECIAL = {"resistor_color_code": _special_resistor, "e_series_values": _special_series}


def _num_arg(name, arg, ctype, idx):
    if arg == "series":
        return f'series_index("{name}", x{idx})'
    if ctype == "double":
        return f"x{idx}"
    lo, hi = ("-1e9", "1e9") if ctype == "int32_t" else ("0", "4294967295.0")
    return f'({ctype})whole("{name}", "{arg}", x{idx}, {lo}, {hi})'


def _vec_arg(name, arg, ctype, idx):
    pre = [f"    len{idx} = mxGetNumberOfElements(in[{idx}]);",
           f"    v{idx} = (const double *)mxGetPr(in[{idx}]);"]
    if ctype == "double":
        return pre, [f"v{idx}", f"len{idx}"]
    pre.append(f"    w{idx} = ({ctype} *)mxMalloc((len{idx} + 1) * sizeof({ctype}));")
    pre.append(f'    for (k = 0; k < len{idx}; k++) {{ w{idx}[k] = ({ctype})whole("{name}", "{arg}", v{idx}[k], 0, 1e18); }}')
    return pre, [f"w{idx}", f"len{idx}"]


def _text_arg(name, arg, idx):
    pre = [f'    if (!mxIsChar(in[{idx}])) {{ bad("{name}", "{arg}", "must be text"); }}',
           f"    t{idx} = mxArrayToString(in[{idx}]);"]
    return pre, [f"(const uint8_t *)t{idx}", f"strlen(t{idx})"]


def _input_args(name, inputs):
    args, pre = [], []
    for idx, (kind, arg, ctype) in enumerate(inputs):
        if kind == "num":
            args.append(_num_arg(name, arg, ctype, idx))
        elif kind == "text":
            p, a = _text_arg(name, arg, idx)
            pre += p
            args += a
        else:
            p, a = _vec_arg(name, arg, ctype, idx)
            pre += p
            args += a
    return args, pre


def _input_decls(inputs):
    decls = []
    for idx, (kind, _arg, ctype) in enumerate(inputs):
        if kind == "text":
            decls.append(f"    char *t{idx};")
        elif kind == "vec":
            decls.append(f"    size_t len{idx}; const double *v{idx};")
            if ctype != "double":
                decls.append(f"    {ctype} *w{idx};")
    return decls


def _result_tail(fields, single):
    if single:
        return ["    res[0] = a0;"]
    nf = len(fields)
    fl = ", ".join(f'"{f}"' for f, _ in fields)
    tail = [f"    {{ static const char *f[] = {{{fl}}}; mxArray *s = mxCreateStructMatrix(1, 1, {nf}, f);"]
    tail += [f'      mxSetField(s, 0, f[{f}], a{f});' for f in range(nf)]
    tail.append("      res[0] = s; }")
    return tail


def _generic(name, inputs, outs, structs, body):
    decl, call, fields = build_out(name, outs, structs)
    single = len(fields) == 1 and fields[0][0] == "out"
    vec = [x for x in inputs if x[0] != "num"]
    args, pre = _input_args(name, inputs)
    nums = [i for i, x in enumerate(inputs) if x[0] == "num"]
    nf = len(fields)
    body += ["    size_t n, k;", "    const mxArray *src;", "    rm_circuits_detail_t d;", "    int32_t st;"]
    body += [f"    {x}" for x in decl]
    body += [f"    mxArray *a{f}; double *p{f};" for f in range(nf)]
    body += _input_decls(inputs)
    if nums:
        body.append("    double " + ", ".join(f"x{i}" for i in nums) + ";")
    if vec:
        body.append("    n = 1; src = in[0];")
        body.append(f'    (void)shape("{name}", names, {len(inputs)}, nrhs, in, &n); n = 1;')
    else:
        body.append(f'    src = shape("{name}", names, {len(inputs)}, nrhs, in, &n);')
    body += pre
    body += [f"    a{f} = make(src, n); p{f} = mxGetPr(a{f});" for f in range(nf)]
    body.append("    for (k = 0; k < n; k++) {")
    body += [f"        x{i} = mxGetPr(in[{i}])[mxGetNumberOfElements(in[{i}]) == 1 ? 0 : k];" for i in nums]
    body.append("        memset(&d, 0, sizeof d);")
    body.append(f"        st = rm_circuits_{name}({', '.join(args + call)}, &d);")
    body.append("        if (st) { fail(st, &d); }")
    body += [f"        p{f}[k] = (double){expr};" for f, (_, expr) in enumerate(fields)]
    body.append("    }")
    body += _result_tail(fields, single)
    body.append("}\n")


def gateway(structs, funcs):
    out = [PRELUDE]
    table = []
    for name, _params in funcs:
        if re.search(r"_(u|propagate)$", name):
            continue
        inputs, outs = classify(name, _params, structs)
        table.append(name)
        names = ", ".join(f'"{a}"' for _, a, _ in inputs)
        body = [f"static void f_{name}(int nrhs, const mxArray **in, mxArray **res) {{",
                f"    static const char *const names[] = {{{names}}};"]
        if name in SPECIAL:
            SPECIAL[name](body)
        else:
            _generic(name, inputs, outs, structs, body)
        out.append("\n".join(body))
    out.append("typedef void (*handler)(int, const mxArray **, mxArray **);")
    out.append("static const struct { const char *name; handler fn; } TABLE[] = {")
    out += [f'    {{"{n}", f_{n}}},' for n in table]
    out.append("};\n")
    out.append(MEX_FUNCTION)
    return "\n".join(out), table



def example_args(name, inputs):
    over = EXAMPLE_FN.get(name, {})
    return [over.get(a) or EXAMPLE[a] for _, a, _ in inputs]


def m_file(name, inputs, outs, structs):
    unit_lines = [f"%   {a}  {unit_of(a)}" for _, a, _ in inputs]
    arglist = ", ".join(a for _, a, _ in inputs)
    example = f"ricemath.circuits.{name}({', '.join(example_args(name, inputs))})"
    result = RESULT_TEXT.get(name, "array of the size of the inputs")
    return f"""function result = {name}({arglist})
%{name.upper()}  {DESC[name]}
%   result = ricemath.circuits.{name}({arglist})
%
%   Inputs (with units):
{chr(10).join(unit_lines)}
%   Arrays work element by element: array inputs must have the same size, or be scalar.
%
%   Output:
%   result  {result}
%
%   Errors: the identifier is ricemath:circuits:<kind>, with kind invalid, length,
%   overflow, null or internal. The message starts with the name of the argument.
%
%   Example:
%   {example}
if nargin ~= {len(inputs)}
    error('ricemath:circuits:arguments', '{name}: expected {len(inputs)} inputs');
end
result = ricemath_circuits_mex('{name}'{''.join(', ' + a for _, a, _ in inputs)});
end
"""


LANGUAGES = '**Languages:** [Rust](https://github.com/ricemath/ricemath-circuits/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-circuits/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-circuits/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-circuits/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-circuits/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-circuits/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-circuits/blob/main/perl/README.md) | [Java](https://github.com/ricemath/ricemath-circuits/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-circuits/blob/main/ada/README.md) | [Kotlin](https://github.com/ricemath/ricemath-circuits/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-circuits/blob/main/fortran/README.md) | [COBOL](https://github.com/ricemath/ricemath-circuits/blob/main/cobol/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-circuits/blob/main/matlab/README.md) | [C# and .NET](https://github.com/ricemath/ricemath-circuits/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-circuits/blob/main/excel/README.md) | [PHP](https://github.com/ricemath/ricemath-circuits/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-circuits/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-circuits/blob/main/vb/README.md)'
FOOTER = '---\n**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.\n\nCopyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-MIT) or the [Apache Licence 2.0](https://github.com/ricemath/ricemath-circuits/blob/main/LICENSE-APACHE), at your option.\n\n<!-- user-page -->\n'


def page(funcs, structs):
    lines = ["# ricemath-circuits for MATLAB and Octave", "", LANGUAGES, "",
             "Everyday electronics formulas with tolerances: standard resistor values, colour codes, dividers, filters",
             "and timers. Every function is in the package `ricemath.circuits`.", "",
             "## Install", "",
             "1. Build the library of the C interface: `cargo build --release -p ricemath-circuits-capi`.",
             ("2. In Octave, build the gateway: `mkoctfile --mex -Icapi/include -o matlab/ricemath_circuits_mex.mex "
              "matlab/src/ricemath_circuits_mex.c target/release/libricemath_circuits_capi.a -lm -lpthread -ldl`."),
             "3. Add the folder `matlab` to the path: `addpath('matlab')`.", "",
             "## Example", "",
             "```matlab", "r = ricemath.circuits.led_resistor(5, 2, 0.02)", "```", "",
             "Output:", "", "```text", "r = 150", "```", "",
             "Arrays work element by element. `ricemath.circuits.led_resistor([5 12], 2, 0.02)` gives `150 500`.", "",
             "## Errors", "",
             "A call that the library refuses stops with an error. Its identifier is `ricemath:circuits:<kind>`.",
             "The kinds are `invalid` (a value is out of range), `length` (a list has a wrong size), `overflow`",
             "(a result is too large), `null` and `internal`. A call with the wrong number of inputs has the kind",
             "`arguments`. The message starts with the name of the argument.", "",
             "```matlab", "try", "    ricemath.circuits.led_resistor(2, 5, 0.02)", "catch err", "    disp(err.identifier)",
             "    disp(err.message)", "end", "```", "", "Output:", "", "```text", "ricemath:circuits:invalid",
             "ricemath_circuits_mex: v_supply: must be above v_forward", "```", "",
             "## What the package has not", "",
             "The forms with uncertainty (`_u` and `_propagate`) of the C interface are not in this package:",
             "the reason is that a plain call has one result and these forms have a set of results with a correlation",
             "matrix. Use the plain function. All other functions of the library are here.", "",
             "## Functions", "",
             "Units: any unit of the part for a resistance, capacitance or inductance (ohm, farad, henry). Valid values",
             "are 1e-12 to 1e15. A series is 3, 6, 12, 24, 48, 96 or 192 (E3 to E192). Colour codes: 0 black, 1 brown,",
             "2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white, 10 gold, 11 silver, 12 none.", ""]
    for name, params in funcs:
        if re.search(r"_(u|propagate)$", name):
            continue
        inputs, _ = classify(name, params, structs)
        lines.append(f"### {name}")
        lines.append("")
        lines.append(DESC[name])
        lines.append("")
        for _, a, _ in inputs:
            lines.append(f"- `{a}`: {unit_of(a)}")
        lines.append(f"- result: {RESULT_TEXT.get(name, 'array of the size of the inputs')}")
        lines.append("")
    lines += ["## Release notes", "", "- 0.1.0: first release. One function for each plain function of the C interface.", ""]
    lines += ["## Number types", "",
              "The C names ending in `_f32`, `_ratio` and `_i64` have no wrapper here:",
              "the forms of this language come with its own task.", ""]
    lines += ["## Technical notes", "", "Run `tools/gate.sh` to build and test everything.", ""]
    lines += FOOTER.split("\n")
    return "\n".join(lines)


def main():
    check = "--check" in sys.argv
    structs, funcs = parse_header(HEADER.read_text(encoding="utf-8"))
    source, table = gateway(structs, funcs)
    missing = [n for n in table if n not in DESC]
    if missing:
        sys.exit("gen_matlab: no description for " + ", ".join(missing))
    files = {GATEWAY: source, PAGE: page(funcs, structs)}
    if check:
        for path, text in files.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"gen_matlab: {path.relative_to(ROOT)} is not current; run tools/gen_matlab.py")
        print(f"gen_matlab: {len(table)} functions, files current")
        return
    for path, text in files.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
    PACKAGE.mkdir(parents=True, exist_ok=True)
    for old in PACKAGE.glob("*.m"):
        old.unlink()
    for name, params in funcs:
        if name in table:
            inputs, outs = classify(name, params, structs)
            (PACKAGE / f"{name}.m").write_text(m_file(name, inputs, outs, structs), encoding="utf-8")
    print(f"gen_matlab: {len(table)} functions written")


if __name__ == "__main__":
    main()
