package com.ricemath.circuits;

/**
 * Two standard parts, for example the top and the bottom resistor of a divider.
 *
 * @param first the first part (top resistor, R, or RA), in ohm or farad
 * @param second the second part (bottom resistor, C, or RB), in ohm or farad
 */
public record PartPair(double first, double second) { }
