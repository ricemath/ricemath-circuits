# Bibliography register

This folder says where the method of each public function comes from. `python3 -I tools/bibliography.py --check`
(run by tools/gate.sh) fails when the register and the code differ; `--write` makes the generated files.

- `works.toml`: one table for each work, `[brent1973]` (first author and year). Keys: `kind` (paper, book, standard,
  report, dataset, web, code), `authors`, `title`, `year`, and when they exist `container`, `volume`, `issue`, `pages`,
  `publisher`, `edition`, `doi`, `url`; `checked` = where the data were checked and the date, or "no".
- `functions.toml`: one table for each public function, `["name"]` or `["Type::method"]` (`["Type::*"]` covers the
  plain accessors of a type). Keys: `kind`, `method` = `docs/methods/<module>.md#<heading>`, `refs` = list of
  `{work, locator, read, via, role}`, `note`, and `of` for same-as.
  - `read` is `direct`, `via` (then `via` = the key of the work that was read) or `none` (then the locator is "missing").
  - `role` is formula, algorithm, constants, range or see-also.
  - `kind` is published, textbook, derived, definition, algorithm, constants or same-as (a `_u`, `_propagate`, bulk,
    `_into` or typed form of the plain function `of`; no refs).
- `docs/methods/<module>.md`: a section for each function that is not same-as. It says what the function calculates,
  the equation with symbols and units, the steps the code does, the range and errors, and the source or the
  derivation. A `derived` section holds a paragraph that starts `Derivation:`; a `definition` section one that starts
  `Definition:`.
- `docs/missing-citations.txt`: `name<TAB>reason`, one line for each function that is not complete.
  `first-gaps.txt` holds the names at the start; a name leaves it when the function is complete, and it never gets a new name.

A function is complete when it is `definition` or `derived` with its section, or has one ref with a locator and `read`
direct or via, or is same-as a complete function. Fitted coefficients cannot be derived.

`--write` makes `works.bib`, `docs/pages/bibliography.md`, the `# References` part of each rustdoc, the Sources list
at the end of `docs/pages/functions.md` and the sources line of README.md.
A new public function comes with its entry and its method section.
