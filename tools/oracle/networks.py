"""Oracle for the networks and dividers. Shares no code with the crate.

Writes tests/data/networks.tsv. Values and derivatives come from mpmath (50 digits; the derivatives are
numerical differentiation of the formula at high precision). The integer fractions and the best pairs
come from exact fractions and a search over all pairs.
Run: python3 -I tools/oracle/networks.py   (from the repository root)
"""
import operator
import random
from fractions import Fraction
from pathlib import Path

import mpmath

mpmath.mp.prec = 170
E24 = [d * 10 for d in (10, 11, 12, 13, 15, 16, 18, 20, 22, 24, 27, 30, 33, 36, 39, 43, 47, 51, 56, 62, 68, 75, 82, 91)]
TABLES = {"E6": E24[::4], "E12": E24[::2], "E24": E24}


def fl(x) -> str:
    return repr(float(x))


def mp(x):
    f = Fraction(x)
    return mpmath.mpf(f.numerator) / f.denominator


def nstr(x) -> str:
    return str(mpmath.nstr(x, 40))


# name: (formula over mp numbers returning a list of outputs, number of inputs, input sampler)
def vdiv(v, a, b):
    return [v * b / (a + b)]


def loaded(v, a, b, l):
    rb = b * l / (b + l)
    return [v * rb / (a + rb)]


def bridge(v, r1, r2, r3, r4):
    return [v * (r3 / (r1 + r3) - r4 / (r2 + r4))]


def unknown(r1, r2, r3):
    return [r2 * r3 / r1]


def d2w(ab, bc, ca):
    s = ab + bc + ca
    return [ab * ca / s, ab * bc / s, bc * ca / s]


def w2d(a, b, c):
    p = a * b + b * c + c * a
    return [p / c, p / a, p / b]


FUNCS = {
    "ohms_law_voltage": (lambda i, r: [i * r], "SP"),
    "ohms_law_current": (lambda v, r: [v / r], "SP"),
    "ohms_law_resistance": (lambda v, i: [v / i], "SP"),
    "power_from_voltage": (lambda v, r: [v * v / r], "SP"),
    "power_from_current": (lambda i, r: [i * i * r], "SP"),
    "voltage_divider": (vdiv, "SPP"),
    "current_divider": (vdiv, "SPP"),
    "voltage_divider_loaded": (loaded, "SPPP"),
    "wheatstone_voltage": (bridge, "SPPPP"),
    "wheatstone_unknown": (unknown, "PPP"),
    "delta_to_wye": (d2w, "PPP"),
    "wye_to_delta": (w2d, "PPP"),
}


def sample(rng, kind):
    mag = 10 ** rng.uniform(-3, 6)
    return -mag if kind == "S" and rng.random() < 0.5 else mag


def derivs(f, args, k):
    out = []
    for i in range(len(args)):
        order = tuple(1 if j == i else 0 for j in range(len(args)))
        out.append(mpmath.diff(lambda *a: f(*a)[k], args, order))
    return out


def function_cases(rng, lines):
    for name, (f, kinds) in FUNCS.items():
        for _ in range(12):
            raw = [sample(rng, k) for k in kinds]
            args = [mp(x) for x in raw]
            outs = f(*args)
            grads = [g for k in range(len(outs)) for g in derivs(f, args, k)]
            lines.append("\t".join(["fn", name, " ".join(fl(x) for x in raw),
                                    " ".join(nstr(o) for o in outs), " ".join(nstr(g) for g in grads)]))


def slice_cases(rng, lines):
    for _ in range(15):
        n = rng.randint(1, 6)
        raw = [10 ** rng.uniform(-3, 6) for _ in range(n)]
        xs = [mp(x) for x in raw]
        s = sum(xs)
        p = 1 / sum(1 / x for x in xs)
        sg = ["1"] * n
        pg = [nstr((p / x) ** 2) for x in xs]
        for name, val, g in (("series", s, sg), ("capacitors_parallel", s, sg),
                             ("parallel", p, pg), ("capacitors_series", p, pg)):
            lines.append("\t".join(["slice", name, " ".join(fl(x) for x in raw), nstr(val), " ".join(g)]))


