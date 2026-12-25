"""Bibliography register: --check fails on a gap that is not named; --write makes the generated files.

Reads docs/bibliography/works.toml and functions.toml, docs/methods/*.md, docs/missing-citations.txt
and docs/bibliography/first-gaps.txt. Python standard library only.
"""
import argparse
import re
import sys
import tomllib
from pathlib import Path

WORK_KINDS = {"paper", "book", "standard", "report", "dataset", "web", "code"}
FN_KINDS = {"published", "textbook", "derived", "definition", "algorithm", "constants", "same-as"}
READS = {"direct", "via", "none"}
ROLES = {"formula", "algorithm", "constants", "range", "see-also"}
RANK = {"none": 0, "via": 1, "direct": 2}
PLAIN = {"direct": "read directly", "via": "known only through another work", "none": "not read"}
BEGIN, END = "/// <!-- bib:begin -->", "/// <!-- bib:end -->"
README_BEGIN, README_END = "<!-- bibliography:start -->", "<!-- bibliography:end -->"
PAGE_BEGIN, PAGE_END = "<!-- sources:start -->", "<!-- sources:end -->"


def scan_file(text):
    """Returns [(name, line index of a documented `pub fn` or None)] for one source file."""
    out = []
    lines = text.split("\n")
    owner = None
    for i, line in enumerate(lines):
        m = re.match(r"impl(?:<[^>]*>)?\s+(\w+)(?:<[^>]*>)?\s*\{", line)
        if m:
            owner = m.group(1)
        elif line.startswith("}"):
            owner = None
        m = re.match(r"pub (?:const )?fn (\w+)", line)
        if m:
            out.append((m.group(1), i))
        m = re.match(r"    pub (?:const )?fn (\w+)", line)
        if m and owner:
            out.append((f"{owner}::{m.group(1)}", i))
    for m in re.finditer(r"^forms!\(\s*(\w+),\s*(\w+),", text, re.MULTILINE):
        out += [(m.group(1), None), (m.group(2), None)]
    return out


def scan(root):
    names = {}
    for path in sorted((root / "src").glob("**/*.rs")):
        for name, line in scan_file(path.read_text(encoding="utf-8")):
            names.setdefault(name, []).append((path, line))
    return names


def anchor(heading):
    return re.sub(r"[^a-z0-9_ -]", "", heading.strip().lower()).replace(" ", "-")


def sections(path):
    """Returns {anchor: text of the section} of a method file."""
    found, current, buf = {}, None, []
    for line in path.read_text(encoding="utf-8").split("\n"):
        m = re.match(r"(#+)\s+(.*)", line)
        if m:
            if current:
                found[current] = "\n".join(buf)
            current, buf = anchor(m.group(2)), []
        else:
            buf.append(line)
    if current:
        found[current] = "\n".join(buf)
    return found


def load(root):
    bib = root / "docs" / "bibliography"
    def toml(name):
        p = bib / name
        return tomllib.loads(p.read_text(encoding="utf-8")) if p.exists() else {}
    def lines(path):
        if not path.exists():
            return {}
        rows = {}
        for line in path.read_text(encoding="utf-8").split("\n"):
            if line.strip() and not line.startswith("#"):
                name, _, reason = line.partition("\t")
                rows[name.strip()] = reason.strip()
        return rows
    return (toml("works.toml"), toml("functions.toml"), lines(root / "docs" / "missing-citations.txt"),
            lines(bib / "first-gaps.txt"))


def lookup(entries, name):
    if name in entries:
        return entries[name]
    return entries.get(name.split("::")[0] + "::*") if "::" in name else None


def method_text(root, entry, cache):
    method = entry.get("method")
    if not method or "#" not in method:
        return None
    file, _, head = method.partition("#")
    path = root / file
    if not path.exists():
        return None
    if file not in cache:
        cache[file] = sections(path)
    return cache[file].get(head)


def complete(root, name, entries, cache, seen=()):
    entry = lookup(entries, name)
    if entry is None or name in seen:
        return False
    kind = entry.get("kind")
    if kind == "same-as":
        return complete(root, entry.get("of", ""), entries, cache, seen + (name,))
    text = method_text(root, entry, cache)
    if text is None:
        return False
    if kind in ("derived", "definition"):
        return ("Derivation:" if kind == "derived" else "Definition:") in text
    return any(r.get("read") in ("direct", "via") and r.get("locator", "missing") not in ("", "missing")
               for r in entry.get("refs", []))


