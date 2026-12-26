"""Writes the generated files of perl/ from capi/include/ricemath_circuits.h.

Usage: python3 -I tools/gen_perl.py [--check]   (--check fails when a committed file differs)
Files: perl/lib/Math/RiceMath/Circuits/Signatures.pm (the call table), perl/lib/Math/RiceMath/Circuits/Functions.pm
(one Perl function and one POD section for each C function) and the function table of perl/README.md between
the two marker lines. It reuses the call table of tools/gen_python.py; units come from spec/functions/*.yaml.
"""
import importlib.util
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "perl" / "lib" / "Math" / "RiceMath" / "Circuits"
README = ROOT / "perl" / "README.md"
BEGIN = "<!-- functions:begin (written by tools/gen_perl.py) -->"
END = "<!-- functions:end -->"

_spec = importlib.util.spec_from_file_location("gen_python", ROOT / "tools" / "gen_python.py")
gen_python = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gen_python)

OUTDOC = {"f64": "a number", "u32": "an integer", "i32": "an integer", "u64": "an integer", "bool": "1 or 0",
          "measured": "[value, std_dev]",
          "uncertain": "[value, std_dev, warning] (warning: none, near_limit or outside_calibration)",
          "uncertains": "a list of [value, std_dev, warning]",
          "astable": "[time_high_s, time_low_s, period_s, frequency_hz, duty]",
          "ledchoice": "[exact_ohm, resistor_ohm, real_current_a, resistor_power_w, led_power_w, supply_power_w, efficiency]",
          "dividerchoice": "[r_top, r_bottom, real_v_out, error_percent, current_a, power_top_w, power_bottom_w, source_resistance_ohm]",
          "wiredrop": "[resistance_ohm, drop_v, drop_percent, load_voltage_v, loss_w]",
          "impedance": "[real, imag, magnitude, phase_rad]",
          "pair": "[kind (single, series or parallel), first, second, value]",
          "rcolors": "[value, tolerance_percent, temp_coeff_ppm or undef]",
          "f64sOut": "a list of numbers", "colors": "a list of colour names", "u16s": "a list of integers"}
INDOC = {"f64": "number", "u32": "integer", "i32": "integer", "u64": "integer", "usize": "integer",
         "series": "series name (E3, E6, E12, E24, E48, E96 or E192)", "measured": "pair [value, std_dev]",
         "f64s": "list of numbers", "u64s": "list of integers", "colors": "list of colour names",
         "measureds": "list of pairs [value, std_dev]", "text": "text"}


def perl_value(value):
    """Perl source of a plain Python value (dict, list, str, int) on one line."""
    if isinstance(value, dict):
        return "{ " + ", ".join(f"{k} => {perl_value(v)}" for k, v in sorted(value.items())) + " }"
    if isinstance(value, list):
        return "[ " + ", ".join(perl_value(v) for v in value) + " ]"
    if isinstance(value, int):
        return str(value)
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'") + "'"


def table():
    funcs = gen_python.gen_wasm.parse_header()
    sigs = gen_python.gen_wasm.build_signatures(funcs, gen_python.gen_wasm.multi_sizes())
    out = {}
    for sig in sigs.values():
        name = gen_python.snake(sig["sym"])
        out[name] = {"sym": sig["sym"], "args": gen_python.fix_names(sig["args"]),
                     "outs": gen_python.fix_names(sig["outs"])}
    return out


def parameters(args):
    """(names of the Perl parameters, text of each for the documentation)."""
    names, docs = [], []
    for a in args:
        if a["t"] == "group":
            names += ["values", "std_devs", "correlation"]
            docs += [("values", f"list of {a['count']} numbers"), ("std_devs", f"list of {a['count']} numbers"),
                     ("correlation", "optional list of rows, or undef")]
        else:
            names.append(a["n"])
            docs.append((a["n"], INDOC[a["t"]]))
    return names, docs


def returns(name, sig):
    outs = sig["outs"]
    if name == "parallel_exact":
        return "a Math::BigRat (the exact value)"
    if len(outs) == 1:
        return OUTDOC[outs[0]["t"]]
    return "an array reference of: " + "; ".join(f"{o['n']}: {OUTDOC[o['t']]}" for o in outs)


def base_of(name, sigs):
    for tail in ("_u", "_propagate"):
        if name.endswith(tail) and name.removesuffix(tail) in sigs:
            return name.removesuffix(tail)
    return name


