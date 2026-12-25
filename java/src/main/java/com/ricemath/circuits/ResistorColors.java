package com.ricemath.circuits;

import java.util.OptionalDouble;

/**
 * The value read from the colour bands of a resistor.
 *
 * @param value the value, in ohm
 * @param tolerancePercent the tolerance, in percent
 * @param tempCoeffPpm the temperature coefficient in ppm per kelvin (only with 6 bands)
 */
public record ResistorColors(double value, double tolerancePercent, OptionalDouble tempCoeffPpm) { }
