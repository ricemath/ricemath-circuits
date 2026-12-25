package com.ricemath.circuits;

/**
 * A result of a propagate form, with its gradient.
 *
 * @param result the result with its spread
 * @param gradient the derivative of the result for each input, in the order of the inputs
 */
public record Propagated(Uncertain result, double[] gradient) { }
