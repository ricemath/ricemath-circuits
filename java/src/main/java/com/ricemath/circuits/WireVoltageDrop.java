package com.ricemath.circuits;

/**
 * The voltage drop of a wire.
 *
 * @param resistanceOhm the resistance of one conductor, in ohm
 * @param dropV the voltage drop, in volt
 * @param dropPercent the drop in percent of the supply voltage
 * @param loadVoltageV the voltage at the load, in volt
 * @param lossW the loss in the conductors, in watt
 */
public record WireVoltageDrop(double resistanceOhm, double dropV, double dropPercent, double loadVoltageV,
        double lossW) { }