def check_works(works):
    errs = []
    for key, w in works.items():
        if w.get("kind") not in WORK_KINDS:
            errs.append(f"work {key}: kind must be one of {sorted(WORK_KINDS)}")
        for field in ("authors", "title", "year", "checked"):
            if field not in w:
                errs.append(f"work {key}: write the field {field}")
    return errs


def check_ref(name, r, works):
    errs = []
    if r.get("work") not in works:
        errs.append(f"{name}: ref names the work {r.get('work')}; add it to works.toml")
    if r.get("read") not in READS or r.get("role") not in ROLES:
        errs.append(f"{name}: ref needs read in {sorted(READS)} and role in {sorted(ROLES)}")
    if r.get("read") == "via" and r.get("via") not in works:
        errs.append(f"{name}: a via ref needs `via` = the key of the work that was read")
    if r.get("read") in ("direct", "via") and r.get("locator", "missing") in ("", "missing"):
        errs.append(f"{name}: a {r.get('read')} ref needs a locator; write it or set read none")
    if r.get("read") == "none" and r.get("locator") != "missing":
        errs.append(f"{name}: a ref with read none has locator \"missing\"")
    return errs


def check_entries(root, works, entries, names, cache):
    errs = []
    for name, e in entries.items():
        if name not in names and not (name.endswith("::*") and any(n.startswith(name[:-1]) for n in names)):
            errs.append(f"{name}: not a public function in src/; remove the entry")
        if e.get("kind") not in FN_KINDS:
            errs.append(f"{name}: kind must be one of {sorted(FN_KINDS)}")
            continue
        if e["kind"] == "same-as":
            if e.get("of") not in names:
                errs.append(f"{name}: write `of` = a public function of src/")
            continue
        method = e.get("method", "")
        if method_text(root, e, cache) is None:
            errs.append(f"{name}: write a section for `{method or 'method'}` in docs/methods/<module>.md")
        for r in e.get("refs", []):
            errs += check_ref(name, r, works)
    return errs


def check_gaps(root, entries, gaps, first, names, cache):
    errs = []
    for name in sorted(names):
        done = complete(root, name, entries, cache)
        if lookup(entries, name) is None and name not in gaps:
            errs.append(f"{name}: add an entry to functions.toml and a method section, or add `{name}<TAB>reason` to docs/missing-citations.txt")
        elif done and name in gaps:
            errs.append(f"{name}: is complete; remove it from docs/missing-citations.txt")
        elif not done and name not in gaps:
            errs.append(f"{name}: is not complete; add `{name}<TAB>reason` to docs/missing-citations.txt or finish its source")
    for name in gaps:
        if name not in first:
            errs.append(f"{name}: a gap that is not in docs/bibliography/first-gaps.txt; the list only gets shorter, so write the source")
        if name not in names and lookup(entries, name) is None:
            errs.append(f"{name}: in missing-citations.txt but not a public function in src/")
    for name in first:
        if name not in names:
            errs.append(f"{name}: in first-gaps.txt but not a public function in src/")
    return errs


def check(root):
    works, entries, gaps, first = load(root)
    names = scan(root)
    cache = {}
    errs = check_works(works)
    errs += check_entries(root, works, entries, names, cache)
    errs += check_gaps(root, entries, gaps, first, names, cache)
    errs += check_spec(root, works, entries)
    errs += check_files(root, works, entries, gaps, names, cache)
    return errs


def check_spec(root, works, entries):
    best = {k: 0 for k in works}
    for e in entries.values():
        for r in e.get("refs", []):
            if r.get("work") in best:
                best[r["work"]] = max(best[r["work"]], RANK.get(r.get("read"), 0))
    errs = []
    for path in sorted((root / "spec").glob("**/*.yaml")):
        text = path.read_text(encoding="utf-8")
        w = re.search(r"^work:\s*(\S+)", text, re.MULTILINE)
        if not w:
            continue
        if w.group(1) not in works:
            errs.append(f"{path.name}: work {w.group(1)} is not in works.toml")
            continue
        r = re.search(r"^read:\s*(\w+)", text, re.MULTILINE)
        if r and RANK.get(r.group(1), 0) > best[w.group(1)]:
            errs.append(f"{path.name}: read {r.group(1)} is more than the register says for {w.group(1)}")
    return errs


