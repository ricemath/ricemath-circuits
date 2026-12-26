package com.ricemath.circuits;

/**
 * The answer of the voltage divider from an E series.
 *
 * @param rTop the resistor from the input to the output, in ohm
 * @param rBottom the resistor from the output to ground, in ohm
 * @param realVOut the output of the selected pair without a load, in volt
 * @param errorPercent the error of the output, in percent of the wanted output
 * @param currentA the current through both resistors, in ampere
 * @param powerTopW the heat in the top resistor, in watt
 * @param powerBottomW the heat in the bottom resistor, in watt
 * @param sourceResistanceOhm the resistance that a load sees, in ohm
 */
public record DividerChoice(double rTop, double rBottom, double realVOut, double errorPercent, double currentA,
        double powerTopW, double powerBottomW, double sourceResistanceOhm) { }
