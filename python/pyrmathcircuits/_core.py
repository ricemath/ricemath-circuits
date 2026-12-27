"""Marshalling of Python values over the C library with ctypes. Buffers stay inside this module."""
from __future__ import annotations

import ctypes
import os
import sys
from collections.abc import Callable, Sequence
from fractions import Fraction
from pathlib import Path
from typing import Any

from .errors import make_error

SERIES = ("E3", "E6", "E12", "E24", "E48", "E96", "E192")
COLORS = ("black", "brown", "red", "orange", "yellow", "green", "blue", "violet", "grey", "white", "gold",
          "silver", "none")
WARNINGS = ("none", "near_limit", "outside_calibration")
PAIR_KINDS = ("single", "series", "parallel")


class _Detail(ctypes.Structure):
    _fields_ = [("kind", ctypes.c_int32), ("argument", ctypes.c_char * 32), ("reason", ctypes.c_char * 96)]


class _Measured(ctypes.Structure):
    _fields_ = [("value", ctypes.c_double), ("std_dev", ctypes.c_double)]


class _Uncertain(ctypes.Structure):
    _fields_ = [("value", ctypes.c_double), ("std_dev", ctypes.c_double), ("warning", ctypes.c_int32)]


class _Astable(ctypes.Structure):
    _fields_ = [(n, ctypes.c_double) for n in ("time_high_s", "time_low_s", "period_s", "frequency_hz", "duty")]


class _LedChoice(ctypes.Structure):
    _fields_ = [(n, ctypes.c_double) for n in ("exact_ohm", "resistor_ohm", "real_current_a", "resistor_power_w",
                                               "led_power_w", "supply_power_w", "efficiency")]


class _DividerChoice(ctypes.Structure):
    _fields_ = [(n, ctypes.c_double) for n in ("r_top", "r_bottom", "real_v_out", "error_percent", "current_a",
                                               "power_top_w", "power_bottom_w", "source_resistance_ohm")]


class _WireDrop(ctypes.Structure):
    _fields_ = [(n, ctypes.c_double) for n in ("resistance_ohm", "drop_v", "drop_percent", "load_voltage_v",
                                               "loss_w")]


class _Impedance(ctypes.Structure):
    _fields_ = [(n, ctypes.c_double) for n in ("real", "imag", "magnitude", "phase_rad")]


class _Pair(ctypes.Structure):
    _fields_ = [("kind", ctypes.c_int32), ("first", ctypes.c_double), ("second", ctypes.c_double),
                ("value", ctypes.c_double)]


class _RColors(ctypes.Structure):
    _fields_ = [("value", ctypes.c_double), ("tolerance_percent", ctypes.c_double),
                ("has_temp_coeff", ctypes.c_int32), ("temp_coeff_ppm", ctypes.c_double)]


_SCALAR_OUT = {"f64": ctypes.c_double, "u32": ctypes.c_uint32, "i32": ctypes.c_int32, "bool": ctypes.c_int32,
               "u64": ctypes.c_uint64, "measured": _Measured, "uncertain": _Uncertain, "astable": _Astable,
               "ledchoice": _LedChoice, "wiredrop": _WireDrop, "dividerchoice": _DividerChoice,
               "impedance": _Impedance, "pair": _Pair, "rcolors": _RColors}
_RANGE = {"u32": (0, 2**32 - 1), "i32": (-(2**31), 2**31 - 1), "usize": (0, 2**64 - 1), "u64": (0, 2**64 - 1)}

_lib: ctypes.CDLL | None = None


def _library_path() -> Path:
    env = os.environ.get("RICEMATH_CIRCUITS_LIB")
    if env:
        return Path(env)
    here = Path(__file__).resolve().parent
    names = {"win32": "ricemath_circuits_capi.dll", "darwin": "libricemath_circuits_capi.dylib"}
    name = names.get(sys.platform, "libricemath_circuits_capi.so")
    bundled = here / "_lib" / name
    return bundled if bundled.is_file() else here / name


def library() -> ctypes.CDLL:
    """Loads the C library once. The wheel holds it next to this file; RICEMATH_CIRCUITS_LIB overrides."""
    global _lib
    if _lib is None:
        path = _library_path()
        try:
            _lib = ctypes.CDLL(str(path))
        except OSError as error:
            raise make_error(5, "library", f"cannot load {path.name}: {error}") from None
    return _lib


