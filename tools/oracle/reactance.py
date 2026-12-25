"""Oracle for reactance, impedance, filters and resonance. Shares no code with the crate.

Writes tests/data/reactance.tsv. Values and derivatives come from mpmath (50 digits; the derivatives are
numerical differentiation of the formula at high precision). The best RC pairs come from a search over all pairs.
Run: python3 -I tools/oracle/reactance.py   (from the repository root)
"""
import operator
import random
from fractions import Fraction
from pathlib import Path

import mpmath
from mpmath import atan, atan2, exp, mpc, mpf, pi, sqrt

setattr(mpmath.mp, "prec", 170)
E24 = [d * 10 for d in (10, 11, 12, 13, 15, 16, 18, 20, 22, 24, 27, 30, 33, 36, 39, 43, 47, 51, 56, 62, 68, 75, 82, 91)]
TABLES = {"E6": E24[::4], "E12": E24[::2], "E24": E24}


def fl(x) -> str:
    return repr(float(x))


def mp(x):
    f = Fraction(x)
    return mpf(f.numerator) / f.denominator


def nstr(x) -> str:
    return str(mpmath.nstr(x, 40))


def zout(z):
    return [z.real, z.imag, abs(z), mpmath.arg(z)]


def z_series(f, r, l, c):
    w = 2 * pi * f
    return zout(mpc(r, w * l - 1 / (w * c)))


def z_parallel(f, r, l, c):
    w = 2 * pi * f
    return zout(1 / mpc(1 / r, w * c - 1 / (w * l)))


def x_n(f, r, c):
    return 2 * pi * f * r * c


def u(rng, lo, hi):
    return 10 ** rng.uniform(lo, hi)


# name: (formula over mp numbers giving a list of outputs, sampler of the raw inputs)
FUNCS = {
    "reactance_capacitor": (lambda f, c: [1 / (2 * pi * f * c)], lambda g: [u(g, 0, 6), u(g, -11, -4)]),
    "reactance_inductor": (lambda f, l: [2 * pi * f * l], lambda g: [u(g, 0, 6), u(g, -6, 0)]),
    "impedance_rlc_series": (z_series, lambda g: [u(g, 1, 5), u(g, -1, 4), u(g, -5, -1), u(g, -9, -5)]),
    "impedance_rlc_parallel": (z_parallel, lambda g: [u(g, 1, 5), u(g, -1, 5), u(g, -5, -1), u(g, -9, -5)]),
    "rc_time_constant": (lambda r, c: [r * c], lambda g: [u(g, 0, 6), u(g, -11, -4)]),
    "rl_time_constant": (lambda l, r: [l / r], lambda g: [u(g, -6, 0), u(g, 0, 5)]),
    "rc_charge_voltage": (lambda v, r, c, t: [v * (1 - exp(-t / (r * c)))],
                          lambda g: [g.choice([-1, 1]) * u(g, -1, 2), u(g, 2, 5), u(g, -8, -5), None]),
    "rc_discharge_voltage": (lambda v, r, c, t: [v * exp(-t / (r * c))],
                             lambda g: [g.choice([-1, 1]) * u(g, -1, 2), u(g, 2, 5), u(g, -8, -5), None]),
    "rc_time_to_voltage": (lambda v, r, c, x: [-r * c * mpmath.log(1 - x / v)],
                           lambda g: [g.choice([-1, 1]) * u(g, -1, 2), u(g, 2, 5), u(g, -8, -5), None]),
    "rc_cutoff_hz": (lambda r, c: [1 / (2 * pi * r * c)], lambda g: [u(g, 0, 6), u(g, -11, -4)]),
    "rl_cutoff_hz": (lambda r, l: [r / (2 * pi * l)], lambda g: [u(g, 0, 5), u(g, -6, 0)]),
    "rc_lowpass_gain": (lambda f, r, c: [1 / sqrt(1 + x_n(f, r, c) ** 2)], lambda g: [None, u(g, 2, 5), u(g, -8, -5)]),
    "rc_highpass_gain": (lambda f, r, c: [x_n(f, r, c) / sqrt(1 + x_n(f, r, c) ** 2)],
                         lambda g: [None, u(g, 2, 5), u(g, -8, -5)]),
    "rc_lowpass_phase_rad": (lambda f, r, c: [-atan(x_n(f, r, c))], lambda g: [None, u(g, 2, 5), u(g, -8, -5)]),
    "rc_highpass_phase_rad": (lambda f, r, c: [atan2(1, x_n(f, r, c))], lambda g: [None, u(g, 2, 5), u(g, -8, -5)]),
    "lc_resonance_hz": (lambda l, c: [1 / (2 * pi * sqrt(l * c))], lambda g: [u(g, -6, 0), u(g, -11, -4)]),
    "quality_factor_series": (lambda r, l, c: [sqrt(l / c) / r], lambda g: [u(g, -1, 3), u(g, -5, 0), u(g, -9, -4)]),
    "quality_factor_parallel": (lambda r, l, c: [r * sqrt(c / l)], lambda g: [u(g, 1, 5), u(g, -5, 0), u(g, -9, -4)]),
    "bandwidth_hz": (lambda f, q: [f / q], lambda g: [u(g, 0, 7), u(g, -1, 3)]),
    "capacitor_energy_j": (lambda c, v: [c * v * v / 2], lambda g: [u(g, -11, -2), g.choice([-1, 1]) * u(g, -1, 3)]),
    "inductor_energy_j": (lambda l, i: [l * i * i / 2], lambda g: [u(g, -6, 0), g.choice([-1, 1]) * u(g, -3, 2)]),
}


