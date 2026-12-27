"""Check that the npm source package carries the current root notice and licence files."""

import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = ROOT / "wasm/js"
NAMES = ("NOTICE", "LICENSE-MIT", "LICENSE-APACHE")


def main() -> int:
    """Check the npm package file set and licence contents."""
    manifest = json.loads((PACKAGE / "package.json").read_text(encoding="utf-8"))
    listed = set(manifest.get("files", []))
    missing = [name for name in NAMES if name not in listed]
    if missing:
        raise SystemExit("npm package files list omits " + ", ".join(missing))
    for name in NAMES:
        source = ROOT / name
        packaged = PACKAGE / name
        if not packaged.is_file() or packaged.read_bytes() != source.read_bytes():
            print(f"wasm/js/{name} differs from root {name}")
            return 1
    npm = shutil.which("npm")
    if npm is None:
        print("npm package check: npm is not installed")
        return 1
    with tempfile.TemporaryDirectory() as temporary:
        environment = os.environ.copy()
        environment["npm_config_cache"] = str(Path(temporary) / "npm-cache")
        # The executable is resolved from PATH above, and the arguments are fixed.
        result = subprocess.run(  # noqa: S603
            [npm, "pack", "--dry-run", "--json", "--ignore-scripts"],
            cwd=PACKAGE, capture_output=True, text=True, check=True, env=environment,
        )
    packed = {entry["path"] for item in json.loads(result.stdout) for entry in item["files"]}
    absent = [name for name in NAMES if name not in packed]
    if absent:
        raise SystemExit("npm package does not contain " + ", ".join(absent))
    print("npm package: NOTICE and both licence files match the repository and are packed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
