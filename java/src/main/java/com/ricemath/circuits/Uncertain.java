package com.ricemath.circuits;

/**
 * A result with its spread.
 *
 * @param value the value
 * @param stdDev the standard deviation, in the unit of the value
 * @param warning how far the input is from the range where the spread is exact
 */
public record Uncertain(double value, double stdDev, Warning warning) {
    /** A warning about the spread. */
    public enum Warning {
        /** No warning. */
        NONE,
        /** An input is near a limit of its range. */
        NEAR_LIMIT,
        /** An input is outside the range where the spread is trusted. */
        OUTSIDE_CALIBRATION
    }
}