def _number(value: Any, name: str) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise make_error(1, name, "must be a number")
    return float(value)


def _integer(value: Any, name: str, kind: str) -> int:
    if isinstance(value, bool) or not isinstance(value, int):
        raise make_error(1, name, "must be an integer")
    low, high = _RANGE[kind]
    if not low <= value <= high:
        raise make_error(3, name, f"must be from {low} to {high}")
    return value


def _series(value: Any, name: str) -> int:
    if value not in SERIES:
        raise make_error(1, name, "must be one of " + ", ".join(SERIES))
    return SERIES.index(value)


def _color(value: Any, name: str) -> int:
    if value not in COLORS:
        raise make_error(1, name, "must be one of " + ", ".join(COLORS))
    return COLORS.index(value)


def _pair_in(value: Any, name: str) -> tuple[float, float]:
    if isinstance(value, (str, bytes)) or not isinstance(value, Sequence) or len(value) != 2:
        raise make_error(1, name, "must be a pair (value, std_dev)")
    return _number(value[0], name + ".value"), _number(value[1], name + ".std_dev")


def _sequence(value: Any, name: str) -> Sequence[Any]:
    if isinstance(value, (str, bytes)) or not isinstance(value, Sequence):
        raise make_error(1, name, "must be a list")
    return value


def _doubles(value: Any, name: str) -> Any:
    items = [_number(x, name) for x in _sequence(value, name)]
    return (ctypes.c_double * max(1, len(items)))(*items), len(items)


def _put(spec: dict[str, Any], value: Any) -> list[Any]:
    """Converts one Python argument to the C arguments."""
    kind, name = spec["t"], spec["n"]
    if kind == "f64":
        return [ctypes.c_double(_number(value, name))]
    if kind in ("i32", "u32", "u64"):
        ctype = {"i32": ctypes.c_int32, "u32": ctypes.c_uint32, "u64": ctypes.c_uint64}[kind]
        return [ctype(_integer(value, name, kind))]
    if kind == "usize":
        return [ctypes.c_size_t(_integer(value, name, kind))]
    if kind == "series":
        return [ctypes.c_int32(_series(value, name))]
    if kind == "measured":
        a, b = _pair_in(value, name)
        return [_Measured(a, b)]
    if kind == "f64s":
        array, n = _doubles(value, name)
        return [array, ctypes.c_size_t(n)]
    if kind == "u64s":
        items = [_integer(x, name, "u64") for x in _sequence(value, name)]
        return [(ctypes.c_uint64 * max(1, len(items)))(*items), ctypes.c_size_t(len(items))]
    if kind == "colors":
        items = [_color(x, name) for x in _sequence(value, name)]
        return [(ctypes.c_int32 * max(1, len(items)))(*items), ctypes.c_size_t(len(items))]
    if kind == "measureds":
        pairs = [_pair_in(x, name) for x in _sequence(value, name)]
        return [(_Measured * max(1, len(pairs)))(*[_Measured(a, b) for a, b in pairs]), ctypes.c_size_t(len(pairs))]
    if kind == "text":
        if not isinstance(value, str):
            raise make_error(1, name, "must be a string")
        data = value.encode("utf-8")
        return [ctypes.create_string_buffer(data, max(1, len(data))), ctypes.c_size_t(len(data))]
    raise AssertionError(kind)


def _flat(value: Any, name: str) -> Any:
    items: list[Any] = []
    for row in _sequence(value, name):
        if isinstance(row, Sequence) and not isinstance(row, (str, bytes)):
            items.extend(row)
        else:
            items.append(row)
    return items


def _uncertain(c: _Uncertain) -> list[Any]:
    return [c.value, c.std_dev, WARNINGS[c.warning] if 0 <= c.warning < 3 else "none"]


_FIELDS = {
    "measured": ("value", "std_dev"),
    "astable": ("time_high_s", "time_low_s", "period_s", "frequency_hz", "duty"),
    "ledchoice": ("exact_ohm", "resistor_ohm", "real_current_a", "resistor_power_w", "led_power_w",
                  "supply_power_w", "efficiency"),
    "dividerchoice": ("r_top", "r_bottom", "real_v_out", "error_percent", "current_a", "power_top_w",
                      "power_bottom_w", "source_resistance_ohm"),
    "wiredrop": ("resistance_ohm", "drop_v", "drop_percent", "load_voltage_v", "loss_w"),
}


