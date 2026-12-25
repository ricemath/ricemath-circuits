# Changelog

## Unreleased

- Initial dependency-free crate seed, documented identity function and offline gate.
- Types `Measured`, `Uncertain`, `Error`, `tolerance`, and the E series (E3 to E192) with nearest, below, above and membership functions.
- Resistor colour codes, number marks (`resistor_from_mark`, `capacitor_from_mark`) and AWG wire gauge functions with `wire_resistance`.
- Ohm's law, series and parallel (also exact), dividers, Wheatstone bridge, delta and wye, and the best pair of standard parts, with `_u` and `_propagate` forms.
- Reactance, impedance (series and parallel RLC), RC and RL time constants, RC charge and discharge, cutoff, filter gain and phase, resonance, quality factor, bandwidth, stored energy and `rc_pair_for_cutoff`, with `_u` and `_propagate` forms.
- LED resistor, 555 timer (astable, monostable, standard parts), operational amplifier gain and bandwidth, decibel and dBm, converter code and voltage and battery life, with `_u` and `_propagate` forms.
- C interface in `capi/` (crate `ricemath-circuits-capi`, not published): `rm_circuits_<name>` exports with status codes, a generated header and `docs/c-api.md`.
- Perl package in `perl/` (`Math-RiceMath-Circuits`, FFI::Platypus over the C library): a Perl function for each C function, error objects with kind, name and reason, tests of the fixtures; see perl/README.md.
