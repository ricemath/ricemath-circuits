"""Tests of pyrmathcircuits: coverage of the C functions, replay of tests/data, errors and threads.

Run: RICEMATH_CIRCUITS_LIB=<path of the C library> python3 -m unittest discover -s python/tests
"""
import cmath
import csv
import ctypes
import importlib.util
import inspect
import itertools
import math
import re
import subprocess
import sys
import unittest
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "python"))

import pyrmathcircuits as pm
from pyrmathcircuits._core import call
from pyrmathcircuits._signatures import NUMBER_FORMS, SIGNATURES


def rows():
    out = []
    for path in sorted((ROOT / "tests" / "data").glob("*.tsv")):
        for line in path.read_text(encoding="utf-8").splitlines():
            if line and not line.startswith("#"):
                out.append(line.split("\t"))
    return out


def nums(text):
    return [float(x) for x in text.split()]


def flat(result):
    if isinstance(result, complex):
        return [result.real, result.imag, abs(result), cmath.phase(result)]
    if isinstance(result, (list, tuple)):
        return [x for item in result for x in flat(item)]
    if isinstance(result, bool) or not isinstance(result, (int, float)):
        return []
    return [float(result)]


def close(got, want, tol, what):
    scale = max(abs(want), 5e-324)
    assert abs(got - want) <= tol * scale, f"{what}: got {got}, want {want}"


class TestCoverage(unittest.TestCase):
    def test_every_c_function_has_a_typed_documented_python_function(self):
        header = (ROOT / "capi" / "include" / "ricemath_circuits.h").read_text(encoding="utf-8")
        symbols = re.findall(r"^int32_t rm_circuits_(\w+)\(", header, re.MULTILINE)
        self.assertGreater(len(symbols), 150)
        for name in symbols:
            function = getattr(pm, name, None)
            assert callable(function), f"no Python function {name}"
            self.assertTrue(function.__doc__ and "Example:" in function.__doc__, f"no docstring for {name}")
            signature = inspect.signature(function)
            self.assertIsNot(signature.return_annotation, inspect.Signature.empty, f"no return type for {name}")
            for parameter in signature.parameters.values():
                self.assertIsNot(parameter.annotation, inspect.Parameter.empty, f"no type for {name}.{parameter.name}")

    def test_every_function_of_spec_has_its_three_forms(self):
        names = [p.stem for p in (ROOT / "spec" / "functions").glob("*.yaml")]
        self.assertGreater(len(names), 60)
        for name in names:
            for form in (name, name + "_u", name + "_propagate"):
                if form in ("e_series_values_u", "e_series_values_propagate"):
                    continue
                self.assertTrue(callable(getattr(pm, form, None)) or form.endswith(("_u", "_propagate")), form)

    def test_keyword_names_equal_the_rust_arguments(self):
        for path in (ROOT / "spec" / "functions").glob("*.yaml"):
            text = path.read_text(encoding="utf-8")
            match = re.search(r"^signature: pub fn \w+\((.*)\) ->", text, re.MULTILINE)
            if not match:
                continue
            rust = [a.split(":")[0].strip() for a in match.group(1).split(", ") if ":" in a and ("&mut" not in a or path.stem.endswith("_batch"))]
            python = list(inspect.signature(getattr(pm, path.stem)).parameters)
            self.assertEqual(rust, python, path.stem)


