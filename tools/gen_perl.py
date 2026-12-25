"""Writes the function table and the reference pages of the Perl package from the C header.

Usage: python3 -I tools/gen_perl.py [--check]   (--check fails when a committed file differs)
Writes perl/lib/Math/RiceMath/Circuits/Functions.pm and perl/README.md.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HEADER = ROOT / "capi" / "include" / "ricemath_circuits.h"
PAGE = ROOT / "docs" / "pages" / "functions.md"
FUNCTIONS = ROOT / "perl" / "lib" / "Math" / "RiceMath" / "Circuits" / "Functions.pm"
README = ROOT / "perl" / "README.md"

# Number of results of the functions that have more than one.
RESULTS = {"delta_to_wye": 3, "wye_to_delta": 3, "impedance_rlc_series": 4,
           "impedance_rlc_parallel": 4, "timer_555_astable": 5}
RECORDS = {"rm_circuits_measured_t": "measured", "rm_circuits_pair_t": "pair",
           "rm_circuits_astable555_t": "astable555", "rm_circuits_impedance_t": "impedance",
           "rm_circuits_resistor_colors_t": "resistor_colors"}
LISTS = {"const double *": "F", "const uint64_t *": "U", "const rm_circuits_measured_t *": "M",
         "const uint8_t *": "T", "const int32_t *": "B"}
SCALARS = {"double": "f", "int32_t": "i", "uint32_t": "u", "size_t": "z", "rm_circuits_measured_t": "m"}


def parse_header():
    text = HEADER.read_text()
    rows = []
    for m in re.finditer(r"^int32_t rm_circuits_(\w+)\((.*)\);$", text, re.M):
        params = []
        for p in m.group(2).split(", "):
            found = re.fullmatch(r"(.+?)(\w+)", p)
            params.append((found.group(1).strip(), found.group(2)))
        rows.append((m.group(1), params[:-1]))  # the last one is the detail
    return rows


def form_of(name):
    for suffix in ("_propagate", "_u"):
        if name.endswith(suffix):
            return name[: -len(suffix)], suffix[1:]
    return name, "plain"


def classify(name, params):
    base, form = form_of(name)
    ins, outs, i = [], [], 0
    while i < len(params):
        t, n = params[i]
        if n == "values" and i + 1 < len(params) and params[i + 1][1] == "std_devs":
            ins += [("pv", "values"), ("ps", "std_devs"), ("pc", "correlation")]
            i += 3
        elif t in LISTS and n != "needed":
            ins.append((LISTS[t], n))
            i += 2
        elif n in ("out", "top", "bottom", "r", "c", "ra", "rb", "numerator", "denominator",
                   "gradient", "jacobian", "colors", "needed") and t.endswith("*") or n == "capacity":
            if n == "out" and t == "uint16_t *":
                outs.append(("esv", "values"))
                i += 3
                continue
            if n == "capacity":
                i += 1
                continue
            kinds = {"double *": "f", "uint32_t *": "u32", "int32_t *": "i32",
                     "rm_circuits_uncertain_t *": "unc"}
            if n == "gradient":
                outs.append(("g", "gradient"))
            elif n == "jacobian":
                outs.append(("j", "jacobian"))
            elif n == "colors":
                outs.append(("colors", "colors"))
            elif n in ("top", "r", "ra"):
                outs.append(("f2", n + "," + params[i + 1][1]))
                i += 1
            elif n == "numerator":
                outs.append(("u64p", "numerator,denominator"))
                i += 1
            elif t[:-1].strip() in RECORDS and t != "rm_circuits_measured_t *" or \
                    t == "rm_circuits_measured_t *":
                outs.append(("rec:" + RECORDS[t[:-1].strip()], "value"))
            elif n == "out" and t == "int32_t *" and any(k == "z" for k, _ in ins):
                outs.append(("colors", "colors"))
            else:
                outs.append((kinds[t], "value"))
            i += 1
        else:
            ins.append((SCALARS[t], n))
            i += 1
    return base, form, ins, outs


def build():
    rows = parse_header()
    measured = {}
    for name, params in rows:
        base, form = form_of(name)
        if form == "u":
            measured[base] = sum(1 for t, _ in params if t == "rm_circuits_measured_t")
    table = []
    for name, params in rows:
        base, form, ins, outs = classify(name, params)
        count = RESULTS.get(base, 1)
        if form == "propagate":
            nin = measured[base]
        else:
            nin = 0
        table.append((name, form, base, ins, outs, nin, count))
    return table


def descriptions():
    found = {"identity": "C<identity(value)>: gives the number back. It tests the call path."}
    for line in PAGE.read_text().splitlines():
        if not line.startswith("- "):
            continue
        text = re.sub(r"`([^`]*)`", r"C<\1>", line[2:])
        for name in re.findall(r"`(\w+)\(", line):
            found.setdefault(name, text)
    return found


def perl_args(ins):
    out = []
    for kind, n in ins:
        out.append({"pv": "\\@values", "ps": "\\@std_devs", "pc": "\\@correlation or undef"}.get(kind) or
                   ("\\@" + n if kind in "FUMB" else "$" + n))
    return ", ".join(out)


def functions_pm(table, desc):
    lines = ["# Written by tools/gen_perl.py from capi/include/ricemath_circuits.h. Do not edit by hand.",
             "package Math::RiceMath::Circuits::Functions;", "", "use strict;", "use warnings;", "",
             "our $VERSION = '0.001';", "",
             "# name => 'inputs | outputs | argument names | result names | inputs of a propagate form | results'",
             "our %SPEC = ("]
    for name, form, base, ins, outs, nin, count in table:
        row = " | ".join([" ".join(k for k, _ in ins), " ".join(k for k, _ in outs),
                          " ".join(n for _, n in ins), " ".join(n for _, n in outs), str(nin), str(count)])
        lines.append(f"    {name} => '{row}',")
    lines += [");", "", "1;", "", "__END__", "", "=head1 NAME", "",
              "Math::RiceMath::Circuits::Functions - the function table and the function reference", "",
              "=head1 DESCRIPTION", "",
              "This page lists each function of L<Math::RiceMath::Circuits>. The plain form takes numbers.",
              "The C<_u> form takes measured numbers, each as C<[value, std_dev]>.",
              "The C<_propagate> form takes C<\\@values>, C<\\@std_devs> and a correlation matrix (or C<undef>).", "",
              "=head1 FUNCTIONS", "", "=over 4", ""]
    for name, form, base, ins, outs, nin, count in table:
        text = desc.get(base, "See the page of the functions in the documentation of the library.")
        lines += [f"=item B<{name}>({perl_args(ins)})", "", text, ""]
    lines += ["=back", "", "=head1 LICENSE", "", "MIT OR Apache-2.0.", "", "=cut", ""]
    return "\n".join(lines)


HEAD = """# Math::RiceMath::Circuits for Perl

