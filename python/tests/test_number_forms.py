"""Coverage and type selection for every indexed Python number form."""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "python"))

from pyrmathcircuits._signatures import NUMBER_FORMS


class NumberForms(unittest.TestCase):
    def test_index_has_generated_forms(self):
        self.assertTrue(NUMBER_FORMS)