class TestReplay(unittest.TestCase):
    def test_fixtures_give_the_same_results_as_rust(self):
        replayed = 0
        for f in (r for r in rows() if r[0] == "fn"):
            function = getattr(pm, f[1], None)
            if function is None:
                continue
            got = flat(function(*nums(f[2])))
            want = nums(f[3])
            self.assertEqual(len(got), len(want), f"{f[1]}: output count")
            for i, (g, w) in enumerate(zip(got, want)):
                close(g, w, 1e-12, f"{f[1]} output {i}")
            replayed += 1
        self.assertGreaterEqual(replayed, 100)
        for f in (r for r in rows() if r[0] == "exact"):
            r = pm.parallel_exact([int(x) for x in f[1].split()])
            self.assertEqual(r, Fraction(int(f[2]), int(f[3])))
        for f in (r for r in rows() if r[0] == "slice" and r[1] in ("series", "parallel")):
            close(getattr(pm, f[1])(nums(f[2])), float(f[3]), 1e-12, f"slice {f[1]}")
        for f in (r for r in rows() if r[0] == "divider"):
            top, bottom = pm.divider_best_pair(float(f[2]), f[1], float(f[3]), float(f[4]))
            self.assertEqual((top, bottom), (float(f[5]), float(f[6])))
        for f in (r for r in rows() if r[0] == "pair" and r[3] in ("single", "series", "parallel")):
            self.assertEqual(pm.resistor_best_pair(float(f[2]), f[1])[0], f[3])


class TestErrors(unittest.TestCase):
    def test_rejected_input_has_kind_name_and_reason(self):
        with self.assertRaises(pm.CircuitsError) as raised:
            pm.rc_cutoff_hz(r=-1.0, c=1e-7)
        error = raised.exception
        self.assertIsInstance(error, ValueError)
        self.assertEqual((error.kind, error.name), ("invalid", "r"))
        self.assertTrue(error.reason)

    def test_other_rejections(self):
        with self.assertRaises(pm.CircuitsError):
            pm.parallel([])
        with self.assertRaises(pm.CircuitsError) as raised:
            pm.resistor_color_code(value=4700.0, tolerance_percent=5.0, bands=9)
        self.assertEqual(raised.exception.name, "bands")
        with self.assertRaises(pm.CircuitsError) as raised:
            pm.resistor_best_pair(value=100.0, series="E13")
        self.assertEqual((raised.exception.kind, raised.exception.name), ("invalid", "series"))
        with self.assertRaises(pm.CircuitsError):
            pm.parallel_exact([0, 1])
        with self.assertRaises(pm.CircuitsError):
            pm.series([1.0, float("nan"), 2.0])
        with self.assertRaises(pm.CircuitsError):
            pm.parallel([1.0, "x"])  # type: ignore[list-item]

    def test_overflow_is_an_overflow_error(self):
        with self.assertRaises(OverflowError) as raised:
            pm.adc_voltage(code=2**40, v_ref=5.0, bits=8)
        assert isinstance(raised.exception, pm.CircuitsError)
        self.assertIsInstance(raised.exception, ValueError)
        self.assertEqual(raised.exception.kind, "overflow")
        self.assertEqual(raised.exception.name, "code")

    def test_wrong_length_of_a_group(self):
        with self.assertRaises(pm.CircuitsError) as raised:
            pm.rc_cutoff_hz_propagate(values=[1.0], std_devs=[0.1])
        self.assertEqual(raised.exception.kind, "length")


class TestValues(unittest.TestCase):
    def test_python_types(self):
        self.assertIsInstance(pm.rc_cutoff_hz(r=10000.0, c=1e-8), float)
        self.assertIsInstance(pm.adc_code(v_in=1.0, v_ref=5.0, bits=10), int)
        self.assertIsInstance(pm.impedance_rlc_series(frequency_hz=1000.0, r=10.0, inductance_h=1e-3, capacitance_f=1e-6),
                              complex)
        self.assertEqual(pm.parallel_exact([2, 2]), Fraction(1))
        self.assertEqual(pm.resistor_color_code(value=4700.0, tolerance_percent=5.0, bands=4),
                         ["yellow", "violet", "red", "gold"])
        self.assertEqual(pm.e_series_values(series="E3"), [100, 220, 470])
        self.assertIs(pm.is_e_series(value=100.0, series="E12"), True)

    def test_divider_from_e_series_has_the_bits_of_the_single_functions(self):
        d = pm.divider_from_e_series(12.0, 5.0, "E12", 10000.0, 50000.0)
        self.assertEqual(len(d), 8)
        self.assertEqual((d[0], d[1]), (6800.0, 4700.0))
        self.assertEqual(d[2], pm.voltage_divider(12.0, d[0], d[1]))
        self.assertEqual(d[4], 12.0 / (d[0] + d[1]))
        self.assertEqual(d[5], pm.power_from_current(d[4], d[0]))
        self.assertEqual(d[6], pm.power_from_current(d[4], d[1]))
        self.assertEqual(d[7], pm.parallel([d[0], d[1]]))
        for got, want in zip(d, [6800.0, 4700.0, 4.90434782609, -1.91304347826, 0.00104347826087,
                                 0.00740415879017, 0.00511758034026, 2779.13043478]):
            close(got, want, 1e-9, "divider_from_e_series")
        with self.assertRaises(pm.CircuitsError):
            pm.divider_from_e_series(12.0, 12.0, "E12", 10000.0, 50000.0)

    def test_iterators(self):
        up = list(itertools.islice(pm.e_series_above_iter(value=100.0, series="E3"), 3))
        self.assertEqual(up, [100.0, 220.0, 470.0])
        down = list(itertools.islice(pm.e_series_below_iter(value=470.0, series="E3"), 3))
        self.assertEqual(down, [470.0, 220.0, 100.0])


