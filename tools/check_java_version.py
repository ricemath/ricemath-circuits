"""Check the Maven artifact version against the Rust package, without downloads."""

import re
import sys
import tomllib
from pathlib import Path


def pom_version(path: Path) -> str:
    """Read the package version after its artifact id, as in check_basics.py."""
    text = path.read_text(encoding="utf-8")
    if "<!DOCTYPE" in text or "<!ENTITY" in text:
        message = "Java POM must not declare a DTD or entity"
        raise SystemExit(message)
    text = re.sub(r"<!--.*?-->", "", text, flags=re.DOTALL)
    found = re.search(
        r"<artifactId>ricemath-circuits</artifactId>\s*<version>([^<]+)</version>",
        text,
    )
    return found[1].strip() if found else ""


def main() -> None:
    """Accept optional manifest and POM paths for focused contract tests."""
    root = Path(__file__).resolve().parent.parent
    cargo, pom = (
        (Path(sys.argv[1]), Path(sys.argv[2]))
        if len(sys.argv) == 3
        else (root / "Cargo.toml", root / "java/pom.xml")
    )
    version = tomllib.loads(cargo.read_text(encoding="utf-8"))["package"]["version"]
    found = pom_version(pom)
    if found != version:
        message = f"POM/Cargo version mismatch: {found} != {version}"
        raise SystemExit(message)
    print(f"Java POM/Cargo version OK: {version}")


if __name__ == "__main__":
    main()