This package gives Perl the functions of the `ricemath-circuits` library: parts of electronic circuits,
such as resistors, dividers, filters, timers and converters. Each result is the same number that the Rust
library gives.

## Install

You need Perl 5.20 or newer, the module `FFI::Platypus` and the shared library of the C interface.
Build the shared library once, then install the module:

```sh
cargo build --release --offline --locked -p ricemath-circuits-capi
cd perl
cpanm --installdeps .
perl Makefile.PL && make && make test
```

The module looks for the library in the folder `target/release` of the repository. To use another place, set the
variable `RICEMATH_CIRCUITS_LIB` to the full name of the shared library.

## Example

```perl
use strict;
use warnings;
use Math::RiceMath::Circuits qw(led_resistor timer_555_astable);

# A 5 V supply, a LED of 2 V and 20 mA need a resistor of:
print led_resistor(5.0, 2.0, 0.02), " ohm\\n";

# A 555 timer with 1 kOhm, 10 kOhm and 1 uF:
my $t = timer_555_astable(1000, 10000, 1e-6);
printf "%.3f Hz, duty %.4f\\n", $t->{frequency_hz}, $t->{duty};
```

Output:

```text
@EXAMPLE@
```

## How to read an error

A function that refuses its input dies with an error object. The object has three parts:

