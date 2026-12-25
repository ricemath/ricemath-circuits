package com.ricemath.circuits;

/**
 * Several results of a propagate form, with the Jacobian.
 *
 * @param result the results with their spread
 * @param jacobian the derivatives, row by row (one row for each result, one column for each input)
 */
public record PropagatedSet(Uncertain[] result, double[] jacobian) { }