def exact_cases(rng, lines):
    for _ in range(40):
        vals = [rng.randint(1, 10 ** rng.randint(1, 4)) for _ in range(rng.randint(1, 5))]
        inv = sum(Fraction(1, v) for v in vals)
        r = Fraction(1) / inv
        lines.append(f"exact\t{' '.join(map(str, vals))}\t{r.numerator}\t{r.denominator}")
    # a case that overflows u64
    big = [18446744073709551557, 18446744073709551533]
    lines.append(f"exact_overflow\t{' '.join(map(str, big))}")


def series_values(name, lo_exp, hi_exp):
    return sorted({Fraction(float(Fraction(d, 100) * Fraction(10) ** e))
                   for e in range(lo_exp, hi_exp + 1) for d in TABLES[name]})


def divider_search(ratio, name, tmin, tmax):
    vals = [v for v in series_values(name, -12, 15) if v < tmax]
    r = Fraction(ratio)
    cands = []
    for rb in vals:
        for rt in vals:
            t = rt + rb
            if tmin <= t <= tmax:
                cands.append((abs(rb / t - r) / r, t, rt, rb))
    m = min(c[0] for c in cands)
    ties = [c for c in cands if c[0] <= m + Fraction(1, 10 ** 15)]
    best = min(ties, key=operator.itemgetter(1, 2))
    return best[2], best[3]


def pair_search(value, name):
    vals = series_values(name, -12, 15)
    v = Fraction(value)
    cands = [(abs(a / v - 1), 0, 0, a, Fraction(0), a) for a in vals]
    for i, a in enumerate(vals):
        for b in vals[i:]:
            cands.append((abs((a + b) / v - 1), 2, 1, a, b, a + b))
            cands.append((abs((a * b / (a + b)) / v - 1), 2, 2, a, b, a * b / (a + b)))
    m = min(c[0] for c in cands)
    ties = [c for c in cands if c[0] <= m + Fraction(1, 10 ** 15)]
    best = min(ties, key=operator.itemgetter(1, 2, 3, 4))
    kind = ["single", "series", "parallel"][best[2]]
    return kind, best[3], best[4], best[5]


def pair_cases(rng, lines):
    for name in ("E6", "E12", "E24"):
        for k in range(4 if name == "E24" else 8):
            ratio = rng.uniform(0.05, 0.95)
            e = rng.randint(2, 5)
            tmin, tmax = 10 ** e, 10 ** (e + 1)
            top, bottom = divider_search(ratio, name, tmin, tmax)
            lines.append(f"divider\t{name}\t{ratio!r}\t{tmin}\t{tmax}\t{fl(top)}\t{fl(bottom)}")
    for name in ("E6", "E12", "E24"):
        for k in range(3 if name == "E24" else 8):
            value = 10 ** rng.uniform(-1, 7) if k % 2 == 0 else float(rng.randint(1, 9) * 10 ** rng.randint(1, 5))
            kind, a, b, found = pair_search(value, name)
            lines.append(f"pair\t{name}\t{value!r}\t{kind}\t{fl(a)}\t{fl(b)}\t{fl(found)}")


def main():
    rng = random.Random(20261225)
    lines = ["# generated by tools/oracle/networks.py; do not edit",
             "# fn: name, inputs, outputs, gradient (row by row)",
             "# slice: name, inputs, value, gradient",
             "# exact: integers, numerator, denominator",
             "# divider: series, ratio, total_min, total_max, r_top, r_bottom",
             "# pair: series, value, kind, first, second, found"]
    function_cases(rng, lines)
    slice_cases(rng, lines)
    exact_cases(rng, lines)
    pair_cases(rng, lines)
    Path("tests/data").mkdir(parents=True, exist_ok=True)
    Path("tests/data/networks.tsv").write_text("\n".join(lines) + "\n")


main()
