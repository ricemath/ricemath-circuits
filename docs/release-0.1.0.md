# Release 0.1.0

A person publishes the first release. No workflow publishes without a pushed tag, and nobody runs these commands for you.

The `publish = false` line in the root `Cargo.toml` is the guard of the development branch; only the release copy on `main` removes it, and nothing else removes it.

## Blocker: a dependency that has only a path

The crate `ricemath-circuits` depends on `ricemath-core` 0.1.3. The root `Cargo.toml` takes it from `vendor/generated/num-core` through `[patch.crates-io]`. crates.io has `ricemath-core` up to 0.1.2 only. So `cargo package --offline --locked -p ricemath-circuits` stops with "failed to select a version for the requirement `ricemath-core = ^0.1.3`", and `cargo publish` fails in the same way. Publish `ricemath-core` 0.1.3 first, then remove the `[patch.crates-io]` entry. Do not tag `v0.1.0` before that.

## Before any tag

1. Check that the version is 0.1.0 in every package file (`cargo test --test release_versions`) and that `tools/gate.sh` ends with `GATE GREEN`.
2. Check that the GitHub check of the commit is green.

## Order of the registries

| Order | Registry | Tag | Command |
| --- | --- | --- | --- |
| 1 | crates.io | `v0.1.0` | `git tag v0.1.0 && git push origin v0.1.0` (the workflow `release` publishes with trusted publishing) |
| 2 | C archives (GitHub release files) | `c-v0.1.0` | `git tag c-v0.1.0 && git push origin c-v0.1.0` |
| 3 | PyPI | `py-v0.1.0` | `git tag py-v0.1.0 && git push origin py-v0.1.0` |
| 4 | npm | none (no workflow yet) | in `wasm/js/`: `npm publish --access public` |
| 5 | Go | `go/v0.1.0` | `git tag go/v0.1.0 && git push origin go/v0.1.0` |

Go needs the tag `go/v0.1.0` because the module is in the folder `go/`. The Python wheels need the C library, so publish PyPI after the C archives are good.

## Workflows that a `v*` tag starts

A tag `v0.1.0` starts each workflow whose `on:` part has the tag `v*`:

- `C archives` (`c-release.yml`, tags `v*` and `c-v*`)
- `release-ci` (`release-ci.yml`)
- `release` (`release.yml`)

The workflow `gate` (`ci.yml`) has the tag pattern `**`, so every tag starts it as well. The workflow `wheels` starts on `py-v*` only. The tag `v0.1.0` therefore also builds the C archives.

## Check after the release

- crates.io: `cargo search ricemath-circuits` shows 0.1.0; in an empty folder, `cargo add ricemath-circuits@0.1.0` then `cargo build`.
- C archives: the GitHub release has the archive of each system; unpack one and build `capi/tests/smoke.c` against it.
- PyPI: in a new virtual environment, `pip install pyrmathcircuits==0.1.0`, then `python -c "import pyrmathcircuits"`.
- npm: in an empty folder, `npm install @ricemath/circuits@0.1.0` and import it in Node.
- Go: in an empty module, `go get github.com/ricemath/ricemath-circuits/go@v0.1.0` and build a program that calls one function.

After all checks pass, remove the "after the first release" qualifiers from the README files.

## When one registry fails after another has the version

- Never delete a tag that a registry has used. Never reuse a version number: a registry keeps the version even when it is yanked.
- Find the cause in the log of the failed workflow. A registry that has not taken the version can be tried again with the same tag (run the workflow again).
- When the fix needs a change of the code, make the next version (0.1.1) in every package file and publish all registries with it. Yank the bad version on the registry that has it (`cargo yank`, `pip` yank on the PyPI page, `npm deprecate`).
