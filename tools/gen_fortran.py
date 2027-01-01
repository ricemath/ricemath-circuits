"""Writes fortran/src/ricemath_circuits.f90 and fortran/test/fixture_calls.f90 from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_fortran.py [--check]   (--check fails when a committed file differs)
Number forms belong to the Fortran task; this module binds the existing C functions.
For each plain function (only `double` inputs and one `double` result), it also writes
a short routine `circuits_<name>(inputs, result, status)`.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
OUT_MODULE = ROOT / "fortran" / "src" / "ricemath_circuits.f90"
OUT_CALLS = ROOT / "fortran" / "test" / "fixture_calls.f90"

STRUCTS = {"rm_circuits_detail_t": "circuits_detail_t", "rm_circuits_measured_t": "circuits_measured_t",
           "rm_circuits_uncertain_t": "circuits_uncertain_t", "rm_circuits_astable555_t": "circuits_astable555_t",
           "rm_circuits_led_resistor_choice_t": "circuits_led_resistor_choice_t",
           "rm_circuits_wire_voltage_drop_t": "circuits_wire_voltage_drop_t",
           "rm_circuits_divider_choice_t": "circuits_divider_choice_t",
           "rm_circuits_impedance_t": "circuits_impedance_t", "rm_circuits_pair_t": "circuits_pair_t",
           "rm_circuits_resistor_colors_t": "circuits_resistor_colors_t"}
SCALAR = {"double": "real(c_double)", "int32_t": "integer(c_int32_t)", "uint32_t": "integer(c_int32_t)",
          "size_t": "integer(c_size_t)", "uint16_t": "integer(c_int16_t)", "uint64_t": "integer(c_int64_t)",
          "uint8_t": "character(kind=c_char)"}

TYPES = """  integer(c_int32_t), parameter :: CIRCUITS_OK = 0, CIRCUITS_INVALID = 1, CIRCUITS_LENGTH = 2, &
    CIRCUITS_OVERFLOW = 3, CIRCUITS_NULL = 4, CIRCUITS_INTERNAL = 5

  type, bind(C) :: circuits_detail_t
    integer(c_int32_t) :: kind
    character(kind=c_char) :: argument(32)
    character(kind=c_char) :: reason(96)
  end type
  type, bind(C) :: circuits_measured_t
    real(c_double) :: value, std_dev
  end type
  type, bind(C) :: circuits_uncertain_t
    real(c_double) :: value, std_dev
    integer(c_int32_t) :: warning
  end type
  type, bind(C) :: circuits_astable555_t
    real(c_double) :: time_high_s, time_low_s, period_s, frequency_hz, duty
  end type
  type, bind(C) :: circuits_led_resistor_choice_t
    real(c_double) :: exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency
  end type
  type, bind(C) :: circuits_divider_choice_t
    real(c_double) :: r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm
  end type
  type, bind(C) :: circuits_wire_voltage_drop_t
    real(c_double) :: resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w
  end type
  type, bind(C) :: circuits_impedance_t
    real(c_double) :: real_part, imag, magnitude, phase_rad
  end type
  type, bind(C) :: circuits_pair_t
    integer(c_int32_t) :: kind
    real(c_double) :: first, second, value
  end type
  type, bind(C) :: circuits_resistor_colors_t
    real(c_double) :: value, tolerance_percent
    integer(c_int32_t) :: has_temp_coeff
    real(c_double) :: temp_coeff_ppm
  end type
