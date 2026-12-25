package com.ricemath.circuits;

/**
 * The colour bands of a resistor value, with the spread of the value that the bands give.
 *
 * @param colors the bands
 * @param result the result with its spread (null for the plain form)
 * @param gradient the derivative for the one input (empty for the {@code _u} form)
 */
public record ColorCode(Color[] colors, Uncertain result, double[] gradient) { }
