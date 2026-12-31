step "How-to guides: run every Rust and Python example"
nice -n 10 cargo build --offline --locked -j 2 -p ricemath-circuits -p ricemath-circuits-capi
python3 -I tools/oracle/guide_examples.py --check
python3 -I tools/document_examples.py --self-test
python3 -I tools/document_examples.py
