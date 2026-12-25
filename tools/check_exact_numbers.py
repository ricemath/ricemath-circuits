"""Check that decimal literals in src/ are exact numbers (spec/exact.md section 2).

Usage: python3 -I tools/check_exact_numbers.py [ROOT]   (ROOT defaults to the repository root)
"""
import re
import sys
from fractions import Fraction
from pathlib import Path

DATA_FILES = ("spec/constants.tsv", "spec/settings.tsv", "spec/calibrations/shipped.tsv")
TOKEN = re.compile(r'r(#+)?".*?"\1|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])\'|//[^\n]*|/\*', re.DOTALL)
FLOAT = re.compile(
    r"(?<![\w.])(?:\d[\d_]*\.\d[\d_]*(?:[eE][+-]?\d+)?|\d[\d_]*[eE][+-]?\d+|\d[\d_]*\.(?![\w.]))(?:f64|f32)?(?![\w.])"
)
NUMBER = re.compile(r"[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?")


def mask(text):
    """Return the code with strings and comments blanked. Keeps `// exact-ok` marks as a side list."""
    out, start, marks = [], 0, {}
    while m := TOKEN.search(text, start):
        out.append(text[start:m.start()])
        end = m.end()
        if m.group() == "/*":
            depth = 1
            while depth and end < len(text):
                if text[end:end + 2] == "/*":
                    depth, end = depth + 1, end + 2
                elif text[end:end + 2] == "*/":
                    depth, end = depth - 1, end + 2
                else:
                    end += 1
        elif m.group().startswith("//"):
            line = text.count("\n", 0, m.start())
            marks[line] = m.group()
        out.append(re.sub(r"[^\n]", " ", text[m.start():end]))
        start = end
    out.append(text[start:])
    return "".join(out), marks


def is_dyadic(f):
    d = f.denominator
    return d & (d - 1) == 0


def data_values(root):
    values = set()
    for name in DATA_FILES:
        path = root / name
        if not path.is_file():
            continue
        for line in path.read_text().splitlines():
            if line.startswith("#"):
                continue
            for cell in line.split("\t"):
                cell = cell.strip()
                if NUMBER.fullmatch(cell):
                    values.add(float(cell))
    return values


def check_file(path, root, known):
    text = path.read_text()
    cut = text.find("#[cfg(test)]")
    if cut >= 0:
        text = text[:cut]
    code, marks = mask(text)
    problems, inside = [], False
    for number, line in enumerate(code.splitlines()):
        mark = marks.get(number, "")
        if "exact-ok-begin:" in mark:
            inside = True
        if "exact-ok-end" in mark:
            inside = False
            continue
        for m in FLOAT.finditer(line):
            literal = re.sub(r"(f64|f32)$", "", m.group()).replace("_", "")
            fraction = Fraction(literal.rstrip("."))
            if is_dyadic(fraction) or inside or "exact-ok:" in mark:
                continue
            if re.fullmatch(r"1[eE]\+?\d+", literal):
                continue
            if float(literal) in known:
                continue
            problems.append(f"{path.relative_to(root)}:{number + 1}: literal {m.group()} is not exact")
    return problems


def main(argv):
    root = Path(argv[1]).resolve() if len(argv) > 1 else Path(__file__).resolve().parent.parent
    known = data_values(root)
    problems = []
    for path in sorted((root / "src").rglob("*.rs")):
        problems += check_file(path, root, known)
    if problems:
        sys.exit("exact numbers: " + "\n".join(problems))
    print("exact numbers: ok")


main(sys.argv)