def build_function(name, sig, sigs):
    names, _docs = parameters(sig["args"])
    fields = gen_python.spec_fields(base_of(name, sigs))
    base = base_of(name, sigs)
    if base != name and name.endswith("_u"):
        what = f"Like C<{base}>; each input is a pair C<[value, std_dev]>."
    elif base != name:
        what = f"Like C<{base}>, with a list of values, a list of standard deviations and an optional correlation matrix; gives C<[result, gradient]>."
    else:
        what = f"Calls C<{name}> of the library."
    text = [what]
    if "units" in fields:
        text.append(f"Units: {fields['units']}.")
    if "valid_range" in fields:
        text.append(f"Valid input: {fields['valid_range']}.")
    text.append(f"Returns {returns(name, sig)}.")
    head = f"=head2 {name}( " + ", ".join("$" + n for n in names) + " )" if names else f"=head2 {name}()"
    return [head, "", " ".join(text), ""]


def build():
    sigs = table()
    names = sorted(sigs)
    sig_text = ["package Math::RiceMath::Circuits::Signatures;", "",
                "# The call table of the C library. Written by tools/gen_perl.py. Do not edit by hand.", "",
                "use strict;", "use warnings;", "use Exporter 'import';", "",
                "our $VERSION = '0.1.0';", "our @EXPORT_OK = qw(%SIGNATURE);", "",
                "our %SIGNATURE = ("]
    for n in names:
        sig_text.append(f"    {n} => {perl_value(sigs[n])},")
    sig_text += [");", "", "1;", ""]
    pod = []
    for n in names:
        pod += build_function(n, sigs[n], sigs)
    head = ["package Math::RiceMath::Circuits::Functions;", "",
            "# One function for each entry of the call table. Written by tools/gen_perl.py. Do not edit by hand.", "",
            "use strict;", "use warnings;", "use parent 'Exporter';",
            "use Math::RiceMath::Circuits::Signatures qw(%SIGNATURE);", "",
            "our $VERSION = '0.1.0';", "our ( @EXPORT_OK, %EXPORT_TAGS );", "",
            "# A function is built from its table entry: a closure over the entry, named in this package.",
            "for my $name ( sort keys %SIGNATURE ) {",
            "    my $signature = $SIGNATURE{$name};",
            "    my $code = $name eq 'e_series_values'",
            "      ? sub { return Math::RiceMath::Circuits::e_series_values_call(@_) }",
            "      : sub { return Math::RiceMath::Circuits::call( $signature, @_ ) };",
            "    ## no critic (ProhibitNoStrict)",
            "    no strict 'refs';",
            "    *{$name} = $code;",
            "    push @EXPORT_OK, $name;",
            "}",
            "%EXPORT_TAGS = ( all => [@EXPORT_OK] );", ""]
    doc = ["1;", "", "__END__", "", "=head1 NAME", "",
           "Math::RiceMath::Circuits::Functions - the functions of the circuits library", "",
           "=head1 SYNOPSIS", "", "    use Math::RiceMath::Circuits qw(rc_cutoff_hz);",
           "    print rc_cutoff_hz( 10000, 1e-8 ), \"\\n\";", "",
           "=head1 DESCRIPTION", "",
           "One function for each C function of the library. Import them with L<Math::RiceMath::Circuits>.",
           "A number is a Perl number; a list is an array reference; a value with a tolerance is a pair",
           "C<[value, std_dev]>. A rejected input dies with a L<Math::RiceMath::Circuits::Error>.", "",
           "=head1 FUNCTIONS", ""]
    functions = "\n".join(head + doc + pod + ["=head1 LICENSE", "", "MIT OR Apache-2.0.", "", "=cut", ""])
    rows = ["| Function | Inputs | Units | Result |", "| --- | --- | --- | --- |"]
    for n in names:
        pn, _ = parameters(sigs[n]["args"])
        units = gen_python.spec_fields(base_of(n, sigs)).get("units", "SI units or none")
        rows.append(f"| `{n}` | {', '.join('`' + x + '`' for x in pn) or 'none'} | {units.replace('|', '/')} | "
                    f"{returns(n, sigs[n]).replace('|', '/')} |")
    readme = README.read_text(encoding="utf-8") if README.exists() else f"{BEGIN}\n{END}\n"
    before, _, rest = readme.partition(BEGIN)
    _, _, after = rest.partition(END)
    return {LIB / "Signatures.pm": "\n".join(sig_text), LIB / "Functions.pm": functions,
            README: before + BEGIN + "\n" + "\n".join(rows) + "\n" + END + after}


def main():
    gen_python.write_or_check(build(), "gen_perl.py", "perl package files")


if __name__ == "__main__":
    main()
