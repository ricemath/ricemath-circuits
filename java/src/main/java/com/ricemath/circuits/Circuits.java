package com.ricemath.circuits;

/**
 * All functions of the library, one static method for each function of the C library.
 * Written by java/gen/gen_java.py from the header of the C library. Do not edit by hand.
 *
 * <p>Each method may be called from several threads at the same time.
 */
public final class Circuits {
    private Circuits() { }

    /**
     * Calls {@code adc_code} of the C library.
     * Units: V, V, none to code.
     * Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.
     *
     * @param vIn the input vIn
     * @param vRef the input vRef
     * @param bits the input bits
     * @return the result (an unsigned number for the exact forms)
     * @throws CircuitsException when the library rejects an input
     */
    public static long adcCode(double vIn, double vRef, long bits) {
        Object[] outs = Native.call("adc_code", "d:vIn d:vRef u:bits", "u", new Object[] {vIn, vRef, bits});
        return (Long) outs[0];
    }

    /**
     * Calls {@code adc_voltage} of the C library.
     * Units: code, V, none to V.
     * Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
     *
     * @param code the input code
     * @param vRef the input vRef
     * @param bits the input bits
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double adcVoltage(long code, double vRef, long bits) {
        Object[] outs = Native.call("adc_voltage", "u:code d:vRef u:bits", "d", new Object[] {code, vRef, bits});
        return (Double) outs[0];
    }

    /**
     * Like {@link #adcVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: code, V, none to V.
     * Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
     *
     * @param code the input code
     * @param bits the input bits
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated adcVoltagePropagate(long code, long bits, double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("adc_voltage_propagate", "u:code u:bits G:1", "U F1", new Object[] {code, bits, values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #adcVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: code, V, none to V.
     * Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
     *
     * @param code the input code
     * @param vRef the input vRef
     * @param bits the input bits
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain adcVoltageU(long code, Measured vRef, long bits) {
        Object[] outs = Native.call("adc_voltage_u", "u:code m:vRef u:bits", "U", new Object[] {code, vRef, bits});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code amplitude_ratio_from_db} of the C library.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param db the input db
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double amplitudeRatioFromDb(double db) {
        Object[] outs = Native.call("amplitude_ratio_from_db", "d:db", "d", new Object[] {db});
        return (Double) outs[0];
    }

    /**
     * Like {@link #amplitudeRatioFromDb}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated amplitudeRatioFromDbPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("amplitude_ratio_from_db_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #amplitudeRatioFromDb}, but each input is a {@link Measured} number and the result has a spread.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param db the input db
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain amplitudeRatioFromDbU(Measured db) {
        Object[] outs = Native.call("amplitude_ratio_from_db_u", "m:db", "U", new Object[] {db});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code awg_area_mm2} of the C library.
     * Units: mm^2.
     * Valid input: gauge from -3 (4/0) to 60.
     *
     * @param gauge the input gauge
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double awgAreaMm2(int gauge) {
        Object[] outs = Native.call("awg_area_mm2", "i:gauge", "d", new Object[] {gauge});
        return (Double) outs[0];
    }

    /**
     * Calls {@code awg_diameter_mm} of the C library.
     * Units: mm.
     * Valid input: gauge from -3 (4/0) to 60.
     *
     * @param gauge the input gauge
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double awgDiameterMm(int gauge) {
        Object[] outs = Native.call("awg_diameter_mm", "i:gauge", "d", new Object[] {gauge});
        return (Double) outs[0];
    }

    /**
     * Calls {@code awg_from_diameter_mm} of the C library.
     * Units: mm in, gauge number out.
     * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
     *
     * @param diameterMm the input diameterMm
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double awgFromDiameterMm(double diameterMm) {
        Object[] outs = Native.call("awg_from_diameter_mm", "d:diameterMm", "d", new Object[] {diameterMm});
        return (Double) outs[0];
    }

    /**
     * Like {@link #awgFromDiameterMm}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: mm in, gauge number out.
     * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated awgFromDiameterMmPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("awg_from_diameter_mm_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #awgFromDiameterMm}, but each input is a {@link Measured} number and the result has a spread.
     * Units: mm in, gauge number out.
     * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
     *
     * @param diameterMm the input diameterMm
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain awgFromDiameterMmU(Measured diameterMm) {
        Object[] outs = Native.call("awg_from_diameter_mm_u", "m:diameterMm", "U", new Object[] {diameterMm});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code bandwidth_hz} of the C library.
     * Units: Hz, number to Hz.
     * Valid input: both finite and above 0.
     *
     * @param centerHz the input centerHz
     * @param q the input q
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double bandwidthHz(double centerHz, double q) {
        Object[] outs = Native.call("bandwidth_hz", "d:centerHz d:q", "d", new Object[] {centerHz, q});
        return (Double) outs[0];
    }

    /**
     * Like {@link #bandwidthHz}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, number to Hz.
     * Valid input: both finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated bandwidthHzPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("bandwidth_hz_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #bandwidthHz}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, number to Hz.
     * Valid input: both finite and above 0.
     *
     * @param centerHz the input centerHz
     * @param q the input q
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain bandwidthHzU(Measured centerHz, Measured q) {
        Object[] outs = Native.call("bandwidth_hz_u", "m:centerHz m:q", "U", new Object[] {centerHz, q});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code battery_life_h} of the C library.
     * Units: Ah, A to h.
     * Valid input: both above 0.
     *
     * @param capacityAh the input capacityAh
     * @param currentA the input currentA
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double batteryLifeH(double capacityAh, double currentA) {
        Object[] outs = Native.call("battery_life_h", "d:capacityAh d:currentA", "d", new Object[] {capacityAh, currentA});
        return (Double) outs[0];
    }

    /**
     * Like {@link #batteryLifeH}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Ah, A to h.
     * Valid input: both above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated batteryLifeHPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("battery_life_h_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #batteryLifeH}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Ah, A to h.
     * Valid input: both above 0.
     *
     * @param capacityAh the input capacityAh
     * @param currentA the input currentA
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain batteryLifeHU(Measured capacityAh, Measured currentA) {
        Object[] outs = Native.call("battery_life_h_u", "m:capacityAh m:currentA", "U", new Object[] {capacityAh, currentA});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code capacitor_energy_j} of the C library.
     * Units: F, V to J.
     * Valid input: capacitance finite and not negative; voltage finite.
     *
     * @param capacitanceF the input capacitanceF
     * @param voltage the input voltage
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double capacitorEnergyJ(double capacitanceF, double voltage) {
        Object[] outs = Native.call("capacitor_energy_j", "d:capacitanceF d:voltage", "d", new Object[] {capacitanceF, voltage});
        return (Double) outs[0];
    }

    /**
     * Like {@link #capacitorEnergyJ}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: F, V to J.
     * Valid input: capacitance finite and not negative; voltage finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated capacitorEnergyJPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("capacitor_energy_j_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #capacitorEnergyJ}, but each input is a {@link Measured} number and the result has a spread.
     * Units: F, V to J.
     * Valid input: capacitance finite and not negative; voltage finite.
     *
     * @param capacitanceF the input capacitanceF
     * @param voltage the input voltage
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain capacitorEnergyJU(Measured capacitanceF, Measured voltage) {
        Object[] outs = Native.call("capacitor_energy_j_u", "m:capacitanceF m:voltage", "U", new Object[] {capacitanceF, voltage});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code capacitor_from_mark} of the C library.
     * Units: picofarad.
     * Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.
     *
     * @param text the input text
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double capacitorFromMark(String text) {
        Object[] outs = Native.call("capacitor_from_mark", "T:text", "d", new Object[] {text});
        return (Double) outs[0];
    }

    /**
     * Calls {@code capacitors_parallel} of the C library.
     * Units: farad.
     * Valid input: at least one value; each finite and not negative.
     *
     * @param values the input values
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double capacitorsParallel(double[] values) {
        Object[] outs = Native.call("capacitors_parallel", "D:values", "d", new Object[] {values});
        return (Double) outs[0];
    }

    /**
     * Like {@link #capacitorsParallel}, but each input is a {@link Measured} number and the result has a spread.
     * Units: farad.
     * Valid input: at least one value; each finite and not negative.
     *
     * @param values the input values
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain capacitorsParallelU(Measured[] values) {
        Object[] outs = Native.call("capacitors_parallel_u", "M:values", "U", new Object[] {values});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code capacitors_series} of the C library.
     * Units: farad.
     * Valid input: at least one value; each finite and above 0.
     *
     * @param values the input values
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double capacitorsSeries(double[] values) {
        Object[] outs = Native.call("capacitors_series", "D:values", "d", new Object[] {values});
        return (Double) outs[0];
    }

    /**
     * Like {@link #capacitorsSeries}, but each input is a {@link Measured} number and the result has a spread.
     * Units: farad.
     * Valid input: at least one value; each finite and above 0.
     *
     * @param values the input values
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain capacitorsSeriesU(Measured[] values) {
        Object[] outs = Native.call("capacitors_series_u", "M:values", "U", new Object[] {values});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code current_divider} of the C library.
     * Units: A, ohm, ohm to A.
     * Valid input: i_in finite; resistances finite, not negative, not both 0.
     *
     * @param iIn the input iIn
     * @param rBranch the input rBranch
     * @param rOther the input rOther
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double currentDivider(double iIn, double rBranch, double rOther) {
        Object[] outs = Native.call("current_divider", "d:iIn d:rBranch d:rOther", "d", new Object[] {iIn, rBranch, rOther});
        return (Double) outs[0];
    }

    /**
     * Like {@link #currentDivider}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: A, ohm, ohm to A.
     * Valid input: i_in finite; resistances finite, not negative, not both 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated currentDividerPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("current_divider_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #currentDivider}, but each input is a {@link Measured} number and the result has a spread.
     * Units: A, ohm, ohm to A.
     * Valid input: i_in finite; resistances finite, not negative, not both 0.
     *
     * @param iIn the input iIn
     * @param rBranch the input rBranch
     * @param rOther the input rOther
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain currentDividerU(Measured iIn, Measured rBranch, Measured rOther) {
        Object[] outs = Native.call("current_divider_u", "m:iIn m:rBranch m:rOther", "U", new Object[] {iIn, rBranch, rOther});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code db_from_amplitude_ratio} of the C library.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param ratio the input ratio
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double dbFromAmplitudeRatio(double ratio) {
        Object[] outs = Native.call("db_from_amplitude_ratio", "d:ratio", "d", new Object[] {ratio});
        return (Double) outs[0];
    }

    /**
     * Like {@link #dbFromAmplitudeRatio}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated dbFromAmplitudeRatioPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("db_from_amplitude_ratio_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #dbFromAmplitudeRatio}, but each input is a {@link Measured} number and the result has a spread.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param ratio the input ratio
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain dbFromAmplitudeRatioU(Measured ratio) {
        Object[] outs = Native.call("db_from_amplitude_ratio_u", "m:ratio", "U", new Object[] {ratio});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code db_from_power_ratio} of the C library.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param ratio the input ratio
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double dbFromPowerRatio(double ratio) {
        Object[] outs = Native.call("db_from_power_ratio", "d:ratio", "d", new Object[] {ratio});
        return (Double) outs[0];
    }

    /**
     * Like {@link #dbFromPowerRatio}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated dbFromPowerRatioPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("db_from_power_ratio_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #dbFromPowerRatio}, but each input is a {@link Measured} number and the result has a spread.
     * Units: none to dB.
     * Valid input: ratio above 0.
     *
     * @param ratio the input ratio
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain dbFromPowerRatioU(Measured ratio) {
        Object[] outs = Native.call("db_from_power_ratio_u", "m:ratio", "U", new Object[] {ratio});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code dbm_from_watt} of the C library.
     * Units: W to dBm.
     * Valid input: watt above 0.
     *
     * @param watt the input watt
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double dbmFromWatt(double watt) {
        Object[] outs = Native.call("dbm_from_watt", "d:watt", "d", new Object[] {watt});
        return (Double) outs[0];
    }

    /**
     * Like {@link #dbmFromWatt}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: W to dBm.
     * Valid input: watt above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated dbmFromWattPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("dbm_from_watt_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #dbmFromWatt}, but each input is a {@link Measured} number and the result has a spread.
     * Units: W to dBm.
     * Valid input: watt above 0.
     *
     * @param watt the input watt
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain dbmFromWattU(Measured watt) {
        Object[] outs = Native.call("dbm_from_watt_u", "m:watt", "U", new Object[] {watt});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code delta_to_wye} of the C library.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param rAb the input rAb
     * @param rBc the input rBc
     * @param rCa the input rCa
     * @return the numbers
     * @throws CircuitsException when the library rejects an input
     */
    public static double[] deltaToWye(double rAb, double rBc, double rCa) {
        Object[] outs = Native.call("delta_to_wye", "d:rAb d:rBc d:rCa", "F3", new Object[] {rAb, rBc, rCa});
        return (double[]) outs[0];
    }

