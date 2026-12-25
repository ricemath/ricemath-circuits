"""Writes perl/lib/Math/RiceMath/Circuits.pm and the function table of perl/README.md.

Usage: python3 -I tools/gen_perl.py [--check]   (--check fails when a committed file differs)
It reuses the call table of tools/gen_wasm.py and the helpers of tools/gen_python.py. The units come
from spec/functions/*.yaml.
"""
import importlib.util
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gen_python = load("gen_python")
gen_wasm = gen_python.gen_wasm
MODULE = ROOT / "perl" / "lib" / "Math" / "RiceMath" / "Circuits.pm"
README = ROOT / "perl" / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_perl.py) -->"
END = "<!-- functions:end -->"
SPECIAL = "e_series_values"

OUT_DOC = {
    "f64": "a number", "u32": "an integer", "i32": "an integer", "u64": "an integer",
    "bool": "1 or 0", "measured": "a hash with value and std_dev",
    "uncertain": "a hash with value, std_dev and warning (none, near_limit or outside_calibration)",
    "uncertains": "an array of hashes with value, std_dev and warning",
    "astable": "a hash with time_high_s, time_low_s, period_s, frequency_hz and duty",
    "impedance": "a hash with real, imag, magnitude and phase_rad",
    "pair": "a hash with kind (single, series or parallel), first, second and value",
    "rcolors": "a hash with value, tolerance_percent and temp_coeff_ppm (undef when the code has no such band)",
    "f64sOut": "an array of numbers", "colors": "an array of colour names", "u16s": "an array of integers",
}


def pod_text(text):
    """Plain text for POD: no angle brackets, no markdown."""
    return text.replace("->", "to").replace("<=", "at most").replace(">=", "at least").replace("<", "below ").replace(">", "above ").replace("`", "")


def ret_doc(outs):
    if len(outs) == 1:
        return OUT_DOC[outs[0]["t"]]
    return "a list: " + "; ".join(f"{o['n']}: {OUT_DOC[o['t']]}" for o in outs)


def arg_names(args):
    names = []
    for a in args:
        names += ["values", "std_devs", "correlation"] if a["t"] == "group" else [a["n"]]
    return names


def signature_text(sig):
    def item(x):
        return f"{x['n']}:{x['t']}" + (f":{x['count']}" if "count" in x else "")
    return " ".join(item(a) for a in sig["args"]) + " > " + " ".join(item(o) for o in sig["outs"])


def build_sub(name, sig):
    base, form = name, "plain"
    for tail in ("_u", "_propagate"):
        if name.endswith(tail):
            base, form = name.removesuffix(tail), tail
    fields = gen_python.spec_fields(base)
    shown = ", ".join("$" + n for n in arg_names(sig["args"]))
    if form == "_u":
        text = f"Like C<{base}>, with each measured input as a pair C<[value, std_dev]>; the result has a spread."
    elif form == "_propagate":
        text = f"Like C<{base}>, with C<$values> and C<$std_devs> as array references and C<$correlation> as undef or n by n numbers; it also gives the gradient."
    else:
        text = f"Calls C<rm_circuits_{name}> of the C library."
    if "units" in fields:
        text += f" Units: {pod_text(fields['units'])}."
    if "valid_range" in fields:
        text += f" Valid input: {pod_text(fields['valid_range'])}."
    text += f" Returns {ret_doc(sig['outs'])}."
    pod = [f"=head2 {name}", "", f"    my $result = {name}({shown});", "", text, "", "=cut", ""]
    if name == SPECIAL:
        code = f"sub {name} {{ return Math::RiceMath::Circuits::Core::e_series_values(@_) }}"
    else:
        code = f"sub {name} {{ return call( '{name}', '{signature_text(sig)}', @_ ) }}"
    return "\n".join(pod + [code, ""])


def build():
    funcs = gen_wasm.parse_header()
    table = gen_wasm.build_signatures(funcs, gen_wasm.multi_sizes())
    sigs = {}
    for sig in table.values():
        name = gen_python.snake(sig["sym"])
        sigs[name] = {"sym": sig["sym"], "args": gen_python.fix_names(sig["args"]), "outs": gen_python.fix_names(sig["outs"])}
    names = sorted(sigs)
    head = f'''package Math::RiceMath::Circuits;

# Written by tools/gen_perl.py from capi/include/ricemath_circuits.h. Do not edit by hand.
use strict;
use warnings;

our $VERSION = '0.1.0';

use Exporter 'import';
use Math::RiceMath::Circuits::Core ();
use Math::RiceMath::Circuits::Error ();

our @EXPORT_OK = qw(
{chr(10).join("    " + n for n in names)}
);
our %EXPORT_TAGS = ( all => [@EXPORT_OK] );

sub call {{ return Math::RiceMath::Circuits::Core::call(@_) }}

=head1 NAME

Math::RiceMath::Circuits - everyday electronics formulas over a C library

=head1 SYNOPSIS

    use Math::RiceMath::Circuits qw(rc_cutoff_hz);
    print rc_cutoff_hz( 10000.0, 1e-8 ), "\\n";

=head1 DESCRIPTION

Standard resistor values (E3 to E192), colour codes, dividers, filters, resonance, 555 timers, wire gauges and
decibels. Each function has a plain form, a form that ends in C<_u> (each input is a pair C<[value, std_dev]>)
and a form that ends in C<_propagate> (the values, the standard deviations and a correlation).

Pass the arguments in the order of the C<SYNOPSIS> of each function. A rejected input makes the function die
with a L<Math::RiceMath::Circuits::Error> that has kind, name and reason. Import a function by name, or all of them with C<:all>.

=head1 FUNCTIONS

=cut

'''
    body = [build_sub(n, sigs[n]) for n in names]
    rows = ["| Function | Arguments | Units | Result |", "| --- | --- | --- | --- |"]
    for n in names:
        base = n.removesuffix("_propagate").removesuffix("_u")
        units = pod_text(gen_python.spec_fields(base).get("units", "see the POD")).replace("|", "/")
        rows.append(f"| `{n}` | `{', '.join(arg_names(sigs[n]['args']))}` | {units} | {ret_doc(sigs[n]['outs']).replace('|', '/')} |")
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    return {MODULE: head + "\n".join(body) + "\n1;\n",
            README: before + BEGIN + "\n" + "\n".join(rows) + "\n" + END + after}


def main():
    gen_python.write_or_check(build(), "gen_perl.py", "perl package files")


if __name__ == "__main__":
    main()