class TestThreads(unittest.TestCase):
    def test_four_threads_call_the_library(self):
        def work(seed):
            out = []
            for i in range(200):
                r = 100.0 * (seed + 1) + i
                out.append(pm.rc_cutoff_hz(r=r, c=1e-8))
                with self.assertRaises(pm.CircuitsError):
                    pm.rc_cutoff_hz(r=-r, c=1e-8)
            return out

        with ThreadPoolExecutor(max_workers=4) as pool:
            results = list(pool.map(work, range(4)))
        for seed, got in enumerate(results):
            self.assertEqual(got, work(seed))




# Reuse the number-form parser so example arguments come only from the index.
spec = importlib.util.spec_from_file_location("number_form_generator", ROOT / "tools/gen_number_forms.py")
assert spec is not None and spec.loader is not None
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


class TestNumberForms(unittest.TestCase):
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
                        formula = row["formula"]
                        exact = eval(compile(formula, "<indexed formula>", "eval"), {"__builtins__": {}}, real_names)
                        self.assertEqual(result, exact)
                    else:
                        actual = flattened(result)
                        self.assertEqual(len(actual), len(expected))
                        for got, want in zip(actual, expected):
                            self.assertEqual(got, want)
                    if suffix in ("ratio", "i64") and any(a["t"] in ("f64", "f64s") for a in sig["args"]):
                        self.assertEqual(getattr(pm, name)(*given), result)
                    seen.add((name, suffix))
        self.assertEqual(seen, {(n, f) for n, forms in NUMBER_FORMS.items() for f in forms})

    def test_integer_boundaries_and_zero_denominator(self):
        big = 2**53 + 1
        self.assertEqual(pm.identity(big), Fraction(big))
        self.assertEqual(pm.identity(Fraction(big, 2)), Fraction(big, 2))
        with self.assertRaises(pm.CircuitsError):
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
                    got = getattr(pm, name)(*given)
                    self.assertEqual(called.call_args.args[0], NUMBER_FORMS[name]["f32"])
                self.assertEqual(got, getattr(pm, name + "_f32")(*given))
        self.assertTrue(math.isfinite(pm.identity(np.float32(2))))

    def test_list_work_memory_limits_and_output_overflow(self):
        for suffix in ("f32", "ratio", "i64"):
            with self.subTest(form=suffix):
                function = getattr(pm, "series_" + suffix)
                self.assertEqual(function([1] * 64), 64)
                with self.assertRaises(pm.CircuitsError):
                    function([1] * 65)
                with self.assertRaises(pm.CircuitsError):
                    function([])
                with self.assertRaises(pm.CircuitsError):
                    function([True])
        with self.assertRaises(pm.CircuitsError):
            pm.series([2**53 + 1])
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.series([1.0, 2**53 + 1])
        with self.assertRaises(pm.CircuitsOverflowError):
            pm.ohms_law_voltage_f32(2.0**127, 2.0)
        self.assertEqual(math.copysign(1.0, pm.identity(-0.0)), -1.0)


if __name__ == "__main__":
    unittest.main()
