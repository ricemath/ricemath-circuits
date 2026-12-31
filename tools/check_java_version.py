"""Check the Maven artifact version against the Rust package, without downloads."""

import sys
import tomllib
from pathlib import Path
from xml.parsers import expat


def pom_version(path: Path) -> str:
    """Read the direct project version, refusing DTDs and entity declarations."""
    parser = expat.ParserCreate(namespace_separator="}")
    elements: list[str] = []
    version: list[str] = []

    def start(name: str, _attributes: dict[str, str]) -> None:
        elements.append(name.rsplit("}", 1)[-1])

    def end(_name: str) -> None:
        elements.pop()

    def characters(text: str) -> None:
        if elements == ["project", "version"]:
            version.append(text)

    def reject_declaration(*_args: object) -> None:
        message = "Java POM must not declare a DTD or entity"
        raise SystemExit(message)

    parser.StartElementHandler = start
    parser.EndElementHandler = end
    parser.CharacterDataHandler = characters
    parser.StartDoctypeDeclHandler = reject_declaration
    parser.EntityDeclHandler = reject_declaration
    parser.SetParamEntityParsing(expat.XML_PARAM_ENTITY_PARSING_NEVER)
    with path.open("rb") as source:
        parser.ParseFile(source)
    return "".join(version).strip()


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
