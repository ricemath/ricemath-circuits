package com.ricemath.circuits;

/**
 * The answer of the LED resistor from an E series.
 *
 * @param exactOhm the exact resistor, in ohm
 * @param resistorOhm the selected series value, in ohm
 * @param realCurrentA the current with the selected resistor, in ampere
 * @param resistorPowerW the heat in the resistor, in watt
 * @param ledPowerW the power of all LEDs together, in watt
 * @param supplyPowerW the power from the supply, in watt
 * @param efficiency the LED power over the supply power
 */
public record LedResistorChoice(double exactOhm, double resistorOhm, double realCurrentA, double resistorPowerW,
        double ledPowerW, double supplyPowerW, double efficiency) { }
