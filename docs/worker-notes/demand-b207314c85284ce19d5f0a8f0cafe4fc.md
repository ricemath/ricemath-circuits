Cause: gate PATH puts a conda gcc first; cobc output includes gmp.h, which that gcc cannot find (it lives in the system multiarch include dir).
Plan: in tools/gate.sh, run cobc with the system C compiler (COB_CC) when present. No other change.
Fix done and verified: conda gcc first in PATH reproduces gmp.h error; COB_CC=/usr/bin/gcc fixes it; REPLAY (43 rows ok) and API pass. Committing.
- 2026-12-25T14:49:56Z launcher: no commit for 60 s; 241 s elapsed. Files changed so far: .github/workflows/c-release.yml, .github/workflows/platform-tests.yml, .github/workflows/platform-wheels.yml, .github/workflows/release-ci.yml, .github/workflows/wheels.yml, AGENTS.md, CHANGELOG.md, Cargo.lock, Cargo.toml, README.md, ada/.gitignore, ada/README.md.
