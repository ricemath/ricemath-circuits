"""The package carries assistant.json, equal to docs/assistant/functions.json."""
import json
import unittest
from importlib import resources
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class AssistantTests(unittest.TestCase):
    def test_package_has_assistant_json_equal_to_the_docs_copy(self):
        packaged = resources.files("pyrmathcircuits").joinpath("assistant.json").read_bytes()
        self.assertEqual(packaged, (ROOT / "docs" / "assistant" / "functions.json").read_bytes())
        data = json.loads(packaged)
        self.assertEqual(data["library"], "pyrmathcircuits")
        self.assertTrue(data["functions"])


if __name__ == "__main__":
    unittest.main()
