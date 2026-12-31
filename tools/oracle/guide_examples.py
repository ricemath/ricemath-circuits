"""Write guide examples from independent formulas; check them with --check.

Inputs are illustrative circuit values, not measured constants. Formulas are in
spec/functions/{led_resistor,voltage_divider,parallel,rc_cutoff_hz}.yaml and the
corresponding docs/methods pages. mpmath evaluates the examples at 50 digits.
"""

import sys
from pathlib import Path

import mpmath

ROOT = Path(__file__).resolve().parents[2]
BEGIN = "<!-- example:begin (written by tools/oracle/guide_examples.py) -->"
END = "<!-- example:end -->"


def examples() -> list[tuple[str, str, list[float], str, float]]:
    """Evaluate each example without calling the library."""
    with mpmath.workdps(50):
        mp = mpmath.mpf
        return [
            ("choose-an-led-resistor", "led_resistor", [5.0, 2.0, 0.02], "ohm",
             float((mp(5) - mp(2)) / mp(0.02))),
            ("calculate-a-divider-voltage", "voltage_divider", [5.0, 10000.0, 10000.0], "V",
             float(mp(5) * mp(10000) / (mp(10000) + mp(10000)))),
            ("combine-parallel-resistors", "parallel", [1000.0, 2200.0], "ohm",
             float(1 / (1 / mp(1000) + 1 / mp(2200)))),
            ("find-an-rc-cutoff-frequency", "rc_cutoff_hz", [1000.0, 0.000001], "Hz",
             float(1 / (2 * mpmath.pi * mp(1000) * mp(0.000001)))),
        ]


def example(name: str, values: list[float], unit: str, result: float) -> str:
    """Render complete Rust and Python programs with the same expected output."""
    args = ", ".join(map(repr, values))
    rust_args = f"&[{args}]" if name == "parallel" else args
    python_args = f"[{args}]" if name == "parallel" else args
    return f"""{BEGIN}
Rust (add `ricemath-circuits` to your Cargo dependencies):

```rust
use ricemath_circuits::{name};

fn main() {{
    let value = {name}({rust_args}).unwrap();
    println!("{{value:.3}} {unit}");
}}
```

Python (install `pyrmathcircuits`):

```python
from pyrmathcircuits import {name}

value = {name}({python_args})
print(f"{{value:.3f}} {unit}")
```

Both programs print:

```text
{result:.3f} {unit}
```
{END}"""


def main() -> None:
    """Update only the marked example region, or reject a stale region."""
    for slug, name, values, unit, result in examples():
        path = ROOT / "docs/guide" / f"{slug}.md"
        text = path.read_text(encoding="utf-8")
        before, sep, rest = text.partition(BEGIN)
        _, end, after = rest.partition(END)
        if not sep or not end:
            sys.exit(f"{path.name}: missing example markers")
        made = before + example(name, values, unit, result) + after
        if "--check" in sys.argv:
            if made != text:
                sys.exit(f"{path.name}: stale generated example")
        else:
            path.write_text(made, encoding="utf-8")
    print("guide oracle examples: ok")


if __name__ == "__main__":
    main()
