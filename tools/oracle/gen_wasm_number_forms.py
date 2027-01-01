"""Generate JavaScript example inputs and exact answers from the number-form index."""

import ast
import csv
import json
import operator
import re
import runpy
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / "wasm/js/test/number-form-examples.json"
OPERATIONS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
    ast.Pow: operator.pow,
}


def evaluate(node: ast.expr, values: dict[str, Fraction]) -> Fraction:
    """Evaluate a formula using only exact arithmetic and named inputs."""
    if isinstance(node, ast.Name):
        return values[node.id]
    if isinstance(node, ast.Constant):
        return Fraction(str(node.value))
    if isinstance(node, ast.BinOp):
        return OPERATIONS[type(node.op)](evaluate(node.left, values), evaluate(node.right, values))
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        return -evaluate(node.operand, values)
    msg = "unsupported exact formula"
    raise ValueError(msg)


def build() -> str:
    """Translate the recorded Rust examples without adding fixture values."""
    helpers = runpy.run_path(str(ROOT / "tools/gen_number_forms.py"))
    wasm = runpy.run_path(str(ROOT / "tools/gen_wasm.py"))
    table = wasm["build_signatures"](wasm["parse_header"](), wasm["multi_sizes"]())
    examples = []
    with (ROOT / "docs/number-forms.tsv").open(encoding="utf-8") as source:
        for row in csv.DictReader(source, delimiter="\t", quoting=csv.QUOTE_NONE):
            if all(row[key] == "-" for key in ("f32", "ratio", "integer")):
                continue
            name = wasm["camel"](row["function"])
            sig = table[name]
            args = helpers["split_top"](row["example"])
            args = [arg for arg in args if not arg.startswith("&mut ")]
            values = {}
            plain, pairs = [], []
            for spec, arg in zip(sig["args"], args, strict=True):
                kind = spec["t"]
                if kind == "series":
                    plain.append(arg.split("::")[-1])
                    pairs.append(plain[-1])
                elif kind == "text":
                    plain.append(ast.literal_eval(arg))
                    pairs.append(plain[-1])
                elif kind == "f64s":
                    items = [Fraction(x.replace("_", "")) for x in helpers["items_of"](arg)]
                    plain.append([float(x) for x in items])
                    pairs.append([[str(x.numerator), str(x.denominator)] for x in items])
                else:
                    value = Fraction(arg.replace("_", ""))
                    plain.append(float(value))
                    pair = [str(value.numerator), str(value.denominator)]
                    pairs.append(pair if kind == "f64" else int(value))
                    values[re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", spec["n"]).lower()] = value
            exact = None
            if row["ratio"] == "exact":
                value = evaluate(ast.parse(row["formula"], mode="eval").body, values)
                exact = [str(value.numerator), str(value.denominator)]
            examples.append({"name": name, "plain": plain, "ratios": pairs, "exact": exact})
    return json.dumps(examples, indent=2) + "\n"


def main() -> None:
    """Write or check the generated examples."""
    text = build()
    if "--check" in sys.argv:
        if not DEST.exists() or DEST.read_text(encoding="utf-8") != text:
            sys.exit("JavaScript number-form examples differ; run the wasm number-form oracle")
    else:
        DEST.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