def sample(g, name, sampler):
    raw = sampler(g)
    if "gain" in name or "phase" in name:
        raw[0] = 1 / (2 * float(pi) * raw[1] * raw[2]) * u(g, -2, 2)
    elif name in ("rc_charge_voltage", "rc_discharge_voltage"):
        raw[3] = raw[1] * raw[2] * g.uniform(0.02, 5)
    elif name == "rc_time_to_voltage":
        raw[3] = raw[0] * g.uniform(0.05, 0.95)
    return raw


def derivs(f, args, k):
    out = []
    for i in range(len(args)):
        order = tuple(1 if j == i else 0 for j in range(len(args)))
        out.append(mpmath.diff(lambda *a: f(*a)[k], args, order))
    return out


def function_cases(rng, lines):
    for name, (formula, sampler) in FUNCS.items():
        for _ in range(12):
            raw = sample(rng, name, sampler)
            args = [mp(x) for x in raw]
            outs = formula(*args)
            grads = [x for k in range(len(outs)) for x in derivs(formula, args, k)]
            lines.append("\t".join(["fn", name, " ".join(fl(x) for x in raw),
                                    " ".join(nstr(o) for o in outs), " ".join(nstr(x) for x in grads)]))


def series_values(name, lo_exp, hi_exp):
    return sorted({Fraction(float(Fraction(d, 100) * Fraction(10) ** e))
                   for e in range(lo_exp, hi_exp + 1) for d in TABLES[name]})


def pair_search(freq, name, cmin, cmax):
    vals = series_values(name, -12, 15)
    caps = [c for c in vals if Fraction(cmin) <= c <= Fraction(cmax)]
    cands = []
    for c in caps:
        for r in vals:
            err = abs(1 / (2 * pi * mp(freq) * mp(r) * mp(c)) - 1)
            cands.append((err, c, r))
    m = min(x[0] for x in cands)
    ties = [x for x in cands if x[0] <= m + mpf(10) ** -15]
    best = min(ties, key=operator.itemgetter(1, 2))
    return best[2], best[1]


def pair_cases(rng, lines):
    for name in ("E6", "E12", "E24"):
        for _ in range(5 if name == "E24" else 6):
            freq = u(rng, 0, 6)
            e = rng.randint(-10, -5)
            cmin, cmax = float(Fraction(10) ** e), float(Fraction(10) ** (e + 1))
            r, c = pair_search(freq, name, cmin, cmax)
            lines.append(f"pair\t{name}\t{freq!r}\t{cmin!r}\t{cmax!r}\t{fl(r)}\t{fl(c)}")


def main():
    rng = random.Random(20261226)
    lines = ["# generated by tools/oracle/reactance.py; do not edit",
             "# fn: name, inputs, outputs, gradient (row by row)",
             "# pair: series, frequency_hz, c_min_f, c_max_f, r, c"]
    function_cases(rng, lines)
    pair_cases(rng, lines)
    Path("tests/data").mkdir(parents=True, exist_ok=True)
    Path("tests/data/reactance.tsv").write_text("\n".join(lines) + "\n")


main()
