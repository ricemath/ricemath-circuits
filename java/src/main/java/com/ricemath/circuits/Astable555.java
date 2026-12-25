package com.ricemath.circuits;

/**
 * The result of a 555 timer in astable mode.
 *
 * @param timeHighS the time of the high output, in second
 * @param timeLowS the time of the low output, in second
 * @param periodS the period, in second
 * @param frequencyHz the frequency, in hertz
 * @param duty the duty, from 0 to 1 (the high time over the period)
 */
public record Astable555(double timeHighS, double timeLowS, double periodS, double frequencyHz, double duty) { }