def surname_list(authors):
    s = [a.split(",")[0] for a in authors]
    return s[0] if len(s) == 1 else f"{s[0]} and {s[1]}" if len(s) == 2 else f"{s[0]} et al."


def ref_line(works, r):
    w = works.get(r.get("work"), {})
    where = str(r.get("locator")) if r.get("locator") != "missing" else "locator missing"
    return (f"{surname_list(w.get('authors', ['?']))} ({w.get('year', '?')}), {w.get('title', '?')}, {where}. "
            f"Read: {r.get('read')}. Role: {r.get('role')}.")


def block(name, entry, works, done):
    out = ["/// # References", "///"]
    if entry["kind"] == "same-as":
        out.append(f"/// Same method and sources as `{entry['of']}`.")
    else:
        out += [f"/// - {ref_line(works, r)}" for r in entry.get("refs", [])]
        if entry.get("method"):
            out += ["///"] * bool(entry.get("refs")) + [f"/// Method: `{entry['method']}`."]
        if not done:
            out += ["///", "/// The sources are not complete yet; see docs/missing-citations.txt."]
    return [BEGIN] + out + [END]


def render_file(text, entries, works, done_of):
    text = re.sub(r"(?:[ ]*///\n)?[ ]*/// <!-- bib:begin -->.*?/// <!-- bib:end -->\n", "", text, flags=re.DOTALL)
    lines = text.split("\n")
    todo = [(i, n) for n, i in scan_file(text) if i is not None and lookup(entries, n) is not None]
    for i, name in sorted(todo, reverse=True):
        j = i - 1
        while j >= 0 and lines[j].strip().startswith("#["):
            j -= 1
        if j < 0 or not lines[j].strip().startswith("///"):
            continue
        pad = lines[i][: len(lines[i]) - len(lines[i].lstrip())]
        lines[j + 1:j + 1] = [pad + x for x in ["///"] + block(name, lookup(entries, name), works, done_of(name))]
    return "\n".join(lines)


def fmt_bib(key, w):
    kind = {"paper": "article", "book": "book", "standard": "techreport", "report": "techreport"}.get(w["kind"], "misc")
    rows = [("author", " and ".join(w["authors"])), ("title", w["title"]), ("year", str(w["year"])),
            ("journal" if kind == "article" else "howpublished" if kind == "misc" else "series", w.get("container")),
            ("volume", w.get("volume")), ("number", w.get("issue")), ("pages", w.get("pages")),
            ("publisher", w.get("publisher")), ("edition", w.get("edition")), ("doi", w.get("doi")), ("url", w.get("url"))]
    body = ",\n".join(f"  {k} = {{{v}}}" for k, v in rows if v)
    return f"@{kind}{{{key},\n{body}\n}}\n"


def users(entries):
    used = {}
    for name, e in entries.items():
        for r in e.get("refs", []):
            used.setdefault(r.get("work"), []).append(name)
    return used


def expected(root, works, entries, gaps, names, cache):
    done = lambda n: complete(root, n, entries, cache)
    out = {}
    out["docs/bibliography/works.bib"] = "\n".join(fmt_bib(k, works[k]) for k in sorted(works))
    used = users(entries)
    page = ["# Bibliography", "",
            "Each work that the functions cite, the functions that use it, and whether the author read it.", ""]
    for k in sorted(works):
        w = works[k]
        states = [r.get("read") for n in used.get(k, []) for r in entries[n].get("refs", []) if r.get("work") == k]
        state = max(states, key=lambda x: RANK.get(x, 0)) if states else "none"
        page += [f"## {k}", "", f"{', '.join(w['authors'])} ({w['year']}), {w['title']}."
                 + (f" {w['url']}" if w.get("url") else ""), "",
                 f"- Read state: {PLAIN[state]}.", f"- Checked: {w['checked']}.",
                 "- Used by: " + (", ".join(f"`{n}`" for n in sorted(set(used.get(k, [])))) or "no function") + ".", ""]
    out["docs/pages/bibliography.md"] = "\n".join(page)
    total = len(names)
    ok = sum(1 for n in names if done(n))
    out["README"] = (f"Sources: {ok} of {total} public functions have a complete source or derivation; the others are listed in "
                     "[docs/missing-citations.txt](docs/missing-citations.txt). See the [bibliography](docs/pages/bibliography.md).")
    lines = []
    for n in sorted(entries):
        e = entries[n]
        if e["kind"] == "same-as":
            lines.append(f"- `{n}`: same as `{e['of']}`.")
        else:
            refs = "; ".join(f"{surname_list(works.get(r.get('work'), {}).get('authors', ['?']))} {works.get(r.get('work'), {}).get('year', '')}, {r.get('locator')}"
                             for r in e.get("refs", [])) or "no work"
            m = e.get("method", "").replace("docs/", "../", 1)
            lines.append(f"- `{n}` ({e['kind']}): {refs}; [method]({m})" + ("" if done(n) else "; not complete") + ".")
    out["PAGE"] = "## Sources\n\n" + "\n".join(lines)
    return out


