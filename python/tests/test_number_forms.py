"""Coverage, replay and boundary checks for every indexed Python number form."""
import csv
import ctypes
import importlib.util
import math
import subprocess
import sys
import unittest
from fractions import Fraction
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "python"))

import pyrmathcircuits as pm
from pyrmathcircuits._core import call, dispatch
from pyrmathcircuits._signatures import NUMBER_FORMS, SIGNATURES

# Reuse the number-form parser so example arguments come only from the index.
spec = importlib.util.spec_from_file_location("number_form_generator", ROOT / "tools/gen_number_forms.py")
generator = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = generator
spec.loader.exec_module(generator)


def index():
    with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as stream:
        return list(csv.DictReader(stream, delimiter="\t"))


def example(row):
    arguments = generator.split_top(row["example"])
    out = []
    for arg in arguments:
        if arg.startswith("&mut"):
            continue
        if arg.startswith("&["):
            out.append([float(generator.number(x)) for x in generator.items_of(arg)])
        elif "Series::" in arg:
            out.append(arg.split("::")[1])
        elif "WireCircuit::" in arg:
            out.append(1)
        elif row["function"] in ("resistor_from_mark", "capacitor_from_mark"):
            out.append(arg.strip('"'))
        else:
            out.append(float(generator.number(arg)))
    # Restore count and enum arguments, which are not real-number parameters.
    for i, param in enumerate(SIGNATURES[row["function"]]["args"]):
        if param["t"] in ("u32", "i32", "u64", "usize"):
            out[i] = int(out[i])
    return out


def real_map(sig, args, convert):
    out = []
    for param, value in zip(sig["args"], args):
        if param["t"] == "f64":
            value = convert(value)
        elif param["t"] == "f64s":
            value = [convert(x) for x in value]
        out.append(value)
    return out


def flattened(value):
    if isinstance(value, complex):
        return [value.real, value.imag]
    if isinstance(value, (list, tuple)):
        return [x for item in value for x in flattened(item)]
    return [value]


class NumberForms(unittest.TestCase):
    def test_index_has_generated_forms(self):
        header = (ROOT / "capi/include/ricemath_circuits.h").read_text(encoding="utf-8")
        for row in index():
            name = row["function"]
            for suffix, column in (("f32", "f32"), ("ratio", "ratio"), ("i64", "integer")):
                with self.subTest(name=name, form=suffix):
                    if row[column] == "-":
                        self.assertNotIn(suffix, NUMBER_FORMS.get(name, {}))
                        self.assertFalse(hasattr(pm, name + "_" + suffix))
                        continue
                    form = NUMBER_FORMS[name][suffix]
                    self.assertIn(form["sym"] + "(", header)
                    self.assertTrue(callable(getattr(pm, name + "_" + suffix)))

    def test_every_index_example_and_form(self):
        seen = set()
        for row in index():
            name = row["function"]
            if not NUMBER_FORMS.get(name):
                continue
            sig = SIGNATURES[name]
            args = example(row)
            for suffix in NUMBER_FORMS[name]:
                with self.subTest(name=name, form=suffix):
                    convert = {"f32": lambda x: ctypes.c_float(x).value,
                               "ratio": lambda x: Fraction(str(x)),
                               "i64": lambda x: max(1, round(x))}[suffix]
                    given = real_map(sig, args, convert)
                    plain_args = real_map(sig, given, float)
                    if suffix == "f32":
                        expected = call(sig, plain_args)
                        expected = [ctypes.c_float(x).value if isinstance(x, float) else x
                                    for x in flattened(expected)]
                    else:
                        try:
                            expected = flattened(call(sig, plain_args))
                        except pm.CircuitsError:
                            # Rounded integer examples can leave a function's domain.
                            with self.assertRaises(pm.CircuitsError):
                                getattr(pm, name + "_" + suffix)(*given)
                            seen.add((name, suffix))
                            continue
                    result = getattr(pm, name + "_" + suffix)(*given)
                    if NUMBER_FORMS[name][suffix]["outs"][0]["t"] == "ratio":
                        self.assertIsInstance(result, Fraction)
                        real_names = {a["n"]: Fraction(v) for a, v in zip(sig["args"], given)
                                      if a["t"] == "f64"}
                        formula = row["formula"].replace(" / ", " / ")
                        exact = eval(compile(formula, "<indexed formula>", "eval"), {"__builtins__": {}}, real_names)
                        self.assertEqual(result, exact)
                    else:
                        actual = flattened(result)
                        self.assertEqual(len(actual), len(expected))
                        for got, want in zip(actual, expected):
                            if isinstance(want, (int, float)):
                                self.assertEqual(got, want)
                            else:
                                self.assertEqual(got, want)
                    if suffix == "ratio" and any(a["t"] in ("f64", "f64s") for a in sig["args"]):
                        self.assertEqual(getattr(pm, name)(*given), result)
                    seen.add((name, suffix))
        self.assertEqual(seen, {(n, f) for n, forms in NUMBER_FORMS.items() for f in forms})

    def test_integer_boundaries_and_zero_denominator(self):
        big = 2**53 + 1
        self.assertEqual(pm.identity(big), Fraction(big))
        self.assertEqual(pm.identity(Fraction(big, 2)), Fraction(big, 2))
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.db_from_power_ratio(big)
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.ohms_law_voltage(big, 1.0)
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.ohms_law_voltage(1.0, big)
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.identity(2**63)
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.identity(Fraction(1, 2**63))
        with self.assertRaises(ZeroDivisionError):
            pm.identity(Fraction(1, 0))
        with self.assertRaises(pm.CircuitsError):
            pm.ohms_law_current(1, 0)
        for name in ("identity", "identity_f32", "identity_ratio", "identity_i64"):
            with self.subTest(name=name), self.assertRaises(pm.CircuitsError):
                getattr(pm, name)(True)
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.identity_f32(2.0**128)

    def test_mixed_types_select_plain_and_preserve_bits(self):
        for row in index():
            name = row["function"]
            if not NUMBER_FORMS.get(name):
                continue
            sig = SIGNATURES[name]
            args = example(row)
            with self.subTest(name=name):
                self.assertEqual(getattr(pm, name)(*args), call(sig, args))
        self.assertEqual(pm.ohms_law_voltage(Fraction(1, 2), 2.0), 1.0)
        self.assertIsInstance(pm.ohms_law_voltage(1, 2.0), float)

    def test_numpy_is_not_imported_by_the_package(self):
        script = ("import sys; sys.path.insert(0, " + repr(str(ROOT / "python")) + "); "
                  "import pyrmathcircuits; assert 'numpy' not in sys.modules")
        subprocess.run([sys.executable, "-I", "-c", script], check=True)

    def test_numpy_dispatch_when_available(self):
        try:
            import numpy as np
        except ImportError:
            self.skipTest("NumPy is optional")
        for row in index():
            name = row["function"]
            if "f32" not in NUMBER_FORMS.get(name, {}):
                continue
            sig = SIGNATURES[name]
            if not any(a["t"] in ("f64", "f64s") for a in sig["args"]):
                continue
            given = real_map(sig, example(row), np.float32)
            with self.subTest(name=name):
                with patch("pyrmathcircuits._core.call", wraps=call) as called:
                    got = dispatch(sig, given, NUMBER_FORMS[name])
                    self.assertEqual(called.call_args.args[0], NUMBER_FORMS[name]["f32"])
                self.assertEqual(got, getattr(pm, name + "_f32")(*given))
        self.assertTrue(math.isfinite(pm.identity(np.float32(2))))
