"""Check that a wheel includes and can load its bundled native library."""
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class WheelTests(unittest.TestCase):
    def test_wheel_contains_and_loads_the_bundled_library(self):
        try:
            import setuptools  # noqa: F401
        except ImportError:
            print("Python wheel check: setuptools is not installed; skipped")
            return

        library = os.environ.get("RICEMATH_CIRCUITS_LIB")
        if library is None:
            self.fail("RICEMATH_CIRCUITS_LIB must name the built C library")
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            source = root / "python"
            shutil.copytree(ROOT / "python", source, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
            for name in ("LICENSE-MIT", "LICENSE-APACHE", "NOTICE"):
                shutil.copy2(ROOT / name, source / name)
            packaged_library = source / "pyrmathcircuits" / "_lib" / Path(library).name
            packaged_library.parent.mkdir(parents=True)
            shutil.copy2(library, packaged_library)

            wheelhouse = root / "wheelhouse"
            wheelhouse.mkdir()
            subprocess.run(
                [sys.executable, "-m", "pip", "wheel", "--no-build-isolation", "--no-deps", "--no-index",
                 "--wheel-dir", str(wheelhouse), str(source)],
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
            )
            wheels = list(wheelhouse.glob("*.whl"))
            self.assertEqual(len(wheels), 1)
            with zipfile.ZipFile(wheels[0]) as archive:
                names = archive.namelist()
                self.assertIn(f"pyrmathcircuits/_lib/{packaged_library.name}", names)
                for name in ("NOTICE", "LICENSE-MIT", "LICENSE-APACHE"):
                    matches = [path for path in names if path.endswith(f".dist-info/licenses/{name}")]
                    self.assertEqual(len(matches), 1, name)
                    self.assertEqual(archive.read(matches[0]), (ROOT / name).read_bytes(), name)
                unpacked = root / "unpacked"
                archive.extractall(unpacked)

            environment = os.environ.copy()
            environment.pop("RICEMATH_CIRCUITS_LIB", None)
            environment.pop("PYTHONPATH", None)
            subprocess.run(
                [sys.executable, "-c", "import pyrmathcircuits as pm; assert pm.is_e_series(value=100.0, series='E12')"],
                cwd=unpacked,
                env=environment,
                check=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
            )


if __name__ == "__main__":
    unittest.main()
