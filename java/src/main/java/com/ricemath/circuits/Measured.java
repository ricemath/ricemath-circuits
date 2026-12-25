package com.ricemath.circuits;

/**
 * A measured number: a value and its standard deviation.
 *
 * @param value the value
 * @param stdDev the standard deviation, in the unit of the value
 */
public record Measured(double value, double stdDev) { }
