"""Execute each Rust and Python task-guide block and compare its printed result."""

import asyncio
import os
import re
import string
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GUIDES = ROOT / "docs/guide"
FENCE = re.compile(r"^```([^\n]*)\n(.*?)^```\s*$", re.MULTILINE | re.DOTALL)


def blocks(text: str) -> dict[str, str]:
    """Require one complete example per language and one shared expected result."""
    found = FENCE.findall(text)
    if sorted(lang for lang, _ in found) != ["python", "rust", "text"]:
        msg = "expected exactly one rust, python and text block"
        raise ValueError(msg)
    result = dict(found)
    if "fn main()" not in result["rust"] or "from pyrmathcircuits import" not in result["python"]:
        msg = "examples need a Rust main and a Python import"
        raise ValueError(msg)
    if not result["text"].strip():
        msg = "expected output must not be empty"
        raise ValueError(msg)
    return result


def pages() -> list[Path]:
    """Find task pages and require their links and user-facing sections."""
    index = (GUIDES / "index.md").read_text(encoding="utf-8")
    paths = sorted(p for p in GUIDES.glob("*.md") if p.stem not in {
        "index", "numbers-with-an-uncertainty",
    })
    if len(paths) < 4 or "numbers-with-an-uncertainty.md" not in index:
        msg = "index needs four task guides and the uncertainty guide"
        raise ValueError(msg)
    for path in paths:
        if f"]({path.name})" not in index:
            msg = f"{path.name}: missing index link"
            raise ValueError(msg)
        text = path.read_text(encoding="utf-8")
        for section in ("## Inputs", "## Errors", "## Pitfalls", "## Related"):
            if section not in text:
                msg = f"{path.name}: missing {section}"
                raise ValueError(msg)
        blocks(text)
    return paths


async def run(*args: str, env: dict[str, str] | None = None) -> str:
    """Run one example with a bounded time and keep its diagnostics on failure."""
    pipe = asyncio.subprocess.PIPE
    process = await asyncio.create_subprocess_exec(*args, stdout=pipe, stderr=pipe, env=env)
    try:
        out, err = await asyncio.wait_for(process.communicate(), timeout=20)
    except TimeoutError:
        process.kill()
        await process.communicate()
        raise
    if process.returncode:
        msg = f"example exited {process.returncode}: {err.decode()}"
        raise ValueError(msg)
    return out.decode()


def compare(label: str, actual: str, expected: str) -> None:
    """Fail if a printed number or unit differs from the page."""
    if actual.rstrip() != expected.rstrip():
        msg = f"{label}: wrong result: got {actual!r}, expected {expected!r}"
        raise ValueError(msg)


async def execute(text: str) -> None:
    """Compile the Rust block and run both languages against the shown output."""
    code = blocks(text)
    with tempfile.TemporaryDirectory(prefix="guide-example-") as folder:
        source = Path(folder) / "example.rs"
        binary = Path(folder) / "example"
        source.write_text(code["rust"], encoding="utf-8")
        library = ROOT / "target/debug/libricemath_circuits.rlib"
        # Cargo layouts can put dependencies in deps/ or build/<crate>/<hash>/out/.
        search = {ROOT / "target/debug/deps"}
        search.update(p.parent for p in ROOT.glob("target/debug/build/*/*/out/*.rlib"))
        flags = [arg for directory in sorted(search) for arg in ("-L", f"dependency={directory}")]
        await run("nice", "-n", "10", "rustc", "--edition=2024", str(source),
                  "-o", str(binary), "--extern", f"ricemath_circuits={library}", *flags)
        compare("rust", await run(str(binary)), code["text"])
    env = os.environ.copy()
    lib = {"darwin": "libricemath_circuits_capi.dylib", "win32": "ricemath_circuits_capi.dll"}
    env["RICEMATH_CIRCUITS_LIB"] = str(
        ROOT / "target/debug" / lib.get(sys.platform, "libricemath_circuits_capi.so"),
    )
    prefix = f"import sys\nsys.path.insert(0, {str(ROOT / 'python')!r})\n"
    actual = await run(sys.executable, "-I", "-c", prefix + code["python"], env=env)
    compare("python", actual, code["text"])


async def self_test() -> None:
    """Check wrong results, failed execution and missing or unsupported blocks."""
    actual = await run(sys.executable, "-I", "-c", "print('checked')")
    compare("python", actual, "checked\n")
    try:
        compare("python", actual, "wrong\n")
    except ValueError:
        pass
    else:
        msg = "wrong result passed"
        raise AssertionError(msg)
    for text in ("", "```ruby\nputs 'checked'\n```\n"):
        try:
            blocks(text)
        except ValueError:
            pass
        else:
            msg = "missing examples passed"
            raise AssertionError(msg)
    try:
        await run(sys.executable, "-I", "-c", "raise ValueError('bad example')")
    except ValueError:
        pass
    else:
        msg = "failed execution passed"
        raise AssertionError(msg)


async def reject_changed_examples(text: str) -> None:
    """Prove that wrong numbers in either language fail the real execution check."""
    code = blocks(text)
    wrong = code["text"].translate(
        str.maketrans(string.digits, string.digits[1:] + string.digits[0]),
    )
    mutations = (
        (text.replace("```text\n" + code["text"], "```text\n" + wrong), "rust"),
        (text.replace("{value:.3f}", "{value + 1:.3f}"), "python"),
    )
    for changed, language in mutations:
        try:
            await execute(changed)
        except ValueError as error:
            if f"{language}: wrong result:" not in str(error):
                raise
        else:
            msg = f"wrong {language} guide number passed"
            raise AssertionError(msg)
    print("guide mutations: wrong Rust and Python numbers rejected")


async def main() -> None:
    """Check structure in Rust tests; execute all blocks in the gate."""
    if sys.argv[1:] == ["--self-test"]:
        await self_test()
        print("guide example self-test: ok")
        return
    paths = pages()
    if sys.argv[1:] != ["--structure"]:
        for path in paths:
            await execute(path.read_text(encoding="utf-8"))
        await reject_changed_examples(paths[0].read_text(encoding="utf-8"))
    print(f"guide examples: ok, {len(paths)} guides")


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except (ValueError, OSError, TimeoutError) as error:
        sys.exit(str(error))