_SIMPLE: dict[str, Callable[[Any], Any]] = {
    "f64": lambda b: b.value,
    "u32": lambda b: b.value,
    "i32": lambda b: b.value,
    "u64": lambda b: b.value,
    "bool": lambda b: b.value != 0,
    "uncertain": _uncertain,
    "uncertains": lambda b: [_uncertain(c) for c in b],
    "impedance": lambda b: complex(b.real, b.imag),
}


def _read(spec: dict[str, Any], buffer: Any, count: int) -> Any:
    kind = spec["t"]
    if kind in _FIELDS:
        return [getattr(buffer, name) for name in _FIELDS[kind]]
    if kind in _SIMPLE:
        return _SIMPLE[kind](buffer)
    if kind == "pair":
        return [PAIR_KINDS[buffer.kind] if 0 <= buffer.kind < 3 else "single", buffer.first, buffer.second,
                buffer.value]
    if kind == "rcolors":
        return [buffer.value, buffer.tolerance_percent, buffer.temp_coeff_ppm if buffer.has_temp_coeff else None]
    if kind == "f64sOut":
        return list(buffer[:count])
    if kind == "colors":
        return [COLORS[c] if 0 <= c < len(COLORS) else "none" for c in buffer[:count]]
    raise AssertionError(kind)


def _fail(status: int, detail: _Detail) -> Exception:
    return make_error(status, detail.argument.decode("utf-8", "replace"), detail.reason.decode("utf-8", "replace"))


def call(sig: dict[str, Any], given: Sequence[Any]) -> Any:
    """Calls one C function. `sig` is an entry of the generated table; `given` are the Python arguments."""
    c_args: list[Any] = []
    named: dict[str, Any] = {}
    for spec, value in zip(sig["args"], given):
        named[spec["n"]] = value
        if spec["t"] == "group":
            values, n = _doubles(value[0], "values")
            devs, m = _doubles(value[1], "std_devs")
            size = spec["count"]
            if n != size:
                raise make_error(2, "values", f"must have {size} items")
            if m != size:
                raise make_error(2, "std_devs", f"must have {size} items")
            if value[2] is None:
                corr: Any = None
            else:
                corr, k = _doubles(_flat(value[2], "correlation"), "correlation")
                if k != size * size:
                    raise make_error(2, "correlation", f"must have {size * size} items")
            c_args += [values, devs, corr]
        else:
            c_args += _put(spec, value)
    outs: list[tuple[dict[str, Any], Any, int]] = []
    for spec in sig["outs"]:
        count = spec.get("count", 0)
        if isinstance(count, str):
            count = named[count]
            if isinstance(count, bool) or not isinstance(count, int) or not 0 <= count <= 8:
                raise make_error(1, "bands", "must be 3, 4 or 5")
        kind = spec["t"]
        if kind == "uncertains":
            buffer = (_Uncertain * count)()
        elif kind == "f64sOut":
            buffer = (ctypes.c_double * max(1, count))()
        elif kind == "colors":
            buffer = (ctypes.c_int32 * max(1, count))()
        else:
            buffer = _SCALAR_OUT[kind]()
        outs.append((spec, buffer, count))
    detail = _Detail()
    function = getattr(library(), sig["sym"])
    function.restype = ctypes.c_int32
    status = function(*c_args, *[ctypes.byref(b) if spec["t"] not in ("uncertains", "f64sOut", "colors") else b
                                 for spec, b, _ in outs], ctypes.byref(detail))
    if status != 0:
        raise _fail(status, detail)
    values_out = [_read(spec, b, count) for spec, b, count in outs]
    if sig["sym"].endswith("_parallel_exact"):
        return Fraction(values_out[0], values_out[1])
    return values_out[0] if len(values_out) == 1 else values_out


def e_series_values(series: str) -> list[int]:
    """The values of a series, as integers of three digits (E3 to E24) or of three digits for E48 to E192."""
    code = _series(series, "series")
    capacity = 192
    out = (ctypes.c_uint16 * capacity)()
    needed = ctypes.c_size_t(0)
    detail = _Detail()
    function = library().rm_circuits_e_series_values
    function.restype = ctypes.c_int32
    status = function(ctypes.c_int32(code), out, ctypes.c_size_t(capacity), ctypes.byref(needed), ctypes.byref(detail))
    if status != 0:
        raise _fail(status, detail)
    return list(out[: needed.value])


__all__ = ["call", "e_series_values", "library"]
