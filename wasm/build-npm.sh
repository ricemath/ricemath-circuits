#!/usr/bin/env bash
# Build the npm package's WebAssembly module and copy its licence notices.
set -euo pipefail
cd "$(dirname "$0")/.."
nice -n 10 cargo build --offline --locked -j 2 --release --target wasm32-unknown-unknown --manifest-path wasm/Cargo.toml "$@"
cp target/wasm32-unknown-unknown/release/ricemath_circuits_wasm.wasm wasm/js/ricemath_circuits.wasm
cp LICENSE-MIT LICENSE-APACHE NOTICE wasm/js/
echo "wasm/build-npm.sh: wrote WebAssembly and licence files in wasm/js/"
