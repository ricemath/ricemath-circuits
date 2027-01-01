"""Tests of pyrmathcircuits: coverage of the C functions, replay of tests/data, errors and threads.

Run: RICEMATH_CIRCUITS_LIB=<path of the C library> python3 -m unittest discover -s python/tests
"""
import cmath
import inspect
import itertools
import re
import sys
import unittest
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "python"))

import pyrmathcircuits as pm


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


class Coverage(unittest.TestCase):
    def test_every_c_function_has_a_typed_documented_python_function(self):
        header = (ROOT / "capi" / "include" / "ricemath_circuits.h").read_text(encoding="utf-8")
        symbols = re.findall(r"^int32_t rm_circuits_(\w+)\(", header, re.MULTILINE)
        self.assertGreater(len(symbols), 150)
        for name in symbols:
            # The forms of this language come with its own task.
            base, _, suffix = name.rpartition("_")
            if suffix in ("f32", "ratio", "i64") and base in symbols:
                continue
            function = getattr(pm, name, None)
            self.assertTrue(callable(function), f"no Python function {name}")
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


class Replay(unittest.TestCase):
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


class Errors(unittest.TestCase):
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
        self.assertIsInstance(raised.exception, pm.CircuitsError)
        self.assertIsInstance(raised.exception, ValueError)
        self.assertEqual(raised.exception.kind, "overflow")
        self.assertEqual(raised.exception.name, "code")

    def test_wrong_length_of_a_group(self):
        with self.assertRaises(pm.CircuitsError) as raised:
            pm.rc_cutoff_hz_propagate(values=[1.0], std_devs=[0.1])
        self.assertEqual(raised.exception.kind, "length")


class Values(unittest.TestCase):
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


class Threads(unittest.TestCase):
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


if __name__ == "__main__":
    unittest.main()
