step "Assistant descriptions: self-test and check"
PYTHONPATH=python RICEMATH_CIRCUITS_LIB="$PWD/target/debug/libricemath_circuits_capi.so" python3 -I tools/check_assistant.py pyrmathcircuits --self-test
PYTHONPATH=python RICEMATH_CIRCUITS_LIB="$PWD/target/debug/libricemath_circuits_capi.so" python3 tools/check_assistant.py pyrmathcircuits