- `kind`: one of `invalid`, `length`, `overflow`, `null` or `internal`.
- `name`: the name of the argument that the library refused.
- `reason`: a short text.

```perl
use Scalar::Util qw(blessed);
my $ok = eval { led_resistor(2.0, 5.0, 0.02); 1 };
if (!$ok && blessed($@)) {
    print $@->kind, " ", $@->name, ": ", $@->reason, "\\n";
}
```

Output:

```text
@ERROR@
```

An argument that is not a number is an error of kind `invalid` too.

## What each form takes

- The plain form takes numbers and gives a number. A function with several results gives a hash reference
  (`impedance_rlc_series`, `timer_555_astable`, `resistor_best_pair`, `resistor_from_colors`), an array
  reference (`delta_to_wye`, `wye_to_delta`, `e_series_values`) or a list (`divider_best_pair`,
  `rc_pair_for_cutoff`, `timer_555_parts`, `parallel_exact`).
- The `_u` form takes each measured number as `[value, std_dev]` and gives a hash reference with `value`,
  `std_dev` and `warning` (0 none, 1 near limit, 2 outside calibration).
- The `_propagate` form takes `\\@values`, `\\@std_devs` and a correlation matrix (a flat array reference of
  rows, or `undef`). It gives the hash of the `_u` form with `gradient` added. A function with several results
  gives `results` and `jacobian` (one row for each result).
- A list of numbers is an array reference. A series is a number: 0 E3, 1 E6, 2 E12, 3 E24, 4 E48, 5 E96, 6 E192.
  A colour is a number: 0 black, 1 brown, 2 red, 3 orange, 4 yellow, 5 green, 6 blue, 7 violet, 8 grey, 9 white,
  10 gold, 11 silver, 12 none.

## Functions

Units: ohm, farad, henry, hertz, volt, ampere, second, watt, unless a line says otherwise.
Each line gives the plain call. The forms `_u` and `_propagate` have the same name with that ending.

@FUNCTIONS@

## Release notes

- 0.001: first release. Each function of the C interface has a Perl function, for the plain form, the `_u` form
  and the `_propagate` form.
"""


def readme(table, desc):
    seen, items = set(), []
    for name, form, base, ins, outs, nin, count in table:
        if form != "plain" or base in seen:
            continue
        seen.add(base)
        items.append(f"- `{base}`: " + desc.get(base, "see the library documentation.").replace("C<", "`").replace(">", "`"))
    text = HEAD.replace("@FUNCTIONS@", "\n".join(items))
    old = README.read_text() if README.exists() else ""
    for key in ("EXAMPLE", "ERROR"):
        m = re.search(rf"(?s)Output:\n\n```text\n(.*?)\n```", old)
        text = text.replace(f"@{key}@", "@KEEP@", 1)
    kept = re.findall(r"(?s)Output:\n\n```text\n(.*?)\n```", old)
    for k in kept[:2]:
        text = text.replace("@KEEP@", k, 1)
    return text.replace("@KEEP@", "(run perl/t/readme.t to fill in)")


def main():
    table = build()
    desc = descriptions()
    files = {FUNCTIONS: functions_pm(table, desc), README: readme(table, desc)}
    bad = 0
    for path, text in files.items():
        if "--check" in sys.argv:
            if not path.exists() or path.read_text() != text:
                print(f"{path.relative_to(ROOT)} differs from the generator output", file=sys.stderr)
                bad = 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
    sys.exit(bad)


if __name__ == "__main__":
    main()
