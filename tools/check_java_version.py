"""Check the Maven artifact version against the Rust package, without downloads."""

import sys
import tomllib
import xml.etree.ElementTree as ET
from pathlib import Path


def main() -> None:
    """Accept optional manifest and POM paths for focused contract tests."""
    root = Path(__file__).resolve().parent.parent
    cargo, pom = (
        (Path(sys.argv[1]), Path(sys.argv[2]))
        if len(sys.argv) == 3
        else (root / "Cargo.toml", root / "java/pom.xml")
    )
    version = tomllib.loads(cargo.read_text(encoding="utf-8"))["package"]["version"]
    found = ET.parse(pom).getroot().findtext("{*}version")
    if found != version:
        raise SystemExit(f"POM/Cargo version mismatch: {found} != {version}")
    print(f"Java POM/Cargo version OK: {version}")


if __name__ == "__main__":
    main()