"""


def parse(text):
    out = []
    for m in re.finditer(r"^int32_t rm_circuits_(\w+)\((.*)\);$", text, re.MULTILINE):
        name = m.group(1)
        if name.endswith(("_f32", "_ratio", "_i64")):
            base = name.rsplit("_", 1)[0]
            if f"int32_t rm_circuits_{base}(" in text:
                continue  # Number forms are supplied by the Fortran task.
        args = []
        for a in m.group(2).split(", "):
            a = a.strip()
            const = a.startswith("const ")
            a = a.replace("const ", "")
            ptr = "*" in a
            parsed = re.match(r"([\w]+)\s*\*?\s*(\w+)$", a.replace(" *", " ").replace("*", " "))
            if parsed is None:
                raise ValueError(f"cannot parse argument: {a}")
            ctype, name = parsed.groups()
            args.append((ctype, ptr, const, name))
        out.append((m.group(1), args))
    return out


def decl(ctype, ptr, const, name):
    if name == "detail":
        return "type(c_ptr), value :: detail"
    if ctype in STRUCTS:
        if ptr:
            return f"type({STRUCTS[ctype]}), intent({'in' if const else 'out'}) :: {name}" + ("(*)" if const else "")
        return f"type({STRUCTS[ctype]}), value :: {name}"
    kind = SCALAR[ctype]
    if not ptr:
        return f"{kind}, value :: {name}"
    if ctype == "uint8_t":
        return f"{kind}, intent(in) :: {name}(*)"
    if const or name in ("values", "std_devs", "correlation", "gradient"):
        return f"{kind}, intent({'in' if const else 'inout'}) :: {name}(*)"
    return f"{kind}, intent(out) :: {name}"


ARRAY_OUT = {("e_series_values", "out"), ("resistor_color_code", "out"), ("resistor_color_code_propagate", "colors"),
             ("resistor_color_code_u", "colors")}


def decl_for(fn, a):
    ctype, ptr, const, name = a
    if ptr and not const and (fn, name) in ARRAY_OUT:
        return f"{SCALAR[ctype]}, intent(out) :: {name}(*)"
    if ptr and not const and name == "gradient":
        return f"{SCALAR[ctype]}, intent(out) :: {name}(*)"
    return decl(ctype, ptr, const, name)


def plain(args):
    return (all(a[0] == "double" and not a[1] for a in args[:-2]) and args[-2][:2] == ("double", True)
            and args[-1][3] == "detail" and len(args) >= 3)


def generate(text):
    fns = parse(text)
    lines = ["! ricemath_circuits.f90: Fortran interface of ricemath-circuits.",
             "! Written by tools/gen_fortran.py from capi/include/ricemath_circuits.h. Do not edit by hand.",
             "module ricemath_circuits", "  use, intrinsic :: iso_c_binding", "  implicit none", "  private", "",
             "  public :: CIRCUITS_OK, CIRCUITS_INVALID, CIRCUITS_LENGTH, CIRCUITS_OVERFLOW, CIRCUITS_NULL, CIRCUITS_INTERNAL",
             "  public :: circuits_detail_t, circuits_measured_t, circuits_uncertain_t, circuits_astable555_t", 
             "  public :: circuits_led_resistor_choice_t, circuits_wire_voltage_drop_t, circuits_divider_choice_t",
             "  public :: circuits_impedance_t, circuits_pair_t, circuits_resistor_colors_t", ""]
    lines.append(TYPES)
    lines.append("  interface")
    for name, args in fns:
        names = ", &\n      ".join(", ".join(a[3] for a in args[i:i + 4]) for i in range(0, len(args), 4))
        lines.append(f"    function rm_circuits_{name}({names}) &")
        lines.append(f"      bind(C, name=\"rm_circuits_{name}\") result(status)")
        lines.append("      import")
        for a in args:
            lines.append("      " + decl_for(name, a))
        lines.append("      integer(c_int32_t) :: status")
        lines.append("    end function")
    lines.append("  end interface")
    pub = [f"rm_circuits_{n}" for n, _ in fns]
    simple = [(n, a) for n, a in fns if plain(a)]
    pub += [f"circuits_{n}" for n, _ in simple]
    for i in range(0, len(pub), 2):
        lines.append("  public :: " + ", ".join(pub[i:i + 2]))
    lines += ["", "contains", ""]
    for n, a in simple:
        ins = [x[3] for x in a[:-2]]
        lines.append(f"  subroutine circuits_{n}({', '.join(ins)}, out, status)")
        lines.append(f"    !! Plain call of rm_circuits_{n}. On an error `out` is unchanged and `status` is not 0.")
        for x in ins:
            lines.append(f"    real(c_double), intent(in) :: {x}")
        lines += ["    real(c_double), intent(inout) :: out", "    integer(c_int32_t), intent(out) :: status",
                  "    real(c_double) :: result", "    result = out",
                  f"    status = rm_circuits_{n}({', '.join(ins)}, result, c_null_ptr)",
                  "    if (status == CIRCUITS_OK) out = result", "  end subroutine", ""]
    lines.append("end module ricemath_circuits")
    module = "\n".join(lines) + "\n"

    calls = ["! fixture_calls.f90: calls a plain function by name. Written by tools/gen_fortran.py. Do not edit by hand.",
             "module fixture_calls", "  use, intrinsic :: iso_c_binding", "  use ricemath_circuits", "  implicit none",
             "contains", "  subroutine call_plain(name, x, n, out, status, found)",
             "    character(len=*), intent(in) :: name", "    real(c_double), intent(in) :: x(:)",
             "    integer, intent(in) :: n", "    real(c_double), intent(inout) :: out",
             "    integer(c_int32_t), intent(out) :: status", "    logical, intent(out) :: found",
             "    found = .true.", "    status = 0", "    select case (name)"]
    for n, a in simple:
        k = len(a) - 2
        args = ", ".join(f"x({i + 1})" for i in range(k))
        calls += [f"    case (\"{n}\")", f"      if (n /= {k}) then", "        found = .false.", "      else",
                  f"        call circuits_{n}({args}, out, status)", "      end if"]
    calls += ["    case default", "      found = .false.", "    end select", "  end subroutine", "end module fixture_calls"]
    return module, "\n".join(calls) + "\n"


def main():
    module, calls = generate(HEADER.read_text(encoding="utf-8"))
    if "--check" in sys.argv:
        if OUT_MODULE.read_text() != module or OUT_CALLS.read_text() != calls:
            sys.exit("gen_fortran: committed files differ; run tools/gen_fortran.py")
        return
    OUT_MODULE.write_text(module)
    OUT_CALLS.write_text(calls)


main()
