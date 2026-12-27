"""Check that the npm source package carries the current root notice and licence files."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = ROOT / "wasm/js"
NAMES = ("NOTICE", "LICENSE-MIT", "LICENSE-APACHE")


def main() -> int:
    manifest = json.loads((PACKAGE / "package.json").read_text(encoding="utf-8"))
    listed = set(manifest.get("files", []))
    missing = [name for name in NAMES if name not in listed]
    if missing:
        raise SystemExit("npm package files list omits " + ", ".join(missing))
    for name in NAMES:
        source = ROOT / name
        packaged = PACKAGE / name
        if not packaged.is_file() or packaged.read_bytes() != source.read_bytes():
            raise SystemExit(f"wasm/js/{name} differs from root {name}")
    print("npm package: NOTICE and both licence files match the repository")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
