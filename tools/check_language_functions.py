"""Check that each language folder has each function of the C header.

Usage: check_language_functions.py [--write | --self-test | --exports LIBRARY.so]
docs/language-coverage.md has the exceptions: a table with rows `| language | function | reason |`.
The function may be a pattern (`*_u`). A reason such as "later" is refused.
tools/language_gaps/LANGUAGE.txt has the functions that LANGUAGE does not have yet:
one name on each line.
A language with no gap has no file. The old file tools/language_gaps.txt is an error.
These lists only become shorter: --write changes only the file of a language whose list changes,
removes the file when its list is empty, and makes the folder when there is none.
--exports compares the header with the names in the compiled C library.
"""

import os
import re
import shutil
import sys
import tempfile
from collections import Counter
from fnmatch import fnmatch
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TABLE = "docs/language-coverage.md"
GAPS = "tools/language_gaps"
OLD_GAPS = "tools/language_gaps.txt"
HEAD = (
    "# Functions of the C header that this language does not have yet. "
    "Write them; add no line.\n"
)
LANGUAGES = {  # folder: the endings of its source files
    "wasm": (".rs", ".js", ".ts", ".mjs"),
    "python": (".py", ".pyi", ".rs"),
    "go": (".go",),
    "ada": (".ads", ".adb"),
    "r": (".R", ".r", ".c"),
    "java": (".java",),
    "csharp": (".cs",),
    "fortran": (".f90", ".F90", ".inc"),
    "cobol": (".cpy", ".cob", ".cbl", ".md"),
    "perl": (".pm", ".pl"),
    "matlab": (".m", ".c"),
    "excel": (".ts", ".js", ".mjs", ".json"),
    "excel-xll": (".c", ".h", ".rs"),
}
SKIP = re.compile(r"(^|/)(tests?|t|examples?|package-tests|target|node_modules|build|obj|man)/")
TEST = re.compile(r"_test\.go$|Test\.java$|(^|/)test_|\.test\.")
NAME = re.compile(r"\b(rm_\w+)\s*\(")
WORD = re.compile(r"[A-Za-z0-9_]+")
HELPER = re.compile(
    r"((status|detail|note|error)_?(message|text|name|kind|kind_name)|status|abi_version"
    r"|settings_(align|size|apply_env\w*)|(scratch|work)_len\w*|last_error\w*)$"
)
ENDINGS = {
    "_u": ("u", "uncertain", "uncertainty", "withuncertainty", "measured"),
    "_propagate": ("propagate", "propagated", "p"),
    "_f32": ("f32", "float32", "single", "f"),
}
BAD_REASON = re.compile(
    r"not written|to ?do|tbd|later|missing|not done|under construction", re.IGNORECASE
)
Row = tuple[str, str, str]


def plain(name: str) -> str:
    """Return a name in lower case without underscores."""
    return name.lower().replace("_", "")


def c_names(root: Path) -> set[str]:
    """Return the names of the functions in the C headers."""
    found: set[str] = set()
    for path in root.glob("capi/include/*.h"):
        text = path.read_text(encoding="utf-8")
        text = re.sub(r"/\*.*?\*/|//[^\n]*|^\s*#.*?$", " ", text, flags=re.DOTALL | re.MULTILINE)
        found |= set(NAME.findall(text))
    return found


def functions(root: Path) -> list[str]:
    """Return the functions without the common start of their C names and without helpers."""
    parts = [name.split("_")[1:] for name in c_names(root)]
    own = {plain(p.stem.removesuffix("_uncertain")) for p in root.glob("capi/include/*.h")}
    own |= {name.removeprefix("ricemath") for name in own}
    for pieces in parts:  # the start `rm_LIBRARY_`, where LIBRARY can have underscores
        size = next((i for i in (3, 2, 1) if "".join(pieces[:i]) in own and len(pieces) > i), 0)
        del pieces[:size]
    while parts:  # another start that nine of ten names have
        first, count = Counter(p[0] for p in parts).most_common(1)[0]
        if count < max(0.9 * len(parts), 3):
            break
        parts = [p[1:] if p[0] == first and len(p) > 1 else p for p in parts]
    return sorted({n for p in parts if not HELPER.fullmatch(n := "_".join(p))})


def spellings(name: str) -> set[str]:
    """Return the names that another language can have for a function."""
    out = {""}
    again = True
    while again:
        again = False
        for ending, words in ENDINGS.items():
            if name.endswith(ending):
                name, again = name.removesuffix(ending), True
                out = {word + rest for word in words for rest in out}
    return {plain(name) + rest for rest in out}


def names(root: Path, language: str) -> set[str]:
    """Return the names in the sources of a language, also without the start of the C name."""
    found: set[str] = set()
    folder = root / language
    for path in folder.rglob("*"):
        name = str(path.relative_to(folder))
        if path.suffix not in LANGUAGES[language] or SKIP.search(name) or TEST.search(name):
            continue
        for word in {path.stem, *WORD.findall(path.read_text(encoding="utf-8", errors="replace"))}:
            pieces = word.split("_")
            found |= {plain("_".join(pieces[i:])) for i in range(min(len(pieces), 6))}
    return found


