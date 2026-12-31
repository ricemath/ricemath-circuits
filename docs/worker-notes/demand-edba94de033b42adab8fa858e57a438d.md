I will inspect the existing plain-word pages, checker and Rust acceptance tests.
The retained review points to missing repository files in package tests and a Python subprocess there.
I will preserve the task scope and repair focused evidence for the five criteria.
I will run focused tests only; the full gate belongs to merge testing.
The existing files are complete; the retained failure is caused by repository-only tests running in the crate archive. Focused test runner needs --full to avoid its Python collection path; next I will add an archive guard and direct regression coverage.
