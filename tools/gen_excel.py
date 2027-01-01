"""Writes excel/functions.json, excel/manifest.xml, excel/src/generated.ts and the function list of excel/README.md.

Usage: python3 -I tools/gen_excel.py [--check]   (--check fails when a committed file differs)
Input: wasm/js/signatures.js (call table of the npm package) and docs/pages/functions.md (plain words).
"""
import json
import re
import sys
from pathlib import Path
from xml.dom import minidom

ROOT = Path(__file__).resolve().parent.parent
SIGNATURES = ROOT / "wasm" / "js" / "signatures.js"
PAGE = ROOT / "docs" / "pages" / "functions.md"
OUT = ROOT / "excel"
BEGIN = "<!-- functions:begin (written by tools/gen_excel.py) -->"
END = "<!-- functions:end -->"
NAMESPACE = "RICEMATH.CIRCUITS"
ADDIN_ID = "6c2f1d0e-3b7a-4f5e-9a41-2d8c5e7b9a10"

# Argument types that one cell or one range of cells can carry, with the Excel type.
IN_TYPE = {"f64": "number", "i32": "number", "u32": "number", "usize": "number", "series": "string",
           "text": "string", "f64s": "number", "colors": "string"}
MATRIX_IN = {"f64s", "colors"}
# Results that flatten to numbers, text or booleans.
OUT_OK = {"f64", "u32", "i32", "bool", "u16s", "f64sOut", "colors", "measured", "uncertain", "uncertains",
          "astable", "impedance", "pair", "rcolors", "dividerchoice", "ledchoice", "wiredrop"}
REASON = {"batchOut": "requires a caller-owned double output buffer and a first-error row index",
          "measured": "takes a number with a standard deviation", "measureds": "takes numbers with standard deviations",
          "group": "takes a group of values with standard deviations and a correlation",
          "u64": "takes whole numbers beyond 2^53", "u64s": "takes whole numbers beyond 2^53"}


def snake(camel):
    return re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", camel).lower()


def load():
    text = SIGNATURES.read_text(encoding="utf-8")
    body = text.split("export const signatures = ", 1)[1].rstrip().rstrip(";")
    return json.loads(body)


def plain_words():
    """name -> first sentence of the line in docs/pages/functions.md that defines it."""
    words = {}
    for line in PAGE.read_text(encoding="utf-8").splitlines():
        if not line.startswith("- `"):
            continue
        marks = [(m.start(), m.group(1)) for m in re.finditer(r"`([a-z0-9_]+)\(", line)]
        if not marks:
            continue
        cuts = [m[0] for m in marks] + [len(line)]
        texts = []
        for i in range(len(marks)):
            seg = line[cuts[i]:cuts[i + 1]]
            texts.append(seg.split("`: ", 1)[1] if "`: " in seg else None)
        for i in range(len(marks) - 1, -1, -1):
            if texts[i] is None and i + 1 < len(marks):
                texts[i] = texts[i + 1]
        for (_, n), t in zip(marks, texts):
            if t:
                t = t.strip().rstrip(",; ")
                sentence = re.split(r"\. (?=[A-Z`])", t, maxsplit=1)[0].rstrip(".")
                words.setdefault(n, sentence)
    return words


def classify(table):
    """Returns (functions, excluded): functions is a list of dicts; excluded maps name to a reason."""
    words = plain_words()
    funcs, excluded = [], {}
    for camel, sig in sorted(table.items(), key=lambda kv: kv[1]["sym"]):
        name = sig["sym"].removeprefix("rm_circuits_")
        if "form" in sig:
            excluded[name] = ("uses a JavaScript number form; worksheet cells use the plain double-precision function, "
                              "and do not carry bigint or exact fraction records")
            continue
        bad = [a["t"] for a in sig["args"] if a["t"] not in IN_TYPE]
        bad += [o["t"] for o in sig["outs"] if o["t"] not in OUT_OK]
        if bad:
            excluded[name] = REASON.get(bad[0], f"has an input or result of type {bad[0]}")
            continue
        scalar = len(sig["outs"]) == 1 and sig["outs"][0]["t"] in ("f64", "u32", "i32", "bool", "u64")
        base = re.sub(r"_(u|propagate)$", "", name)
        funcs.append({"name": name, "camel": camel, "sig": sig, "scalar": scalar,
                      "words": words.get(name) or words.get(base, "")})
    return funcs, excluded


def description(f):
    text = f["words"].replace("`", "")
    return (text or f"Function {f['name']} of the library.")[:250]


def functions_json(funcs):
    items = []
    for f in funcs:
        params = []
        for a in f["sig"]["args"]:
            p = {"name": snake(a["n"]), "description": f"{snake(a['n'])} ({'range' if a['t'] in MATRIX_IN else a['t'] if a['t'] in ('series', 'text') else 'number'})",
                 "type": IN_TYPE[a["t"]], "dimensionality": "matrix" if a["t"] in MATRIX_IN else "scalar"}
            params.append(p)
        item = {"id": f["name"].upper(), "name": f["name"].upper(), "description": description(f),
                "parameters": params,
                "result": {"type": "any", "dimensionality": "scalar" if f["scalar"] else "matrix"},
                "options": {"requiresAddress": False}}
        items.append(item)
    return json.dumps({"allowCustomDataForDataTypeAny": True, "functions": items}, indent=2) + "\n"


