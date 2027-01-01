step "npm: install the archive offline and load its adjacent WebAssembly file"
bash wasm/build-npm.sh
node --test wasm/js/test/package.mjs
node --test wasm/js/test/number-forms.mjs
