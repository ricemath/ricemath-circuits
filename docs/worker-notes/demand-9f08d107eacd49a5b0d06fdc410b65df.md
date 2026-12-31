Continue the existing C number forms implementation without changing its plan.
Read the repository contracts and inspect the Fortran generator failure caused by float declarations.
Add a focused regression test, repair affected binding generation, and run available focused checks.
Full gate execution is reserved for merge tests by this work packet.
Regression test added for the Fortran generator and declaration coverage; comparing the existing language deferral policy before the fix.
Reproduced KeyError: float in the new Rust regression test, then deferred only added forms with a matching plain C function; legacy ratio names remain covered.