def exceptions(root: Path) -> list[Row]:
    """Return the rows of the table of exceptions."""
    path = root / TABLE
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    rows = [[c.strip(" `") for c in x.strip("| ").split("|", 2)] for x in text.splitlines()]
    return [(r[0], r[1], r[2]) for r in rows if len(r) == 3 and r[0] in LANGUAGES]


def absent(all_names: list[str], have: dict[str, set[str]]) -> set[tuple[str, str]]:
    """Return each language with each function that it does not have."""
    return {(x, n) for x, there in have.items() for n in all_names if not spellings(n) & there}


def check(lost: set[tuple[str, str]], rows: list[Row], gaps: set[tuple[str, str]]) -> list[str]:
    """Return the functions with no reason and no gap line, and the lines that are wrong."""
    out = [f"{x}: {f}: this is no reason: {why}" for x, f, why in rows if BAD_REASON.search(why)]
    excused = {(x, n) for x, n in lost if any(x == r[0] and fnmatch(n, r[1]) for r in rows)}
    out += [f"{x}: {n} is absent" for x, n in sorted(lost - excused - gaps)]
    out += [f"{x}: {n} is there: run --write" for x, n in sorted(gaps - (lost - excused))]
    unused = [r for r in rows if not any(x == r[0] and fnmatch(n, r[1]) for x, n in lost)]
    return out + [f"{r[0]}: {r[1]}: the exception is not necessary" for r in unused]


def read_gaps(root: Path) -> tuple[set[tuple[str, str]], list[str]]:
    """Return the functions that are not written yet, and the errors of the files."""
    found: set[tuple[str, str]] = set()
    errors = []
    if (root / OLD_GAPS).exists():
        errors.append(
            f"{OLD_GAPS} is old: take the version of the base (or `git rm` it), "
            "then run `python3 -I tools/check_language_functions.py --write`"
        )
    for path in sorted((root / GAPS).glob("*")) if (root / GAPS).is_dir() else []:
        if path.suffix != ".txt" or path.stem not in LANGUAGES:
            errors.append(
                f"{GAPS}/{path.name}: the file name is not a language: take the version of the "
                "base (or `git rm` it), then run "
                "`python3 -I tools/check_language_functions.py --write`"
            )
            continue
        text = path.read_text(encoding="utf-8")
        found |= {(path.stem, x.strip()) for x in text.splitlines() if x.strip() and x[0] != "#"}
    return found, errors


def write_gaps(root: Path, lost: set[tuple[str, str]], rows: list[Row]) -> None:
    """Write the gap files; a list that exists only becomes shorter."""
    now = {(x, n) for x, n in lost if not any(x == r[0] and fnmatch(n, r[1]) for r in rows)}
    folder = root / GAPS
    if folder.is_dir():
        now &= read_gaps(root)[0]
    folder.mkdir(exist_ok=True)
    for language in LANGUAGES:
        path = folder / f"{language}.txt"
        text = "".join(f"{n}\n" for n in sorted(n for x, n in now if x == language))
        if not text:
            path.unlink(missing_ok=True)
        elif not path.is_file() or path.read_text(encoding="utf-8") != HEAD + text:
            path.write_text(HEAD + text, encoding="utf-8")
    if not any(folder.iterdir()):
        folder.rmdir()


def self_test(all_names: list[str], have: dict[str, set[str]]) -> list[str]:
    """Take one function away from each language; the check must name it."""
    out = []
    for language, there in have.items():
        name = next((n for n in all_names if spellings(n) & there), None)
        if name is None:
            out.append(f"self-test: {language}: no function was found")
            continue
        lost = absent(all_names, {language: there - spellings(name)})
        if f"{language}: {name} is absent" not in check(lost, [], set()):
            out.append(f"self-test: {language}: the absent function {name} was not found")
    return out


