step "Lint script: self-test, then the languages other than Rust and Python"
sh tests/lint_script.sh
sh tools/lint.sh --all