    /**
     * Like {@link #deltaToWye}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the results and their Jacobian
     * @throws CircuitsException when the library rejects an input
     */
    public static PropagatedSet deltaToWyePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("delta_to_wye_propagate", "G:3", "V3 F9", new Object[] {values, stdDevs, correlation});
        return new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #deltaToWye}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param rAb the input rAb
     * @param rBc the input rBc
     * @param rCa the input rCa
     * @return the results with their spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain[] deltaToWyeU(Measured rAb, Measured rBc, Measured rCa) {
        Object[] outs = Native.call("delta_to_wye_u", "m:rAb m:rBc m:rCa", "V3", new Object[] {rAb, rBc, rCa});
        return (Uncertain[]) outs[0];
    }

    /**
     * Calls {@code divider_best_pair} of the C library.
     * Units: ohm.
     * Valid input: ratio above 0 and below 1; 0 &lt; total_min &lt;= total_max &lt;= 1e15.
     *
     * @param ratio the input ratio
     * @param series the input series
     * @param totalMin the input totalMin
     * @param totalMax the input totalMax
     * @return the two parts
     * @throws CircuitsException when the library rejects an input
     */
    public static PartPair dividerBestPair(double ratio, ESeries series, double totalMin, double totalMax) {
        Object[] outs = Native.call("divider_best_pair", "d:ratio s:series d:totalMin d:totalMax", "d d", new Object[] {ratio, series, totalMin, totalMax});
        return new PartPair((double) outs[0], (double) outs[1]);
    }

    /**
     * Calls {@code divider_from_e_series} of the C library.
     * Units: V, V, series, ohm, ohm to ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source).
     * Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 &lt; total_min &lt;= total_max &lt;= 1e15.
     *
     * @param vIn the input vIn
     * @param vOut the input vOut
     * @param series the input series
     * @param totalMin the input totalMin
     * @param totalMax the input totalMax
     * @return the two resistors, the real output, the error, the current and the powers
     * @throws CircuitsException when the library rejects an input
     */
    public static DividerChoice dividerFromESeries(double vIn, double vOut, ESeries series, double totalMin, double totalMax) {
        Object[] outs = Native.call("divider_from_e_series", "d:vIn d:vOut s:series d:totalMin d:totalMax", "Q", new Object[] {vIn, vOut, series, totalMin, totalMax});
        return (DividerChoice) outs[0];
    }

    /**
     * Calls {@code e_series_above} of the C library.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double eSeriesAbove(double value, ESeries series) {
        Object[] outs = Native.call("e_series_above", "d:value s:series", "d", new Object[] {value, series});
        return (Double) outs[0];
    }

    /**
     * Like {@link #eSeriesAbove}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @param series the input series
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated eSeriesAbovePropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series) {
        Object[] outs = Native.call("e_series_above_propagate", "G:1 s:series", "U F1", new Object[] {values, stdDevs, correlation, series});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #eSeriesAbove}, but each input is a {@link Measured} number and the result has a spread.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain eSeriesAboveU(Measured value, ESeries series) {
        Object[] outs = Native.call("e_series_above_u", "m:value s:series", "U", new Object[] {value, series});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code e_series_below} of the C library.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double eSeriesBelow(double value, ESeries series) {
        Object[] outs = Native.call("e_series_below", "d:value s:series", "d", new Object[] {value, series});
        return (Double) outs[0];
    }

    /**
     * Like {@link #eSeriesBelow}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @param series the input series
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated eSeriesBelowPropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series) {
        Object[] outs = Native.call("e_series_below_propagate", "G:1 s:series", "U F1", new Object[] {values, stdDevs, correlation, series});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #eSeriesBelow}, but each input is a {@link Measured} number and the result has a spread.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain eSeriesBelowU(Measured value, ESeries series) {
        Object[] outs = Native.call("e_series_below_u", "m:value s:series", "U", new Object[] {value, series});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code e_series_values} of the C library.
     * Units: mantissa times 100 (no unit).
     * Valid input: every Series.
     *
     * @param series the input series
     * @return the values of the series as integers
     * @throws CircuitsException when the library rejects an input
     */
    public static int[] eSeriesValues(ESeries series) {
        Object[] outs = Native.call("e_series_values", "s:series", "H", new Object[] {series});
        return (int[]) outs[0];
    }

