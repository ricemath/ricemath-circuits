Cause: gate PATH puts a conda gcc first; cobc output includes gmp.h, which that gcc cannot find (it lives in the system multiarch include dir).
Plan: in tools/gate.sh, run cobc with the system C compiler (COB_CC) when present. No other change.
