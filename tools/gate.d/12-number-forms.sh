step "Number forms: f64, f32, uncertain, ratio and integer"
python3 -I tools/gen_number_forms.py --check --complete
python3 -I tools/gen_capi.py --check
<<<<<<< HEAD
python3 -I tools/gen_wasm.py --check
python3 -I tools/oracle/gen_wasm_number_forms.py --check
=======
python3 -I tools/gen_python.py --check
>>>>>>> a0ebe282ec0a352d7e1bb51321b7815af9de2865