    /**
     * Calls {@code identity} of the C library.
     *
     * @param value the input value
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double identity(double value) {
        Object[] outs = Native.call("identity", "d:value", "d", new Object[] {value});
        return (Double) outs[0];
    }

    /**
     * Calls {@code impedance_rlc_parallel} of the C library.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: all four above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the real part, the imaginary part, the magnitude and the phase
     * @throws CircuitsException when the library rejects an input
     */
    public static Impedance impedanceRlcParallel(double frequencyHz, double r, double inductanceH, double capacitanceF) {
        Object[] outs = Native.call("impedance_rlc_parallel", "d:frequencyHz d:r d:inductanceH d:capacitanceF", "I", new Object[] {frequencyHz, r, inductanceH, capacitanceF});
        return (Impedance) outs[0];
    }

    /**
     * Like {@link #impedanceRlcParallel}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: all four above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the results and their Jacobian
     * @throws CircuitsException when the library rejects an input
     */
    public static PropagatedSet impedanceRlcParallelPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("impedance_rlc_parallel_propagate", "G:4", "V4 F16", new Object[] {values, stdDevs, correlation});
        return new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #impedanceRlcParallel}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: all four above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the results with their spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain[] impedanceRlcParallelU(Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF) {
        Object[] outs = Native.call("impedance_rlc_parallel_u", "m:frequencyHz m:r m:inductanceH m:capacitanceF", "V4", new Object[] {frequencyHz, r, inductanceH, capacitanceF});
        return (Uncertain[]) outs[0];
    }

    /**
     * Calls {@code impedance_rlc_series} of the C library.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: frequency and capacitance above 0; r and inductance not negative.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the real part, the imaginary part, the magnitude and the phase
     * @throws CircuitsException when the library rejects an input
     */
    public static Impedance impedanceRlcSeries(double frequencyHz, double r, double inductanceH, double capacitanceF) {
        Object[] outs = Native.call("impedance_rlc_series", "d:frequencyHz d:r d:inductanceH d:capacitanceF", "I", new Object[] {frequencyHz, r, inductanceH, capacitanceF});
        return (Impedance) outs[0];
    }

    /**
     * Like {@link #impedanceRlcSeries}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: frequency and capacitance above 0; r and inductance not negative.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the results and their Jacobian
     * @throws CircuitsException when the library rejects an input
     */
    public static PropagatedSet impedanceRlcSeriesPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("impedance_rlc_series_propagate", "G:4", "V4 F16", new Object[] {values, stdDevs, correlation});
        return new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #impedanceRlcSeries}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
     * Valid input: frequency and capacitance above 0; r and inductance not negative.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the results with their spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain[] impedanceRlcSeriesU(Measured frequencyHz, Measured r, Measured inductanceH, Measured capacitanceF) {
        Object[] outs = Native.call("impedance_rlc_series_u", "m:frequencyHz m:r m:inductanceH m:capacitanceF", "V4", new Object[] {frequencyHz, r, inductanceH, capacitanceF});
        return (Uncertain[]) outs[0];
    }

    /**
     * Calls {@code inductor_energy_j} of the C library.
     * Units: H, A to J.
     * Valid input: inductance finite and not negative; current finite.
     *
     * @param inductanceH the input inductanceH
     * @param current the input current
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double inductorEnergyJ(double inductanceH, double current) {
        Object[] outs = Native.call("inductor_energy_j", "d:inductanceH d:current", "d", new Object[] {inductanceH, current});
        return (Double) outs[0];
    }

    /**
     * Like {@link #inductorEnergyJ}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: H, A to J.
     * Valid input: inductance finite and not negative; current finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated inductorEnergyJPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("inductor_energy_j_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #inductorEnergyJ}, but each input is a {@link Measured} number and the result has a spread.
     * Units: H, A to J.
     * Valid input: inductance finite and not negative; current finite.
     *
     * @param inductanceH the input inductanceH
     * @param current the input current
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain inductorEnergyJU(Measured inductanceH, Measured current) {
        Object[] outs = Native.call("inductor_energy_j_u", "m:inductanceH m:current", "U", new Object[] {inductanceH, current});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code is_e_series} of the C library.
     * Units: any unit.
     * Valid input: any f64; false outside 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return true or false
     * @throws CircuitsException when the library rejects an input
     */
    public static boolean isESeries(double value, ESeries series) {
        Object[] outs = Native.call("is_e_series", "d:value s:series", "b", new Object[] {value, series});
        return (Boolean) outs[0];
    }

    /**
     * Calls {@code lc_resonance_hz} of the C library.
     * Units: H, F to Hz.
     * Valid input: both finite and above 0.
     *
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double lcResonanceHz(double inductanceH, double capacitanceF) {
        Object[] outs = Native.call("lc_resonance_hz", "d:inductanceH d:capacitanceF", "d", new Object[] {inductanceH, capacitanceF});
        return (Double) outs[0];
    }

    /**
     * Like {@link #lcResonanceHz}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: H, F to Hz.
     * Valid input: both finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated lcResonanceHzPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("lc_resonance_hz_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #lcResonanceHz}, but each input is a {@link Measured} number and the result has a spread.
     * Units: H, F to Hz.
     * Valid input: both finite and above 0.
     *
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain lcResonanceHzU(Measured inductanceH, Measured capacitanceF) {
        Object[] outs = Native.call("lc_resonance_hz_u", "m:inductanceH m:capacitanceF", "U", new Object[] {inductanceH, capacitanceF});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code led_resistor} of the C library.
     * Units: V, V, A to ohm.
     * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
     *
     * @param vSupply the input vSupply
     * @param vForward the input vForward
     * @param currentA the input currentA
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double ledResistor(double vSupply, double vForward, double currentA) {
        Object[] outs = Native.call("led_resistor", "d:vSupply d:vForward d:currentA", "d", new Object[] {vSupply, vForward, currentA});
        return (Double) outs[0];
    }

    /**
     * Calls {@code led_resistor_from_e_series} of the C library.
     * Units: V, V, A, count, series to ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio.
     * Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply.
     *
     * @param vSupply the input vSupply
     * @param vForward the input vForward
     * @param currentA the input currentA
     * @param ledsInSeries the input ledsInSeries
     * @param series the input series
     * @return the exact and the selected resistor, the real current and the powers
     * @throws CircuitsException when the library rejects an input
     */
    public static LedResistorChoice ledResistorFromESeries(double vSupply, double vForward, double currentA, long ledsInSeries, ESeries series) {
        Object[] outs = Native.call("led_resistor_from_e_series", "d:vSupply d:vForward d:currentA u:ledsInSeries s:series", "L", new Object[] {vSupply, vForward, currentA, ledsInSeries, series});
        return (LedResistorChoice) outs[0];
    }

    /**
     * Calls {@code led_resistor_power_w} of the C library.
     * Units: V, V, A to W.
     * Valid input: as led_resistor.
     *
     * @param vSupply the input vSupply
     * @param vForward the input vForward
     * @param currentA the input currentA
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double ledResistorPowerW(double vSupply, double vForward, double currentA) {
        Object[] outs = Native.call("led_resistor_power_w", "d:vSupply d:vForward d:currentA", "d", new Object[] {vSupply, vForward, currentA});
        return (Double) outs[0];
    }

    /**
     * Like {@link #ledResistorPowerW}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, V, A to W.
     * Valid input: as led_resistor.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated ledResistorPowerWPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("led_resistor_power_w_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #ledResistorPowerW}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, V, A to W.
     * Valid input: as led_resistor.
     *
     * @param vSupply the input vSupply
     * @param vForward the input vForward
     * @param currentA the input currentA
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain ledResistorPowerWU(Measured vSupply, Measured vForward, Measured currentA) {
        Object[] outs = Native.call("led_resistor_power_w_u", "m:vSupply m:vForward m:currentA", "U", new Object[] {vSupply, vForward, currentA});
        return (Uncertain) outs[0];
    }

    /**
     * Like {@link #ledResistor}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, V, A to ohm.
     * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated ledResistorPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("led_resistor_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #ledResistor}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, V, A to ohm.
     * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
     *
     * @param vSupply the input vSupply
     * @param vForward the input vForward
     * @param currentA the input currentA
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain ledResistorU(Measured vSupply, Measured vForward, Measured currentA) {
        Object[] outs = Native.call("led_resistor_u", "m:vSupply m:vForward m:currentA", "U", new Object[] {vSupply, vForward, currentA});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code nearest_e_series} of the C library.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double nearestESeries(double value, ESeries series) {
        Object[] outs = Native.call("nearest_e_series", "d:value s:series", "d", new Object[] {value, series});
        return (Double) outs[0];
    }

    /**
     * Like {@link #nearestESeries}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @param series the input series
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated nearestESeriesPropagate(double[] values, double[] stdDevs, double[][] correlation, ESeries series) {
        Object[] outs = Native.call("nearest_e_series_propagate", "G:1 s:series", "U F1", new Object[] {values, stdDevs, correlation, series});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #nearestESeries}, but each input is a {@link Measured} number and the result has a spread.
     * Units: any unit of the part (ohm, farad, ...).
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain nearestESeriesU(Measured value, ESeries series) {
        Object[] outs = Native.call("nearest_e_series_u", "m:value s:series", "U", new Object[] {value, series});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code ohms_law_current} of the C library.
     * Units: V, ohm to A.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param voltage the input voltage
     * @param resistance the input resistance
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double ohmsLawCurrent(double voltage, double resistance) {
        Object[] outs = Native.call("ohms_law_current", "d:voltage d:resistance", "d", new Object[] {voltage, resistance});
        return (Double) outs[0];
    }

    /**
     * Like {@link #ohmsLawCurrent}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm to A.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated ohmsLawCurrentPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("ohms_law_current_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #ohmsLawCurrent}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm to A.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param voltage the input voltage
     * @param resistance the input resistance
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain ohmsLawCurrentU(Measured voltage, Measured resistance) {
        Object[] outs = Native.call("ohms_law_current_u", "m:voltage m:resistance", "U", new Object[] {voltage, resistance});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code ohms_law_resistance} of the C library.
     * Units: V, A to ohm.
     * Valid input: voltage finite; current finite and above 0.
     *
     * @param voltage the input voltage
     * @param current the input current
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double ohmsLawResistance(double voltage, double current) {
        Object[] outs = Native.call("ohms_law_resistance", "d:voltage d:current", "d", new Object[] {voltage, current});
        return (Double) outs[0];
    }

    /**
     * Like {@link #ohmsLawResistance}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, A to ohm.
     * Valid input: voltage finite; current finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated ohmsLawResistancePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("ohms_law_resistance_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #ohmsLawResistance}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, A to ohm.
     * Valid input: voltage finite; current finite and above 0.
     *
     * @param voltage the input voltage
     * @param current the input current
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain ohmsLawResistanceU(Measured voltage, Measured current) {
        Object[] outs = Native.call("ohms_law_resistance_u", "m:voltage m:current", "U", new Object[] {voltage, current});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code ohms_law_voltage} of the C library.
     * Units: A, ohm to V.
     * Valid input: current finite; resistance finite and not negative; result finite.
     *
     * @param current the input current
     * @param resistance the input resistance
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double ohmsLawVoltage(double current, double resistance) {
        Object[] outs = Native.call("ohms_law_voltage", "d:current d:resistance", "d", new Object[] {current, resistance});
        return (Double) outs[0];
    }

    /**
     * Like {@link #ohmsLawVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: A, ohm to V.
     * Valid input: current finite; resistance finite and not negative; result finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated ohmsLawVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("ohms_law_voltage_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #ohmsLawVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: A, ohm to V.
     * Valid input: current finite; resistance finite and not negative; result finite.
     *
     * @param current the input current
     * @param resistance the input resistance
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain ohmsLawVoltageU(Measured current, Measured resistance) {
        Object[] outs = Native.call("ohms_law_voltage_u", "m:current m:resistance", "U", new Object[] {current, resistance});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code opamp_bandwidth_hz} of the C library.
     * Units: Hz, none to Hz.
     * Valid input: both above 0.
     *
     * @param gainBandwidthHz the input gainBandwidthHz
     * @param noiseGain the input noiseGain
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double opampBandwidthHz(double gainBandwidthHz, double noiseGain) {
        Object[] outs = Native.call("opamp_bandwidth_hz", "d:gainBandwidthHz d:noiseGain", "d", new Object[] {gainBandwidthHz, noiseGain});
        return (Double) outs[0];
    }

    /**
     * Like {@link #opampBandwidthHz}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, none to Hz.
     * Valid input: both above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated opampBandwidthHzPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("opamp_bandwidth_hz_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #opampBandwidthHz}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, none to Hz.
     * Valid input: both above 0.
     *
     * @param gainBandwidthHz the input gainBandwidthHz
     * @param noiseGain the input noiseGain
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain opampBandwidthHzU(Measured gainBandwidthHz, Measured noiseGain) {
        Object[] outs = Native.call("opamp_bandwidth_hz_u", "m:gainBandwidthHz m:noiseGain", "U", new Object[] {gainBandwidthHz, noiseGain});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code opamp_gain_inverting} of the C library.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_in above 0.
     *
     * @param rF the input rF
     * @param rIn the input rIn
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double opampGainInverting(double rF, double rIn) {
        Object[] outs = Native.call("opamp_gain_inverting", "d:rF d:rIn", "d", new Object[] {rF, rIn});
        return (Double) outs[0];
    }

    /**
     * Like {@link #opampGainInverting}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_in above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated opampGainInvertingPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("opamp_gain_inverting_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #opampGainInverting}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_in above 0.
     *
     * @param rF the input rF
     * @param rIn the input rIn
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain opampGainInvertingU(Measured rF, Measured rIn) {
        Object[] outs = Native.call("opamp_gain_inverting_u", "m:rF m:rIn", "U", new Object[] {rF, rIn});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code opamp_gain_noninverting} of the C library.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_g above 0.
     *
     * @param rF the input rF
     * @param rG the input rG
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double opampGainNoninverting(double rF, double rG) {
        Object[] outs = Native.call("opamp_gain_noninverting", "d:rF d:rG", "d", new Object[] {rF, rG});
        return (Double) outs[0];
    }

    /**
     * Like {@link #opampGainNoninverting}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_g above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated opampGainNoninvertingPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("opamp_gain_noninverting_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #opampGainNoninverting}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, ohm to none.
     * Valid input: r_f not negative; r_g above 0.
     *
     * @param rF the input rF
     * @param rG the input rG
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain opampGainNoninvertingU(Measured rF, Measured rG) {
        Object[] outs = Native.call("opamp_gain_noninverting_u", "m:rF m:rG", "U", new Object[] {rF, rG});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code opamp_output_difference} of the C library.
     * Units: none, V, V to V.
     * Valid input: all finite; result finite.
     *
     * @param gain the input gain
     * @param vPlus the input vPlus
     * @param vMinus the input vMinus
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double opampOutputDifference(double gain, double vPlus, double vMinus) {
        Object[] outs = Native.call("opamp_output_difference", "d:gain d:vPlus d:vMinus", "d", new Object[] {gain, vPlus, vMinus});
        return (Double) outs[0];
    }

    /**
     * Like {@link #opampOutputDifference}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: none, V, V to V.
     * Valid input: all finite; result finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated opampOutputDifferencePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("opamp_output_difference_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #opampOutputDifference}, but each input is a {@link Measured} number and the result has a spread.
     * Units: none, V, V to V.
     * Valid input: all finite; result finite.
     *
     * @param gain the input gain
     * @param vPlus the input vPlus
     * @param vMinus the input vMinus
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain opampOutputDifferenceU(Measured gain, Measured vPlus, Measured vMinus) {
        Object[] outs = Native.call("opamp_output_difference_u", "m:gain m:vPlus m:vMinus", "U", new Object[] {gain, vPlus, vMinus});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code parallel} of the C library.
     * Units: ohm.
     * Valid input: at least one value; each finite and above 0.
     *
     * @param values the input values
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double parallel(double[] values) {
        Object[] outs = Native.call("parallel", "D:values", "d", new Object[] {values});
        return (Double) outs[0];
    }

    /**
     * Calls {@code parallel_exact} of the C library.
     * Units: any unit of the integers to (numerator, denominator).
     * Valid input: at least one value; each above 0; the fraction fits in u64.
     *
     * @param values the input values
     * @return the exact fraction
     * @throws CircuitsException when the library rejects an input
     */
    public static Fraction parallelExact(long[] values) {
        Object[] outs = Native.call("parallel_exact", "U:values", "l l", new Object[] {values});
        return new Fraction((long) outs[0], (long) outs[1]);
    }

    /**
     * Like {@link #parallel}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm.
     * Valid input: at least one value; each finite and above 0.
     *
     * @param values the input values
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain parallelU(Measured[] values) {
        Object[] outs = Native.call("parallel_u", "M:values", "U", new Object[] {values});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code power_from_current} of the C library.
     * Units: A, ohm to W.
     * Valid input: current finite; resistance finite and not negative.
     *
     * @param current the input current
     * @param resistance the input resistance
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double powerFromCurrent(double current, double resistance) {
        Object[] outs = Native.call("power_from_current", "d:current d:resistance", "d", new Object[] {current, resistance});
        return (Double) outs[0];
    }

    /**
     * Like {@link #powerFromCurrent}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: A, ohm to W.
     * Valid input: current finite; resistance finite and not negative.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated powerFromCurrentPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("power_from_current_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #powerFromCurrent}, but each input is a {@link Measured} number and the result has a spread.
     * Units: A, ohm to W.
     * Valid input: current finite; resistance finite and not negative.
     *
     * @param current the input current
     * @param resistance the input resistance
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain powerFromCurrentU(Measured current, Measured resistance) {
        Object[] outs = Native.call("power_from_current_u", "m:current m:resistance", "U", new Object[] {current, resistance});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code power_from_voltage} of the C library.
     * Units: V, ohm to W.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param voltage the input voltage
     * @param resistance the input resistance
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double powerFromVoltage(double voltage, double resistance) {
        Object[] outs = Native.call("power_from_voltage", "d:voltage d:resistance", "d", new Object[] {voltage, resistance});
        return (Double) outs[0];
    }

    /**
     * Like {@link #powerFromVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm to W.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated powerFromVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("power_from_voltage_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #powerFromVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm to W.
     * Valid input: voltage finite; resistance finite and above 0.
     *
     * @param voltage the input voltage
     * @param resistance the input resistance
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain powerFromVoltageU(Measured voltage, Measured resistance) {
        Object[] outs = Native.call("power_from_voltage_u", "m:voltage m:resistance", "U", new Object[] {voltage, resistance});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code power_ratio_from_db} of the C library.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param db the input db
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double powerRatioFromDb(double db) {
        Object[] outs = Native.call("power_ratio_from_db", "d:db", "d", new Object[] {db});
        return (Double) outs[0];
    }

    /**
     * Like {@link #powerRatioFromDb}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated powerRatioFromDbPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("power_ratio_from_db_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #powerRatioFromDb}, but each input is a {@link Measured} number and the result has a spread.
     * Units: dB to none.
     * Valid input: db finite; result finite.
     *
     * @param db the input db
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain powerRatioFromDbU(Measured db) {
        Object[] outs = Native.call("power_ratio_from_db_u", "m:db", "U", new Object[] {db});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code quality_factor_parallel} of the C library.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double qualityFactorParallel(double r, double inductanceH, double capacitanceF) {
        Object[] outs = Native.call("quality_factor_parallel", "d:r d:inductanceH d:capacitanceF", "d", new Object[] {r, inductanceH, capacitanceF});
        return (Double) outs[0];
    }

    /**
     * Like {@link #qualityFactorParallel}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated qualityFactorParallelPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("quality_factor_parallel_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #qualityFactorParallel}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain qualityFactorParallelU(Measured r, Measured inductanceH, Measured capacitanceF) {
        Object[] outs = Native.call("quality_factor_parallel_u", "m:r m:inductanceH m:capacitanceF", "U", new Object[] {r, inductanceH, capacitanceF});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code quality_factor_series} of the C library.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double qualityFactorSeries(double r, double inductanceH, double capacitanceF) {
        Object[] outs = Native.call("quality_factor_series", "d:r d:inductanceH d:capacitanceF", "d", new Object[] {r, inductanceH, capacitanceF});
        return (Double) outs[0];
    }

    /**
     * Like {@link #qualityFactorSeries}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated qualityFactorSeriesPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("quality_factor_series_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #qualityFactorSeries}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, H, F to number.
     * Valid input: all finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @param capacitanceF the input capacitanceF
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain qualityFactorSeriesU(Measured r, Measured inductanceH, Measured capacitanceF) {
        Object[] outs = Native.call("quality_factor_series_u", "m:r m:inductanceH m:capacitanceF", "U", new Object[] {r, inductanceH, capacitanceF});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_charge_voltage} of the C library.
     * Units: V, ohm, F, s to V.
     * Valid input: v_in finite; r and c above 0; time not negative.
     *
     * @param vIn the input vIn
     * @param r the input r
     * @param c the input c
     * @param timeS the input timeS
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcChargeVoltage(double vIn, double r, double c, double timeS) {
        Object[] outs = Native.call("rc_charge_voltage", "d:vIn d:r d:c d:timeS", "d", new Object[] {vIn, r, c, timeS});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcChargeVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm, F, s to V.
     * Valid input: v_in finite; r and c above 0; time not negative.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcChargeVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_charge_voltage_propagate", "G:4", "U F4", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcChargeVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm, F, s to V.
     * Valid input: v_in finite; r and c above 0; time not negative.
     *
     * @param vIn the input vIn
     * @param r the input r
     * @param c the input c
     * @param timeS the input timeS
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcChargeVoltageU(Measured vIn, Measured r, Measured c, Measured timeS) {
        Object[] outs = Native.call("rc_charge_voltage_u", "m:vIn m:r m:c m:timeS", "U", new Object[] {vIn, r, c, timeS});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_cutoff_hz} of the C library.
     * Units: ohm, F to Hz.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcCutoffHz(double r, double c) {
        Object[] outs = Native.call("rc_cutoff_hz", "d:r d:c", "d", new Object[] {r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcCutoffHz}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, F to Hz.
     * Valid input: r and c finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcCutoffHzPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_cutoff_hz_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcCutoffHz}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, F to Hz.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcCutoffHzU(Measured r, Measured c) {
        Object[] outs = Native.call("rc_cutoff_hz_u", "m:r m:c", "U", new Object[] {r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_discharge_voltage} of the C library.
     * Units: V, ohm, F, s to V.
     * Valid input: v_start finite; r and c above 0; time not negative.
     *
     * @param vStart the input vStart
     * @param r the input r
     * @param c the input c
     * @param timeS the input timeS
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcDischargeVoltage(double vStart, double r, double c, double timeS) {
        Object[] outs = Native.call("rc_discharge_voltage", "d:vStart d:r d:c d:timeS", "d", new Object[] {vStart, r, c, timeS});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcDischargeVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm, F, s to V.
     * Valid input: v_start finite; r and c above 0; time not negative.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcDischargeVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_discharge_voltage_propagate", "G:4", "U F4", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcDischargeVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm, F, s to V.
     * Valid input: v_start finite; r and c above 0; time not negative.
     *
     * @param vStart the input vStart
     * @param r the input r
     * @param c the input c
     * @param timeS the input timeS
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcDischargeVoltageU(Measured vStart, Measured r, Measured c, Measured timeS) {
        Object[] outs = Native.call("rc_discharge_voltage_u", "m:vStart m:r m:c m:timeS", "U", new Object[] {vStart, r, c, timeS});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_highpass_gain} of the C library.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcHighpassGain(double frequencyHz, double r, double c) {
        Object[] outs = Native.call("rc_highpass_gain", "d:frequencyHz d:r d:c", "d", new Object[] {frequencyHz, r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcHighpassGain}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcHighpassGainPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_highpass_gain_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcHighpassGain}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcHighpassGainU(Measured frequencyHz, Measured r, Measured c) {
        Object[] outs = Native.call("rc_highpass_gain_u", "m:frequencyHz m:r m:c", "U", new Object[] {frequencyHz, r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_highpass_phase_rad} of the C library.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcHighpassPhaseRad(double frequencyHz, double r, double c) {
        Object[] outs = Native.call("rc_highpass_phase_rad", "d:frequencyHz d:r d:c", "d", new Object[] {frequencyHz, r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcHighpassPhaseRad}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcHighpassPhaseRadPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_highpass_phase_rad_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcHighpassPhaseRad}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcHighpassPhaseRadU(Measured frequencyHz, Measured r, Measured c) {
        Object[] outs = Native.call("rc_highpass_phase_rad_u", "m:frequencyHz m:r m:c", "U", new Object[] {frequencyHz, r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_lowpass_gain} of the C library.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcLowpassGain(double frequencyHz, double r, double c) {
        Object[] outs = Native.call("rc_lowpass_gain", "d:frequencyHz d:r d:c", "d", new Object[] {frequencyHz, r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcLowpassGain}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcLowpassGainPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_lowpass_gain_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcLowpassGain}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, F to number.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcLowpassGainU(Measured frequencyHz, Measured r, Measured c) {
        Object[] outs = Native.call("rc_lowpass_gain_u", "m:frequencyHz m:r m:c", "U", new Object[] {frequencyHz, r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_lowpass_phase_rad} of the C library.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcLowpassPhaseRad(double frequencyHz, double r, double c) {
        Object[] outs = Native.call("rc_lowpass_phase_rad", "d:frequencyHz d:r d:c", "d", new Object[] {frequencyHz, r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcLowpassPhaseRad}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcLowpassPhaseRadPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_lowpass_phase_rad_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcLowpassPhaseRad}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, ohm, F to rad.
     * Valid input: frequency finite and not negative; r and c above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcLowpassPhaseRadU(Measured frequencyHz, Measured r, Measured c) {
        Object[] outs = Native.call("rc_lowpass_phase_rad_u", "m:frequencyHz m:r m:c", "U", new Object[] {frequencyHz, r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_pair_for_cutoff} of the C library.
     * Units: Hz, series, F, F to (ohm, F).
     * Valid input: frequency above 0; 0 &lt; c_min_f &lt;= c_max_f &lt;= 1e15.
     *
     * @param frequencyHz the input frequencyHz
     * @param series the input series
     * @param cMinF the input cMinF
     * @param cMaxF the input cMaxF
     * @return the two parts
     * @throws CircuitsException when the library rejects an input
     */
    public static PartPair rcPairForCutoff(double frequencyHz, ESeries series, double cMinF, double cMaxF) {
        Object[] outs = Native.call("rc_pair_for_cutoff", "d:frequencyHz s:series d:cMinF d:cMaxF", "d d", new Object[] {frequencyHz, series, cMinF, cMaxF});
        return new PartPair((double) outs[0], (double) outs[1]);
    }

    /**
     * Calls {@code rc_time_constant} of the C library.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcTimeConstant(double r, double c) {
        Object[] outs = Native.call("rc_time_constant", "d:r d:c", "d", new Object[] {r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcTimeConstant}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcTimeConstantPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_time_constant_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcTimeConstant}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcTimeConstantU(Measured r, Measured c) {
        Object[] outs = Native.call("rc_time_constant_u", "m:r m:c", "U", new Object[] {r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rc_time_to_voltage} of the C library.
     * Units: V, ohm, F, V to s.
     * Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
     *
     * @param vIn the input vIn
     * @param r the input r
     * @param c the input c
     * @param vTarget the input vTarget
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rcTimeToVoltage(double vIn, double r, double c, double vTarget) {
        Object[] outs = Native.call("rc_time_to_voltage", "d:vIn d:r d:c d:vTarget", "d", new Object[] {vIn, r, c, vTarget});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rcTimeToVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm, F, V to s.
     * Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rcTimeToVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rc_time_to_voltage_propagate", "G:4", "U F4", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rcTimeToVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm, F, V to s.
     * Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
     *
     * @param vIn the input vIn
     * @param r the input r
     * @param c the input c
     * @param vTarget the input vTarget
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rcTimeToVoltageU(Measured vIn, Measured r, Measured c, Measured vTarget) {
        Object[] outs = Native.call("rc_time_to_voltage_u", "m:vIn m:r m:c m:vTarget", "U", new Object[] {vIn, r, c, vTarget});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code reactance_capacitor} of the C library.
     * Units: Hz, F to ohm.
     * Valid input: frequency and capacitance finite and above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param capacitanceF the input capacitanceF
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double reactanceCapacitor(double frequencyHz, double capacitanceF) {
        Object[] outs = Native.call("reactance_capacitor", "d:frequencyHz d:capacitanceF", "d", new Object[] {frequencyHz, capacitanceF});
        return (Double) outs[0];
    }

    /**
     * Like {@link #reactanceCapacitor}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, F to ohm.
     * Valid input: frequency and capacitance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated reactanceCapacitorPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("reactance_capacitor_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #reactanceCapacitor}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, F to ohm.
     * Valid input: frequency and capacitance finite and above 0.
     *
     * @param frequencyHz the input frequencyHz
     * @param capacitanceF the input capacitanceF
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain reactanceCapacitorU(Measured frequencyHz, Measured capacitanceF) {
        Object[] outs = Native.call("reactance_capacitor_u", "m:frequencyHz m:capacitanceF", "U", new Object[] {frequencyHz, capacitanceF});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code reactance_inductor} of the C library.
     * Units: Hz, H to ohm.
     * Valid input: frequency and inductance finite and not negative.
     *
     * @param frequencyHz the input frequencyHz
     * @param inductanceH the input inductanceH
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double reactanceInductor(double frequencyHz, double inductanceH) {
        Object[] outs = Native.call("reactance_inductor", "d:frequencyHz d:inductanceH", "d", new Object[] {frequencyHz, inductanceH});
        return (Double) outs[0];
    }

    /**
     * Like {@link #reactanceInductor}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: Hz, H to ohm.
     * Valid input: frequency and inductance finite and not negative.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated reactanceInductorPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("reactance_inductor_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #reactanceInductor}, but each input is a {@link Measured} number and the result has a spread.
     * Units: Hz, H to ohm.
     * Valid input: frequency and inductance finite and not negative.
     *
     * @param frequencyHz the input frequencyHz
     * @param inductanceH the input inductanceH
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain reactanceInductorU(Measured frequencyHz, Measured inductanceH) {
        Object[] outs = Native.call("reactance_inductor_u", "m:frequencyHz m:inductanceH", "U", new Object[] {frequencyHz, inductanceH});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code resistor_best_pair} of the C library.
     * Units: ohm.
     * Valid input: value finite, from 1e-12 to 1e15.
     *
     * @param value the input value
     * @param series the input series
     * @return the kind, the parts and the value
     * @throws CircuitsException when the library rejects an input
     */
    public static ResistorPair resistorBestPair(double value, ESeries series) {
        Object[] outs = Native.call("resistor_best_pair", "d:value s:series", "P", new Object[] {value, series});
        return (ResistorPair) outs[0];
    }

    /**
     * Calls {@code resistor_color_code} of the C library.
     * Units: ohm, percent.
     * Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
     *
     * @param value the input value
     * @param tolerancePercent the input tolerancePercent
     * @param bands the input bands
     * @return the colours of the bands
     * @throws CircuitsException when the library rejects an input
     */
    public static Color[] resistorColorCode(double value, double tolerancePercent, int bands) {
        Object[] outs = Native.call("resistor_color_code", "d:value d:tolerancePercent z:bands", "Cbands", new Object[] {value, tolerancePercent, bands});
        return (Color[]) outs[0];
    }

    /**
     * Like {@link #resistorColorCode}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, percent.
     * Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @param tolerancePercent the input tolerancePercent
     * @param bands the input bands
     * @return the bands, the result and the gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static ColorCode resistorColorCodePropagate(double[] values, double[] stdDevs, double[][] correlation, double tolerancePercent, int bands) {
        Object[] outs = Native.call("resistor_color_code_propagate", "G:1 d:tolerancePercent z:bands", "Cbands U F1", new Object[] {values, stdDevs, correlation, tolerancePercent, bands});
        return new ColorCode((Color[]) outs[0], (Uncertain) outs[1], (double[]) outs[2]);
    }

    /**
     * Like {@link #resistorColorCode}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, percent.
     * Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
     *
     * @param value the input value
     * @param tolerancePercent the input tolerancePercent
     * @param bands the input bands
     * @return the bands, the result and the gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static ColorCode resistorColorCodeU(Measured value, double tolerancePercent, int bands) {
        Object[] outs = Native.call("resistor_color_code_u", "m:value d:tolerancePercent z:bands", "Cbands U", new Object[] {value, tolerancePercent, bands});
        return new ColorCode((Color[]) outs[0], (Uncertain) outs[1], new double[0]);
    }

    /**
     * Calls {@code resistor_from_colors} of the C library.
     * Units: ohm, percent, ppm per kelvin.
     * Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow.
     *
     * @param bands the input bands
     * @return the value, the tolerance and the temperature coefficient
     * @throws CircuitsException when the library rejects an input
     */
    public static ResistorColors resistorFromColors(Color[] bands) {
        Object[] outs = Native.call("resistor_from_colors", "C:bands", "R", new Object[] {bands});
        return (ResistorColors) outs[0];
    }

    /**
     * Calls {@code resistor_from_mark} of the C library.
     * Units: ohm.
     * Valid input: 3 or 4 characters, digits and at most one of R, K, M.
     *
     * @param text the input text
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double resistorFromMark(String text) {
        Object[] outs = Native.call("resistor_from_mark", "T:text", "d", new Object[] {text});
        return (Double) outs[0];
    }

    /**
     * Calls {@code rl_cutoff_hz} of the C library.
     * Units: ohm, H to Hz.
     * Valid input: r and inductance finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rlCutoffHz(double r, double inductanceH) {
        Object[] outs = Native.call("rl_cutoff_hz", "d:r d:inductanceH", "d", new Object[] {r, inductanceH});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rlCutoffHz}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, H to Hz.
     * Valid input: r and inductance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rlCutoffHzPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rl_cutoff_hz_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rlCutoffHz}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, H to Hz.
     * Valid input: r and inductance finite and above 0.
     *
     * @param r the input r
     * @param inductanceH the input inductanceH
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rlCutoffHzU(Measured r, Measured inductanceH) {
        Object[] outs = Native.call("rl_cutoff_hz_u", "m:r m:inductanceH", "U", new Object[] {r, inductanceH});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code rl_time_constant} of the C library.
     * Units: H, ohm to s.
     * Valid input: inductance and r finite and above 0.
     *
     * @param inductanceH the input inductanceH
     * @param r the input r
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double rlTimeConstant(double inductanceH, double r) {
        Object[] outs = Native.call("rl_time_constant", "d:inductanceH d:r", "d", new Object[] {inductanceH, r});
        return (Double) outs[0];
    }

    /**
     * Like {@link #rlTimeConstant}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: H, ohm to s.
     * Valid input: inductance and r finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated rlTimeConstantPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("rl_time_constant_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #rlTimeConstant}, but each input is a {@link Measured} number and the result has a spread.
     * Units: H, ohm to s.
     * Valid input: inductance and r finite and above 0.
     *
     * @param inductanceH the input inductanceH
     * @param r the input r
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain rlTimeConstantU(Measured inductanceH, Measured r) {
        Object[] outs = Native.call("rl_time_constant_u", "m:inductanceH m:r", "U", new Object[] {inductanceH, r});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code series} of the C library.
     * Units: ohm.
     * Valid input: at least one value; each finite and not negative; sum finite.
     *
     * @param values the input values
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double series(double[] values) {
        Object[] outs = Native.call("series", "D:values", "d", new Object[] {values});
        return (Double) outs[0];
    }

    /**
     * Calls {@code series_tolerance_percent} of the C library.
     * Units: percent.
     * Valid input: every Series but E3.
     *
     * @param series the input series
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double seriesTolerancePercent(ESeries series) {
        Object[] outs = Native.call("series_tolerance_percent", "s:series", "d", new Object[] {series});
        return (Double) outs[0];
    }

    /**
     * Like {@link #series}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm.
     * Valid input: at least one value; each finite and not negative; sum finite.
     *
     * @param values the input values
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain seriesU(Measured[] values) {
        Object[] outs = Native.call("series_u", "M:values", "U", new Object[] {values});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code timer_555_astable} of the C library.
     * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
     * Valid input: ra, rb and c finite and above 0.
     *
     * @param ra the input ra
     * @param rb the input rb
     * @param c the input c
     * @return the times, the period, the frequency and the duty
     * @throws CircuitsException when the library rejects an input
     */
    public static Astable555 timer555Astable(double ra, double rb, double c) {
        Object[] outs = Native.call("timer_555_astable", "d:ra d:rb d:c", "A", new Object[] {ra, rb, c});
        return (Astable555) outs[0];
    }

    /**
     * Like {@link #timer555Astable}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
     * Valid input: ra, rb and c finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the results and their Jacobian
     * @throws CircuitsException when the library rejects an input
     */
    public static PropagatedSet timer555AstablePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("timer_555_astable_propagate", "G:3", "V5 F15", new Object[] {values, stdDevs, correlation});
        return new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #timer555Astable}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
     * Valid input: ra, rb and c finite and above 0.
     *
     * @param ra the input ra
     * @param rb the input rb
     * @param c the input c
     * @return the results with their spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain[] timer555AstableU(Measured ra, Measured rb, Measured c) {
        Object[] outs = Native.call("timer_555_astable_u", "m:ra m:rb m:c", "V5", new Object[] {ra, rb, c});
        return (Uncertain[]) outs[0];
    }

    /**
     * Calls {@code timer_555_monostable} of the C library.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double timer555Monostable(double r, double c) {
        Object[] outs = Native.call("timer_555_monostable", "d:r d:c", "d", new Object[] {r, c});
        return (Double) outs[0];
    }

    /**
     * Like {@link #timer555Monostable}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated timer555MonostablePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("timer_555_monostable_propagate", "G:2", "U F2", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #timer555Monostable}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm, F to s.
     * Valid input: r and c finite and above 0.
     *
     * @param r the input r
     * @param c the input c
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain timer555MonostableU(Measured r, Measured c) {
        Object[] outs = Native.call("timer_555_monostable_u", "m:r m:c", "U", new Object[] {r, c});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code timer_555_parts} of the C library.
     * Units: Hz, none, series, F to ohm, ohm.
     * Valid input: frequency_hz and c above 0; duty above 1/2 and below 1.
     *
     * @param frequencyHz the input frequencyHz
     * @param duty the input duty
     * @param series the input series
     * @param c the input c
     * @return the two parts
     * @throws CircuitsException when the library rejects an input
     */
    public static PartPair timer555Parts(double frequencyHz, double duty, ESeries series, double c) {
        Object[] outs = Native.call("timer_555_parts", "d:frequencyHz d:duty s:series d:c", "d d", new Object[] {frequencyHz, duty, series, c});
        return new PartPair((double) outs[0], (double) outs[1]);
    }

    /**
     * Calls {@code tolerance} of the C library.
     * Units: value in any unit; percent in percent.
     * Valid input: value finite; percent finite and not negative.
     *
     * @param value the input value
     * @param percent the input percent
     * @return the value and its standard deviation
     * @throws CircuitsException when the library rejects an input
     */
    public static Measured tolerance(double value, double percent) {
        Object[] outs = Native.call("tolerance", "d:value d:percent", "m", new Object[] {value, percent});
        return (Measured) outs[0];
    }

    /**
     * Calls {@code voltage_divider} of the C library.
     * Units: V, ohm, ohm to V.
     * Valid input: v_in finite; resistances finite, not negative, not both 0.
     *
     * @param vIn the input vIn
     * @param rTop the input rTop
     * @param rBottom the input rBottom
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double voltageDivider(double vIn, double rTop, double rBottom) {
        Object[] outs = Native.call("voltage_divider", "d:vIn d:rTop d:rBottom", "d", new Object[] {vIn, rTop, rBottom});
        return (Double) outs[0];
    }

    /**
     * Calls {@code voltage_divider_loaded} of the C library.
     * Units: V, ohm, ohm, ohm to V.
     * Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
     *
     * @param vIn the input vIn
     * @param rTop the input rTop
     * @param rBottom the input rBottom
     * @param rLoad the input rLoad
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double voltageDividerLoaded(double vIn, double rTop, double rBottom, double rLoad) {
        Object[] outs = Native.call("voltage_divider_loaded", "d:vIn d:rTop d:rBottom d:rLoad", "d", new Object[] {vIn, rTop, rBottom, rLoad});
        return (Double) outs[0];
    }

    /**
     * Like {@link #voltageDividerLoaded}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm, ohm, ohm to V.
     * Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated voltageDividerLoadedPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("voltage_divider_loaded_propagate", "G:4", "U F4", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #voltageDividerLoaded}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm, ohm, ohm to V.
     * Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
     *
     * @param vIn the input vIn
     * @param rTop the input rTop
     * @param rBottom the input rBottom
     * @param rLoad the input rLoad
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain voltageDividerLoadedU(Measured vIn, Measured rTop, Measured rBottom, Measured rLoad) {
        Object[] outs = Native.call("voltage_divider_loaded_u", "m:vIn m:rTop m:rBottom m:rLoad", "U", new Object[] {vIn, rTop, rBottom, rLoad});
        return (Uncertain) outs[0];
    }

    /**
     * Like {@link #voltageDivider}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm, ohm to V.
     * Valid input: v_in finite; resistances finite, not negative, not both 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated voltageDividerPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("voltage_divider_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #voltageDivider}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm, ohm to V.
     * Valid input: v_in finite; resistances finite, not negative, not both 0.
     *
     * @param vIn the input vIn
     * @param rTop the input rTop
     * @param rBottom the input rBottom
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain voltageDividerU(Measured vIn, Measured rTop, Measured rBottom) {
        Object[] outs = Native.call("voltage_divider_u", "m:vIn m:rTop m:rBottom", "U", new Object[] {vIn, rTop, rBottom});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code watt_from_dbm} of the C library.
     * Units: dBm to W.
     * Valid input: dbm finite; result finite.
     *
     * @param dbm the input dbm
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double wattFromDbm(double dbm) {
        Object[] outs = Native.call("watt_from_dbm", "d:dbm", "d", new Object[] {dbm});
        return (Double) outs[0];
    }

    /**
     * Like {@link #wattFromDbm}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: dBm to W.
     * Valid input: dbm finite; result finite.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated wattFromDbmPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("watt_from_dbm_propagate", "G:1", "U F1", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #wattFromDbm}, but each input is a {@link Measured} number and the result has a spread.
     * Units: dBm to W.
     * Valid input: dbm finite; result finite.
     *
     * @param dbm the input dbm
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain wattFromDbmU(Measured dbm) {
        Object[] outs = Native.call("watt_from_dbm_u", "m:dbm", "U", new Object[] {dbm});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code wheatstone_unknown} of the C library.
     * Units: ohm x3 to ohm.
     * Valid input: each resistance finite and above 0.
     *
     * @param r1 the input r1
     * @param r2 the input r2
     * @param r3 the input r3
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double wheatstoneUnknown(double r1, double r2, double r3) {
        Object[] outs = Native.call("wheatstone_unknown", "d:r1 d:r2 d:r3", "d", new Object[] {r1, r2, r3});
        return (Double) outs[0];
    }

    /**
     * Like {@link #wheatstoneUnknown}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm x3 to ohm.
     * Valid input: each resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated wheatstoneUnknownPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("wheatstone_unknown_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #wheatstoneUnknown}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm x3 to ohm.
     * Valid input: each resistance finite and above 0.
     *
     * @param r1 the input r1
     * @param r2 the input r2
     * @param r3 the input r3
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain wheatstoneUnknownU(Measured r1, Measured r2, Measured r3) {
        Object[] outs = Native.call("wheatstone_unknown_u", "m:r1 m:r2 m:r3", "U", new Object[] {r1, r2, r3});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code wheatstone_voltage} of the C library.
     * Units: V, ohm x4 to V.
     * Valid input: v_in finite; each resistance finite and above 0.
     *
     * @param vIn the input vIn
     * @param r1 the input r1
     * @param r2 the input r2
     * @param r3 the input r3
     * @param r4 the input r4
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double wheatstoneVoltage(double vIn, double r1, double r2, double r3, double r4) {
        Object[] outs = Native.call("wheatstone_voltage", "d:vIn d:r1 d:r2 d:r3 d:r4", "d", new Object[] {vIn, r1, r2, r3, r4});
        return (Double) outs[0];
    }

    /**
     * Like {@link #wheatstoneVoltage}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: V, ohm x4 to V.
     * Valid input: v_in finite; each resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated wheatstoneVoltagePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("wheatstone_voltage_propagate", "G:5", "U F5", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #wheatstoneVoltage}, but each input is a {@link Measured} number and the result has a spread.
     * Units: V, ohm x4 to V.
     * Valid input: v_in finite; each resistance finite and above 0.
     *
     * @param vIn the input vIn
     * @param r1 the input r1
     * @param r2 the input r2
     * @param r3 the input r3
     * @param r4 the input r4
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain wheatstoneVoltageU(Measured vIn, Measured r1, Measured r2, Measured r3, Measured r4) {
        Object[] outs = Native.call("wheatstone_voltage_u", "m:vIn m:r1 m:r2 m:r3 m:r4", "U", new Object[] {vIn, r1, r2, r3, r4});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code wire_resistance} of the C library.
     * Units: m, m^2, ohm m to ohm.
     * Valid input: length and resistivity finite and not negative; area finite and above 0.
     *
     * @param lengthM the input lengthM
     * @param areaM2 the input areaM2
     * @param resistivityOhmM the input resistivityOhmM
     * @return the result
     * @throws CircuitsException when the library rejects an input
     */
    public static double wireResistance(double lengthM, double areaM2, double resistivityOhmM) {
        Object[] outs = Native.call("wire_resistance", "d:lengthM d:areaM2 d:resistivityOhmM", "d", new Object[] {lengthM, areaM2, resistivityOhmM});
        return (Double) outs[0];
    }

    /**
     * Like {@link #wireResistance}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: m, m^2, ohm m to ohm.
     * Valid input: length and resistivity finite and not negative; area finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the result and its gradient
     * @throws CircuitsException when the library rejects an input
     */
    public static Propagated wireResistancePropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("wire_resistance_propagate", "G:3", "U F3", new Object[] {values, stdDevs, correlation});
        return new Propagated((Uncertain) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #wireResistance}, but each input is a {@link Measured} number and the result has a spread.
     * Units: m, m^2, ohm m to ohm.
     * Valid input: length and resistivity finite and not negative; area finite and above 0.
     *
     * @param lengthM the input lengthM
     * @param areaM2 the input areaM2
     * @param resistivityOhmM the input resistivityOhmM
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain wireResistanceU(Measured lengthM, Measured areaM2, Measured resistivityOhmM) {
        Object[] outs = Native.call("wire_resistance_u", "m:lengthM m:areaM2 m:resistivityOhmM", "U", new Object[] {lengthM, areaM2, resistivityOhmM});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code wire_voltage_drop} of the C library.
     * Units: A, m (one way), mm^2, ohm m, V to ohm, V, percent, V, W.
     * Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.
     *
     * @param currentA the input currentA
     * @param lengthM the input lengthM
     * @param areaMm2 the input areaMm2
     * @param resistivityOhmM the input resistivityOhmM
     * @param vSupply the input vSupply
     * @param circuit the input circuit
     * @return the resistance, the drop, the load voltage and the loss
     * @throws CircuitsException when the library rejects an input
     */
    public static WireVoltageDrop wireVoltageDrop(double currentA, double lengthM, double areaMm2, double resistivityOhmM, double vSupply, int circuit) {
        Object[] outs = Native.call("wire_voltage_drop", "d:currentA d:lengthM d:areaMm2 d:resistivityOhmM d:vSupply i:circuit", "W", new Object[] {currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit});
        return (WireVoltageDrop) outs[0];
    }

    /**
     * Like {@link #wireVoltageDrop}, but each input is a {@link Measured} number and the result has a spread.
     * Units: A, m (one way), mm^2, ohm m, V to ohm, V, percent, V, W.
     * Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply.
     *
     * @param currentA the input currentA
     * @param lengthM the input lengthM
     * @param areaMm2 the input areaMm2
     * @param resistivityOhmM the input resistivityOhmM
     * @param vSupply the input vSupply
     * @param circuit the input circuit
     * @return the result with its spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain wireVoltageDropU(Measured currentA, Measured lengthM, Measured areaMm2, Measured resistivityOhmM, Measured vSupply, int circuit) {
        Object[] outs = Native.call("wire_voltage_drop_u", "m:currentA m:lengthM m:areaMm2 m:resistivityOhmM m:vSupply i:circuit", "U", new Object[] {currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit});
        return (Uncertain) outs[0];
    }

    /**
     * Calls {@code wye_to_delta} of the C library.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param rA the input rA
     * @param rB the input rB
     * @param rC the input rC
     * @return the numbers
     * @throws CircuitsException when the library rejects an input
     */
    public static double[] wyeToDelta(double rA, double rB, double rC) {
        Object[] outs = Native.call("wye_to_delta", "d:rA d:rB d:rC", "F3", new Object[] {rA, rB, rC});
        return (double[]) outs[0];
    }

    /**
     * Like {@link #wyeToDelta}, with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param values one number for each input
     * @param stdDevs the standard deviation of each input
     * @param correlation a square matrix with one row for each input, or null for independent inputs
     * @return the results and their Jacobian
     * @throws CircuitsException when the library rejects an input
     */
    public static PropagatedSet wyeToDeltaPropagate(double[] values, double[] stdDevs, double[][] correlation) {
        Object[] outs = Native.call("wye_to_delta_propagate", "G:3", "V3 F9", new Object[] {values, stdDevs, correlation});
        return new PropagatedSet((Uncertain[]) outs[0], (double[]) outs[1]);
    }

    /**
     * Like {@link #wyeToDelta}, but each input is a {@link Measured} number and the result has a spread.
     * Units: ohm x3 to ohm x3.
     * Valid input: each resistance finite and above 0.
     *
     * @param rA the input rA
     * @param rB the input rB
     * @param rC the input rC
     * @return the results with their spread
     * @throws CircuitsException when the library rejects an input
     */
    public static Uncertain[] wyeToDeltaU(Measured rA, Measured rB, Measured rC) {
        Object[] outs = Native.call("wye_to_delta_u", "m:rA m:rB m:rC", "V3", new Object[] {rA, rB, rC});
        return (Uncertain[]) outs[0];
    }
}