def manifest():
    xml = f"""<?xml version="1.0" encoding="UTF-8"?>
<OfficeApp xmlns="http://schemas.microsoft.com/office/appforoffice/1.1"
           xmlns:bt="http://schemas.microsoft.com/office/officeappbasictypes/1.0"
           xmlns:ov="http://schemas.microsoft.com/office/taskpaneappversionoverrides"
           xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:type="TaskPaneApp">
  <Id>{ADDIN_ID}</Id>
  <Version>0.1.0.0</Version>
  <ProviderName>Kevin J. Rice</ProviderName>
  <DefaultLocale>en-US</DefaultLocale>
  <DisplayName DefaultValue="Ricemath circuits"/>
  <Description DefaultValue="Electronics formulas with tolerances as Excel functions."/>
  <Hosts><Host Name="Workbook"/></Hosts>
  <DefaultSettings><SourceLocation DefaultValue="https://localhost:3000/index.html"/></DefaultSettings>
  <Permissions>ReadWriteDocument</Permissions>
  <VersionOverrides xmlns="http://schemas.microsoft.com/office/taskpaneappversionoverrides" xsi:type="VersionOverridesV1_0">
    <Hosts>
      <Host xsi:type="Workbook">
        <AllFormFactors>
          <ExtensionPoint xsi:type="CustomFunctions">
            <Script><SourceLocation resid="Functions.Script.Url"/></Script>
            <Page><SourceLocation resid="Functions.Page.Url"/></Page>
            <Metadata><SourceLocation resid="Functions.Metadata.Url"/></Metadata>
            <Namespace resid="Functions.Namespace"/>
          </ExtensionPoint>
        </AllFormFactors>
      </Host>
    </Hosts>
    <Resources>
      <bt:Urls>
        <bt:Url id="Functions.Script.Url" DefaultValue="https://localhost:3000/dist/functions.js"/>
        <bt:Url id="Functions.Metadata.Url" DefaultValue="https://localhost:3000/functions.json"/>
        <bt:Url id="Functions.Page.Url" DefaultValue="https://localhost:3000/index.html"/>
      </bt:Urls>
      <bt:ShortStrings>
        <bt:String id="Functions.Namespace" DefaultValue="{NAMESPACE}"/>
      </bt:ShortStrings>
    </Resources>
  </VersionOverrides>
</OfficeApp>
"""
    minidom.parseString(xml)  # the manifest must be well formed
    return xml


def generated_ts(funcs):
    lines = ["// Written by tools/gen_excel.py. Do not edit by hand.",
             'import { define, type Spec } from "./runtime.ts";', "",
             "export const specs: Record<string, Spec> = {"]
    for f in funcs:
        args = ", ".join(json.dumps({"n": snake(a["n"]), "t": a["t"]}, separators=(",", ":")) for a in f["sig"]["args"])
        lines.append(f'  {f["name"].upper()}: {{ call: "{f["camel"]}", args: [{args}], scalar: {str(f["scalar"]).lower()} }},')
    lines += ["};", "", "export const functions = define(specs);", ""]
    return "\n".join(lines)


def readme_block(funcs, excluded):
    rows = [BEGIN, "| Function | Inputs | Result |", "| --- | --- | --- |"]
    for f in funcs:
        ins = ", ".join(f"`{snake(a['n'])}`" for a in f["sig"]["args"]) or "none"
        words = f["words"].replace("|", "/").replace("`", "") or "see the list of the library"
        shape = "one value" if f["scalar"] else "an array (a row)"
        rows.append(f"| `{f['name'].upper()}` | {ins} | {shape}. {words} |")
    rows += ["", "Functions that Excel cannot call, with the reason:", ""]
    by = {}
    for n, r in sorted(excluded.items()):
        by.setdefault(r, []).append(f"`{n}`")
    for r, names in by.items():
        rows.append(f"- {r}: " + ", ".join(names))
    rows.append(END)
    return "\n".join(rows)


def main():
    table = load()
    funcs, excluded = classify(table)
    readme = (OUT / "README.md").read_text(encoding="utf-8") if (OUT / "README.md").exists() else f"{BEGIN}\n{END}\n"
    head, rest = readme.split(BEGIN, 1)
    tail = rest.split(END, 1)[1]
    files = {
        OUT / "functions.json": functions_json(funcs),
        OUT / "manifest.xml": manifest(),
        OUT / "src" / "generated.ts": generated_ts(funcs),
        OUT / "README.md": head + readme_block(funcs, excluded) + tail,
    }
    check = "--check" in sys.argv
    bad = []
    for path, text in files.items():
        if check:
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                bad.append(str(path.relative_to(ROOT)))
        else:
            path.write_text(text, encoding="utf-8")
    if bad:
        sys.exit("gen_excel: out of date: " + ", ".join(bad) + " (run python3 -I tools/gen_excel.py)")
    print(f"gen_excel: {len(funcs)} Excel functions, {len(excluded)} named as not callable")


if __name__ == "__main__":
    main()
