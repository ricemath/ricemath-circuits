package com.ricemath.circuits;

/**
 * An exact fraction in lowest terms. Both parts are unsigned 64-bit numbers held in a {@code long}.
 *
 * @param numerator the numerator (read it with {@link Long#toUnsignedString(long)})
 * @param denominator the denominator (read it with {@link Long#toUnsignedString(long)})
 */
public record Fraction(long numerator, long denominator) { }
