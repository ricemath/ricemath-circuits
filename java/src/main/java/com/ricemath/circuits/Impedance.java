package com.ricemath.circuits;

/**
 * An impedance.
 *
 * @param real the real part, in ohm
 * @param imag the imaginary part, in ohm
 * @param magnitude the magnitude, in ohm
 * @param phaseRad the phase, in radian
 */
public record Impedance(double real, double imag, double magnitude, double phaseRad) { }