def replace_marked(text, begin, end, new):
    if begin not in text or end not in text:
        return None
    a, b = text.index(begin), text.index(end)
    return text[:a] + begin + "\n" + new + "\n" + text[b:]


def files(root, works, entries, gaps, names, cache):
    """Returns {path: new text} for each generated file."""
    exp = expected(root, works, entries, gaps, names, cache)
    done = lambda n: complete(root, n, entries, cache)
    result = {"docs/bibliography/works.bib": exp["docs/bibliography/works.bib"],
              "docs/pages/bibliography.md": exp["docs/pages/bibliography.md"]}
    for path in sorted((root / "src").glob("**/*.rs")):
        old = path.read_text(encoding="utf-8")
        new = render_file(old, entries, works, done)
        if new != old:
            result[str(path.relative_to(root))] = new
    for rel, key, b, e in (("README.md", "README", README_BEGIN, README_END), ("docs/pages/functions.md", "PAGE", PAGE_BEGIN, PAGE_END)):
        p = root / rel
        if p.exists():
            old = p.read_text(encoding="utf-8")
            new = replace_marked(old, b, e, exp[key])
            if new is None:
                new = old.rstrip("\n") + f"\n\n{b}\n{exp[key]}\n{e}\n" if rel.endswith("functions.md") else old
            if new != old:
                result[rel] = new
    return result


def check_files(root, works, entries, gaps, names, cache):
    errs = []
    for rel, new in files(root, works, entries, gaps, names, cache).items():
        p = root / rel
        if not p.exists() or p.read_text(encoding="utf-8") != new:
            errs.append(f"{rel}: differs from what `python3 -I tools/bibliography.py --write` gives; run it")
    readme = root / "README.md"
    if readme.exists() and README_BEGIN not in readme.read_text(encoding="utf-8"):
        errs.append(f"README.md: add the lines {README_BEGIN} and {README_END} where the sources line goes")
    return errs


def print_gaps(root):
    _, entries, _, _ = load(root)
    cache = {}
    for n in sorted(scan(root)):
        if not complete(root, n, entries, cache):
            e = lookup(entries, n) or {}
            if e.get("kind") == "same-as":
                e = lookup(entries, e.get("of")) or {}
            print(f"{n}\t{e.get('note') or 'next part'}")


def write_all(root):
    works, entries, gaps, _ = load(root)
    names, cache = scan(root), {}
    for rel, text in files(root, works, entries, gaps, names, cache).items():
        (root / rel).parent.mkdir(parents=True, exist_ok=True)
        (root / rel).write_text(text, encoding="utf-8")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--gaps", action="store_true", help="print the expected missing-citations.txt")
    ap.add_argument("--list", action="store_true", help="print the names of all public functions")
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    a = ap.parse_args()
    root = Path(a.root)
    if a.list:
        print("\n".join(sorted(scan(root))))
    elif a.gaps:
        print_gaps(root)
    elif a.write:
        write_all(root)
    elif a.check:
        errs = check(root)
        for e in errs:
            print(f"bibliography: {e}", file=sys.stderr)
        if errs:
            sys.exit(1)
        print("bibliography: ok")
    else:
        ap.error("use --check or --write")


if __name__ == "__main__":
    main()
