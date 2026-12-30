step "Language parity: each language has the functions of the C header"
python3 -I tools/check_language_functions.py --self-test
python3 -I tools/check_language_functions.py
python3 -I tools/check_language_functions.py --exports target/debug/libricemath_circuits_capi.so
