Implement the Go uncertainty forms named by the existing Go page, using repository Rust and C definitions.
Read the numerical specifications and existing propagation helpers before editing.
Add fixture replay and derivative checks, tighten header coverage, and update the page and changelog.
Run focused Go checks and the configured project gate; record outcomes here.
Found all 33 deferred forms; fixtures are generated tests/data TSVs, not tests/fixtures. Tightened coverage first to allow only the three intentional record omissions; ran it to expose the missing forms.
Added generated-reference tests first; they failed on the missing exported forms. Implemented fixed-input analytic gradients, independent slice forms and the five-output wire uncertainty form; now checking replays and page coverage.
All 33 forms and page entries are written; added wire oracle replay and invalid-input, covariance, exactness and warning checks. Running Go race/vet/lint and the full project gate next.
Initial full Go suite passed. Expanded replay now covers wire outputs and Jacobian plus warnings and rejected inputs; full gate passed source/page checks and Go lint reports zero issues, with cache-write warnings from the read-only home cache.
Expanded Go race tests pass (about two seconds), and go vet passes. Standalone staticcheck hit only a read-only cache error; retrying with XDG_CACHE_HOME under /tmp. Full gate continues beyond the 270-test unpacked-package replay.
Added the specification-required fixed-seed Monte Carlo check for three plain functions, including correlated divider inputs, and exact zero-boundary checks. These use generated nominal inputs and keep oracle replay tolerances unchanged.
