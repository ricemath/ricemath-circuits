"""The package carries assistant.json, equal to docs/assistant/functions.json."""

import json
import unittest
from importlib import resources
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


class AssistantTests(unittest.TestCase):
    """Tests of the assistant data in the package."""

    def test_package_has_assistant_json_equal_to_the_docs_copy(self) -> None:
        """The file in the package is the copy of the docs file."""
        packaged = resources.files("pyrmathcircuits").joinpath("assistant.json").read_bytes()
        assert packaged == (ROOT / "docs" / "assistant" / "functions.json").read_bytes()
        data = json.loads(packaged)
        assert data["library"] == "pyrmathcircuits"
        assert data["functions"]


if __name__ == "__main__":
    unittest.main()
