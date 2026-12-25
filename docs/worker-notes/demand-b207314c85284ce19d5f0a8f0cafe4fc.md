Cause: gate PATH puts a conda gcc first; cobc output includes gmp.h, which that gcc cannot find (it lives in the system multiarch include dir).
Plan: in tools/gate.sh, run cobc with the system C compiler (COB_CC) when present. No other change.
Fix done and verified: conda gcc first in PATH reproduces gmp.h error; COB_CC=/usr/bin/gcc fixes it; REPLAY (43 rows ok) and API pass. Committing.
