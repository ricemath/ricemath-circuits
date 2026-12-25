package com.ricemath.circuits;

/**
 * The best one or two standard parts for a resistor value.
 *
 * @param kind how the parts are used
 * @param first the first part, in ohm
 * @param second the second part, in ohm (not used for {@link Kind#SINGLE})
 * @param value the value of the pair, in ohm
 */
public record ResistorPair(Kind kind, double first, double second, double value) {
    /** How the parts are used. */
    public enum Kind {
        /** One part. */
        SINGLE,
        /** Two parts in series. */
        SERIES,
        /** Two parts in parallel. */
        PARALLEL
    }
}
