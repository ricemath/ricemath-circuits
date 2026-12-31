I will inspect the existing plain-word pages, checker and Rust acceptance tests.
The retained review points to missing repository files in package tests and a Python subprocess there.
I will preserve the task scope and repair focused evidence for the five criteria.
I will run focused tests only; the full gate belongs to merge testing.
The existing files are complete; the retained failure is caused by repository-only tests running in the crate archive. Focused test runner needs --full to avoid its Python collection path; next I will add an archive guard and direct regression coverage.
The five focused Rust tests pass, including guards for archives and broken checkouts. The plain-word checker covers 252 pages without faults. I am checking the same Rust tests in the actual unpacked crate next.
The actual unpacked crate now passes all five focused tests without docs or tools. Its generated manifest needed a local workspace boundary because this focused run keeps artifacts inside the checkout. The full gate remains reserved for merge testing.
Finished: repository and unpacked-crate focused tests each passed five tests; checker passed for 252 pages; Ruff and Rust formatting passed. The archive guard fixes the retained package-test failures. Full-gate execution is left to merge testing as instructed.