def tree_test() -> list[str]:
    """Run the gap files in a temporary tree, and a git merge of two languages."""
    out: list[str] = []
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        folder = root / GAPS
        folder.mkdir(parents=True)
        for language in ("java", "go", "perl"):
            (folder / f"{language}.txt").write_text(HEAD + "a_fn\nb_fn\n", encoding="utf-8")
        before = (folder / "perl.txt").read_bytes()
        got, errors = read_gaps(root)
        if errors or got != {(x, f) for x in ("java", "go", "perl") for f in ("a_fn", "b_fn")}:
            out.append("self-test: two languages with one function must give two files")
        write_gaps(root, {("java", "b_fn"), ("go", "a_fn"), ("go", "b_fn"), ("perl", "a_fn"),
                          ("perl", "b_fn"), ("java", "a_fn")} - {("java", "a_fn")}, [])
        want = {("java", "b_fn"), ("go", "a_fn"), ("go", "b_fn"),
                ("perl", "a_fn"), ("perl", "b_fn")}
        if read_gaps(root)[0] != want or (folder / "perl.txt").read_bytes() != before:
            out.append("self-test: --write must change only the file of the language that changed")
        write_gaps(root, {("java", "new_fn"), ("java", "b_fn")}, [])
        if ("java", "new_fn") in read_gaps(root)[0]:
            out.append("self-test: --write must add no line")
        write_gaps(root, set(), [])
        if folder.exists():
            out.append("self-test: --write must remove the files of empty lists")
        folder.mkdir()
        (folder / "cobolt.txt").write_text(HEAD, encoding="utf-8")
        (root / OLD_GAPS).write_text("a: java\n", encoding="utf-8")
        if len(read_gaps(root)[1]) != 2:
            out.append("self-test: a wrong file name and the old file must be errors")
    return out + merge_test()


def merge_test() -> list[str]:
    """Two branches that take the same function from two languages merge without a conflict."""
    if shutil.which("git") is None:
        return []
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)

        def git(*args: str) -> int:
            cmd = ["git", "-C", str(root), "-c", "user.name=t", "-c", "user.email=t@t", *args]
            null = os.open(os.devnull, os.O_RDWR)
            try:
                pid = os.posix_spawnp(
                    "git", cmd, os.environ,
                    file_actions=[(os.POSIX_SPAWN_DUP2, null, 1), (os.POSIX_SPAWN_DUP2, null, 2)],
                )
            finally:
                os.close(null)
            return os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])

        git("init", "-q", "-b", "base")
        (root / GAPS).mkdir(parents=True)
        for language in ("java", "go"):
            (root / GAPS / f"{language}.txt").write_text(HEAD + "a_fn\nb_fn\n", encoding="utf-8")
        git("add", "-A")
        git("commit", "-q", "-m", "base")
        for language in ("java", "go"):
            git("checkout", "-q", "-b", language, "base")
            (root / GAPS / f"{language}.txt").write_text(HEAD + "b_fn\n", encoding="utf-8")
            git("commit", "-qam", language)
        git("checkout", "-q", "java")
        if git("merge", "-q", "--no-edit", "go"):
            return ["self-test: two languages that finish one function must merge without conflict"]
    return []


def dynamic_names(library: str) -> set[str]:
    """Return the defined names in the dynamic symbol table of a 64-bit little-endian ELF file."""
    data = Path(library).read_bytes()
    if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        sys.exit(f"{library}: not a 64-bit little-endian ELF library")
    shoff, shentsize, shnum = (
        int.from_bytes(data[o : o + n], "little") for o, n in ((0x28, 8), (0x3A, 2), (0x3C, 2))
    )
    heads = []
    for i in range(shnum):
        raw = data[shoff + i * shentsize : shoff + (i + 1) * shentsize]
        heads.append(
            (
                int.from_bytes(raw[4:8], "little"),
                int.from_bytes(raw[24:32], "little"),
                int.from_bytes(raw[32:40], "little"),
                int.from_bytes(raw[40:44], "little"),
            )
        )
    found: set[str] = set()
    for kind, offset, size, link in heads:
        if kind != 11:  # SHT_DYNSYM
            continue
        strings = data[heads[link][1] : heads[link][1] + heads[link][2]]
        for pos in range(offset, offset + size, 24):
            name = int.from_bytes(data[pos : pos + 4], "little")
            if int.from_bytes(data[pos + 6 : pos + 8], "little"):  # a defined symbol
                found.add(strings[name : strings.index(b"\0", name)].decode("ascii"))
    return found


def exports(root: Path, library: str) -> list[str]:
    """Compare the names in the header with the names in the compiled library."""
    there = {x for x in dynamic_names(library) if x.startswith("rm_")}
    want = c_names(root)
    out = [f"{n} is in the header and not in the library" for n in sorted(want - there)]
    return out + [f"{n} is in the library and not in the header" for n in sorted(there - want)]


def main() -> None:
    """Run the check that the arguments name."""
    all_names, rows = functions(ROOT), exceptions(ROOT)
    if not all_names:
        sys.exit("no function in capi/include/")
    have = {x: names(ROOT, x) for x in LANGUAGES if (ROOT / x).is_dir()}
    mode = sys.argv[1] if sys.argv[1:] else ""
    if mode == "--exports":
        errors = exports(ROOT, sys.argv[2])
    elif mode == "--self-test":
        errors = self_test(all_names, have) + tree_test()
    else:
        lost = absent(all_names, have)
        if mode == "--write":
            write_gaps(ROOT, lost, rows)
        gaps, errors = read_gaps(ROOT)
        errors += check(lost, rows, gaps)
    if errors:
        sys.exit("\n".join(errors))
    print(f"languages: good, {len(all_names)} functions, {len(have)} languages")


if __name__ == "__main__":
    main()
