// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
// A thin layer over com.ricemath.circuits.Circuits: no calculation and no native call here.
@file:Suppress("unused")

package com.ricemath.circuits.kotlin

import com.ricemath.circuits.*
import com.ricemath.circuits.Circuits as JavaCircuits

/**
 * Calls `adc_code` of the C library.
 * Units: V, V, none to code.
 * Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24.
 *
 * @param vIn the input vIn
 * @param vRef the input vRef
 * @param bits the input bits
 * @return the result (an unsigned number for the exact forms)
 * @throws CircuitsException when the library rejects an input
 */
fun adcCode(vIn: Double, vRef: Double, bits: Long): Long =
    JavaCircuits.adcCode(vIn, vRef, bits)

/**
 * Calls `adc_voltage` of the C library.
 * Units: code, V, none to V.
 * Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
 *
 * @param code the input code
 * @param vRef the input vRef
 * @param bits the input bits
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun adcVoltage(code: Long, vRef: Double, bits: Long): Double =
    JavaCircuits.adcVoltage(code, vRef, bits)

/**
 * Like [adcVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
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
fun adcVoltagePropagate(code: Long, bits: Long, values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.adcVoltagePropagate(code, bits, values, stdDevs, correlation)

/**
 * Like [adcVoltage], but each input is a [Measured] number and the result has a spread.
 * Units: code, V, none to V.
 * Valid input: v_ref above 0; bits 1 to 24; code below 2^bits.
 *
 * @param code the input code
 * @param vRef the input vRef
 * @param bits the input bits
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun adcVoltageU(code: Long, vRef: Measured, bits: Long): Uncertain =
    JavaCircuits.adcVoltageU(code, vRef, bits)

/**
 * Calls `amplitude_ratio_from_db` of the C library.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param db the input db
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun amplitudeRatioFromDb(db: Double): Double =
    JavaCircuits.amplitudeRatioFromDb(db)

/**
 * Like [amplitudeRatioFromDb], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun amplitudeRatioFromDbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.amplitudeRatioFromDbPropagate(values, stdDevs, correlation)

/**
 * Like [amplitudeRatioFromDb], but each input is a [Measured] number and the result has a spread.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param db the input db
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun amplitudeRatioFromDbU(db: Measured): Uncertain =
    JavaCircuits.amplitudeRatioFromDbU(db)

/**
 * Calls `awg_area_mm2` of the C library.
 * Units: mm^2.
 * Valid input: gauge from -3 (4/0) to 60.
 *
 * @param gauge the input gauge
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun awgAreaMm2(gauge: Int): Double =
    JavaCircuits.awgAreaMm2(gauge)

/**
 * Calls `awg_diameter_mm` of the C library.
 * Units: mm.
 * Valid input: gauge from -3 (4/0) to 60.
 *
 * @param gauge the input gauge
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun awgDiameterMm(gauge: Int): Double =
    JavaCircuits.awgDiameterMm(gauge)

/**
 * Calls `awg_from_diameter_mm` of the C library.
 * Units: mm in, gauge number out.
 * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
 *
 * @param diameterMm the input diameterMm
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun awgFromDiameterMm(diameterMm: Double): Double =
    JavaCircuits.awgFromDiameterMm(diameterMm)

/**
 * Like [awgFromDiameterMm], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: mm in, gauge number out.
 * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun awgFromDiameterMmPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.awgFromDiameterMmPropagate(values, stdDevs, correlation)

/**
 * Like [awgFromDiameterMm], but each input is a [Measured] number and the result has a spread.
 * Units: mm in, gauge number out.
 * Valid input: finite, from the diameter of gauge 60 to that of gauge -3.
 *
 * @param diameterMm the input diameterMm
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun awgFromDiameterMmU(diameterMm: Measured): Uncertain =
    JavaCircuits.awgFromDiameterMmU(diameterMm)

/**
 * Calls `bandwidth_hz` of the C library.
 * Units: Hz, number to Hz.
 * Valid input: both finite and above 0.
 *
 * @param centerHz the input centerHz
 * @param q the input q
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun bandwidthHz(centerHz: Double, q: Double): Double =
    JavaCircuits.bandwidthHz(centerHz, q)

/**
 * Like [bandwidthHz], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, number to Hz.
 * Valid input: both finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun bandwidthHzPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.bandwidthHzPropagate(values, stdDevs, correlation)

/**
 * Like [bandwidthHz], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, number to Hz.
 * Valid input: both finite and above 0.
 *
 * @param centerHz the input centerHz
 * @param q the input q
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun bandwidthHzU(centerHz: Measured, q: Measured): Uncertain =
    JavaCircuits.bandwidthHzU(centerHz, q)

/**
 * Calls `battery_life_h` of the C library.
 * Units: Ah, A to h.
 * Valid input: both above 0.
 *
 * @param capacityAh the input capacityAh
 * @param currentA the input currentA
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun batteryLifeH(capacityAh: Double, currentA: Double): Double =
    JavaCircuits.batteryLifeH(capacityAh, currentA)

/**
 * Like [batteryLifeH], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Ah, A to h.
 * Valid input: both above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun batteryLifeHPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.batteryLifeHPropagate(values, stdDevs, correlation)

/**
 * Like [batteryLifeH], but each input is a [Measured] number and the result has a spread.
 * Units: Ah, A to h.
 * Valid input: both above 0.
 *
 * @param capacityAh the input capacityAh
 * @param currentA the input currentA
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun batteryLifeHU(capacityAh: Measured, currentA: Measured): Uncertain =
    JavaCircuits.batteryLifeHU(capacityAh, currentA)

/**
 * Calls `capacitor_energy_j` of the C library.
 * Units: F, V to J.
 * Valid input: capacitance finite and not negative; voltage finite.
 *
 * @param capacitanceF the input capacitanceF
 * @param voltage the input voltage
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorEnergyJ(capacitanceF: Double, voltage: Double): Double =
    JavaCircuits.capacitorEnergyJ(capacitanceF, voltage)

/**
 * Like [capacitorEnergyJ], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: F, V to J.
 * Valid input: capacitance finite and not negative; voltage finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorEnergyJPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.capacitorEnergyJPropagate(values, stdDevs, correlation)

/**
 * Like [capacitorEnergyJ], but each input is a [Measured] number and the result has a spread.
 * Units: F, V to J.
 * Valid input: capacitance finite and not negative; voltage finite.
 *
 * @param capacitanceF the input capacitanceF
 * @param voltage the input voltage
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorEnergyJU(capacitanceF: Measured, voltage: Measured): Uncertain =
    JavaCircuits.capacitorEnergyJU(capacitanceF, voltage)

/**
 * Calls `capacitor_from_mark` of the C library.
 * Units: picofarad.
 * Valid input: 1 to 4 characters, digits and at most one of p, R, n, u.
 *
 * @param text the input text
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorFromMark(text: String): Double =
    JavaCircuits.capacitorFromMark(text)

/**
 * Calls `capacitors_parallel` of the C library.
 * Units: farad.
 * Valid input: at least one value; each finite and not negative.
 *
 * @param values the input values
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorsParallel(values: DoubleArray): Double =
    JavaCircuits.capacitorsParallel(values)

/**
 * Like [capacitorsParallel], but each input is a [Measured] number and the result has a spread.
 * Units: farad.
 * Valid input: at least one value; each finite and not negative.
 *
 * @param values the input values
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorsParallelU(values: Array<Measured>): Uncertain =
    JavaCircuits.capacitorsParallelU(values)

/**
 * Calls `capacitors_series` of the C library.
 * Units: farad.
 * Valid input: at least one value; each finite and above 0.
 *
 * @param values the input values
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorsSeries(values: DoubleArray): Double =
    JavaCircuits.capacitorsSeries(values)

/**
 * Like [capacitorsSeries], but each input is a [Measured] number and the result has a spread.
 * Units: farad.
 * Valid input: at least one value; each finite and above 0.
 *
 * @param values the input values
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun capacitorsSeriesU(values: Array<Measured>): Uncertain =
    JavaCircuits.capacitorsSeriesU(values)

/**
 * Calls `current_divider` of the C library.
 * Units: A, ohm, ohm to A.
 * Valid input: i_in finite; resistances finite, not negative, not both 0.
 *
 * @param iIn the input iIn
 * @param rBranch the input rBranch
 * @param rOther the input rOther
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun currentDivider(iIn: Double, rBranch: Double, rOther: Double): Double =
    JavaCircuits.currentDivider(iIn, rBranch, rOther)

/**
 * Like [currentDivider], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: A, ohm, ohm to A.
 * Valid input: i_in finite; resistances finite, not negative, not both 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun currentDividerPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.currentDividerPropagate(values, stdDevs, correlation)

/**
 * Like [currentDivider], but each input is a [Measured] number and the result has a spread.
 * Units: A, ohm, ohm to A.
 * Valid input: i_in finite; resistances finite, not negative, not both 0.
 *
 * @param iIn the input iIn
 * @param rBranch the input rBranch
 * @param rOther the input rOther
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun currentDividerU(iIn: Measured, rBranch: Measured, rOther: Measured): Uncertain =
    JavaCircuits.currentDividerU(iIn, rBranch, rOther)

/**
 * Calls `db_from_amplitude_ratio` of the C library.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param ratio the input ratio
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromAmplitudeRatio(ratio: Double): Double =
    JavaCircuits.dbFromAmplitudeRatio(ratio)

/**
 * Like [dbFromAmplitudeRatio], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromAmplitudeRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.dbFromAmplitudeRatioPropagate(values, stdDevs, correlation)

/**
 * Like [dbFromAmplitudeRatio], but each input is a [Measured] number and the result has a spread.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param ratio the input ratio
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromAmplitudeRatioU(ratio: Measured): Uncertain =
    JavaCircuits.dbFromAmplitudeRatioU(ratio)

/**
 * Calls `db_from_power_ratio` of the C library.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param ratio the input ratio
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromPowerRatio(ratio: Double): Double =
    JavaCircuits.dbFromPowerRatio(ratio)

/**
 * Like [dbFromPowerRatio], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromPowerRatioPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.dbFromPowerRatioPropagate(values, stdDevs, correlation)

/**
 * Like [dbFromPowerRatio], but each input is a [Measured] number and the result has a spread.
 * Units: none to dB.
 * Valid input: ratio above 0.
 *
 * @param ratio the input ratio
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun dbFromPowerRatioU(ratio: Measured): Uncertain =
    JavaCircuits.dbFromPowerRatioU(ratio)

/**
 * Calls `dbm_from_watt` of the C library.
 * Units: W to dBm.
 * Valid input: watt above 0.
 *
 * @param watt the input watt
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun dbmFromWatt(watt: Double): Double =
    JavaCircuits.dbmFromWatt(watt)

/**
 * Like [dbmFromWatt], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: W to dBm.
 * Valid input: watt above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun dbmFromWattPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.dbmFromWattPropagate(values, stdDevs, correlation)

/**
 * Like [dbmFromWatt], but each input is a [Measured] number and the result has a spread.
 * Units: W to dBm.
 * Valid input: watt above 0.
 *
 * @param watt the input watt
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun dbmFromWattU(watt: Measured): Uncertain =
    JavaCircuits.dbmFromWattU(watt)

/**
 * Calls `delta_to_wye` of the C library.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param rAb the input rAb
 * @param rBc the input rBc
 * @param rCa the input rCa
 * @return the numbers
 * @throws CircuitsException when the library rejects an input
 */
fun deltaToWye(rAb: Double, rBc: Double, rCa: Double): DoubleArray =
    JavaCircuits.deltaToWye(rAb, rBc, rCa)

/**
 * Like [deltaToWye], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the results and their Jacobian
 * @throws CircuitsException when the library rejects an input
 */
fun deltaToWyePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): PropagatedSet =
    JavaCircuits.deltaToWyePropagate(values, stdDevs, correlation)

/**
 * Like [deltaToWye], but each input is a [Measured] number and the result has a spread.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param rAb the input rAb
 * @param rBc the input rBc
 * @param rCa the input rCa
 * @return the results with their spread
 * @throws CircuitsException when the library rejects an input
 */
fun deltaToWyeU(rAb: Measured, rBc: Measured, rCa: Measured): Array<Uncertain> =
    JavaCircuits.deltaToWyeU(rAb, rBc, rCa)

/**
 * Calls `divider_best_pair` of the C library.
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
fun dividerBestPair(ratio: Double, series: ESeries, totalMin: Double, totalMax: Double): PartPair =
    JavaCircuits.dividerBestPair(ratio, series, totalMin, totalMax)

/**
 * Calls `divider_from_e_series` of the C library.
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
fun dividerFromESeries(vIn: Double, vOut: Double, series: ESeries, totalMin: Double, totalMax: Double): DividerChoice =
    JavaCircuits.dividerFromESeries(vIn, vOut, series, totalMin, totalMax)

/**
 * Calls `e_series_above` of the C library.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun eSeriesAbove(value: Double, series: ESeries): Double =
    JavaCircuits.eSeriesAbove(value, series)

/**
 * Like [eSeriesAbove], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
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
fun eSeriesAbovePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null, series: ESeries): Propagated =
    JavaCircuits.eSeriesAbovePropagate(values, stdDevs, correlation, series)

/**
 * Like [eSeriesAbove], but each input is a [Measured] number and the result has a spread.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun eSeriesAboveU(value: Measured, series: ESeries): Uncertain =
    JavaCircuits.eSeriesAboveU(value, series)

/**
 * Calls `e_series_below` of the C library.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun eSeriesBelow(value: Double, series: ESeries): Double =
    JavaCircuits.eSeriesBelow(value, series)

/**
 * Like [eSeriesBelow], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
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
fun eSeriesBelowPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null, series: ESeries): Propagated =
    JavaCircuits.eSeriesBelowPropagate(values, stdDevs, correlation, series)

/**
 * Like [eSeriesBelow], but each input is a [Measured] number and the result has a spread.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun eSeriesBelowU(value: Measured, series: ESeries): Uncertain =
    JavaCircuits.eSeriesBelowU(value, series)

/**
 * Calls `e_series_values` of the C library.
 * Units: mantissa times 100 (no unit).
 * Valid input: every Series.
 *
 * @param series the input series
 * @return the values of the series as integers
 * @throws CircuitsException when the library rejects an input
 */
fun eSeriesValues(series: ESeries): IntArray =
    JavaCircuits.eSeriesValues(series)

/**
 * Calls `identity` of the C library.
 *
 * @param value the input value
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun identity(value: Double): Double =
    JavaCircuits.identity(value)

/**
 * Calls `impedance_rlc_parallel` of the C library.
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
fun impedanceRlcParallel(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double): Impedance =
    JavaCircuits.impedanceRlcParallel(frequencyHz, r, inductanceH, capacitanceF)

/**
 * Like [impedanceRlcParallel], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
 * Valid input: all four above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the results and their Jacobian
 * @throws CircuitsException when the library rejects an input
 */
fun impedanceRlcParallelPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): PropagatedSet =
    JavaCircuits.impedanceRlcParallelPropagate(values, stdDevs, correlation)

/**
 * Like [impedanceRlcParallel], but each input is a [Measured] number and the result has a spread.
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
fun impedanceRlcParallelU(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured): Array<Uncertain> =
    JavaCircuits.impedanceRlcParallelU(frequencyHz, r, inductanceH, capacitanceF)

/**
 * Calls `impedance_rlc_series` of the C library.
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
fun impedanceRlcSeries(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double): Impedance =
    JavaCircuits.impedanceRlcSeries(frequencyHz, r, inductanceH, capacitanceF)

/**
 * Like [impedanceRlcSeries], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, H, F to ohm (real, imag, magnitude), rad (phase).
 * Valid input: frequency and capacitance above 0; r and inductance not negative.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the results and their Jacobian
 * @throws CircuitsException when the library rejects an input
 */
fun impedanceRlcSeriesPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): PropagatedSet =
    JavaCircuits.impedanceRlcSeriesPropagate(values, stdDevs, correlation)

/**
 * Like [impedanceRlcSeries], but each input is a [Measured] number and the result has a spread.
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
fun impedanceRlcSeriesU(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured): Array<Uncertain> =
    JavaCircuits.impedanceRlcSeriesU(frequencyHz, r, inductanceH, capacitanceF)

/**
 * Calls `inductor_energy_j` of the C library.
 * Units: H, A to J.
 * Valid input: inductance finite and not negative; current finite.
 *
 * @param inductanceH the input inductanceH
 * @param current the input current
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun inductorEnergyJ(inductanceH: Double, current: Double): Double =
    JavaCircuits.inductorEnergyJ(inductanceH, current)

/**
 * Like [inductorEnergyJ], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: H, A to J.
 * Valid input: inductance finite and not negative; current finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun inductorEnergyJPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.inductorEnergyJPropagate(values, stdDevs, correlation)

/**
 * Like [inductorEnergyJ], but each input is a [Measured] number and the result has a spread.
 * Units: H, A to J.
 * Valid input: inductance finite and not negative; current finite.
 *
 * @param inductanceH the input inductanceH
 * @param current the input current
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun inductorEnergyJU(inductanceH: Measured, current: Measured): Uncertain =
    JavaCircuits.inductorEnergyJU(inductanceH, current)

/**
 * Calls `is_e_series` of the C library.
 * Units: any unit.
 * Valid input: any f64; false outside 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return true or false
 * @throws CircuitsException when the library rejects an input
 */
fun isESeries(value: Double, series: ESeries): Boolean =
    JavaCircuits.isESeries(value, series)

/**
 * Calls `lc_resonance_hz` of the C library.
 * Units: H, F to Hz.
 * Valid input: both finite and above 0.
 *
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun lcResonanceHz(inductanceH: Double, capacitanceF: Double): Double =
    JavaCircuits.lcResonanceHz(inductanceH, capacitanceF)

/**
 * Like [lcResonanceHz], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: H, F to Hz.
 * Valid input: both finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun lcResonanceHzPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.lcResonanceHzPropagate(values, stdDevs, correlation)

/**
 * Like [lcResonanceHz], but each input is a [Measured] number and the result has a spread.
 * Units: H, F to Hz.
 * Valid input: both finite and above 0.
 *
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun lcResonanceHzU(inductanceH: Measured, capacitanceF: Measured): Uncertain =
    JavaCircuits.lcResonanceHzU(inductanceH, capacitanceF)

/**
 * Calls `led_resistor` of the C library.
 * Units: V, V, A to ohm.
 * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
 *
 * @param vSupply the input vSupply
 * @param vForward the input vForward
 * @param currentA the input currentA
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistor(vSupply: Double, vForward: Double, currentA: Double): Double =
    JavaCircuits.ledResistor(vSupply, vForward, currentA)

/**
 * Calls `led_resistor_from_e_series` of the C library.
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
fun ledResistorFromESeries(vSupply: Double, vForward: Double, currentA: Double, ledsInSeries: Long, series: ESeries): LedResistorChoice =
    JavaCircuits.ledResistorFromESeries(vSupply, vForward, currentA, ledsInSeries, series)

/**
 * Calls `led_resistor_power_w` of the C library.
 * Units: V, V, A to W.
 * Valid input: as led_resistor.
 *
 * @param vSupply the input vSupply
 * @param vForward the input vForward
 * @param currentA the input currentA
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistorPowerW(vSupply: Double, vForward: Double, currentA: Double): Double =
    JavaCircuits.ledResistorPowerW(vSupply, vForward, currentA)

/**
 * Like [ledResistorPowerW], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, V, A to W.
 * Valid input: as led_resistor.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistorPowerWPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.ledResistorPowerWPropagate(values, stdDevs, correlation)

/**
 * Like [ledResistorPowerW], but each input is a [Measured] number and the result has a spread.
 * Units: V, V, A to W.
 * Valid input: as led_resistor.
 *
 * @param vSupply the input vSupply
 * @param vForward the input vForward
 * @param currentA the input currentA
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistorPowerWU(vSupply: Measured, vForward: Measured, currentA: Measured): Uncertain =
    JavaCircuits.ledResistorPowerWU(vSupply, vForward, currentA)

/**
 * Like [ledResistor], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, V, A to ohm.
 * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistorPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.ledResistorPropagate(values, stdDevs, correlation)

/**
 * Like [ledResistor], but each input is a [Measured] number and the result has a spread.
 * Units: V, V, A to ohm.
 * Valid input: v_supply above v_forward; v_forward not negative; current_a above 0.
 *
 * @param vSupply the input vSupply
 * @param vForward the input vForward
 * @param currentA the input currentA
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun ledResistorU(vSupply: Measured, vForward: Measured, currentA: Measured): Uncertain =
    JavaCircuits.ledResistorU(vSupply, vForward, currentA)

/**
 * Calls `nearest_e_series` of the C library.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun nearestESeries(value: Double, series: ESeries): Double =
    JavaCircuits.nearestESeries(value, series)

/**
 * Like [nearestESeries], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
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
fun nearestESeriesPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null, series: ESeries): Propagated =
    JavaCircuits.nearestESeriesPropagate(values, stdDevs, correlation, series)

/**
 * Like [nearestESeries], but each input is a [Measured] number and the result has a spread.
 * Units: any unit of the part (ohm, farad, ...).
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun nearestESeriesU(value: Measured, series: ESeries): Uncertain =
    JavaCircuits.nearestESeriesU(value, series)

/**
 * Calls `ohms_law_current` of the C library.
 * Units: V, ohm to A.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param voltage the input voltage
 * @param resistance the input resistance
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawCurrent(voltage: Double, resistance: Double): Double =
    JavaCircuits.ohmsLawCurrent(voltage, resistance)

/**
 * Like [ohmsLawCurrent], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm to A.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawCurrentPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.ohmsLawCurrentPropagate(values, stdDevs, correlation)

/**
 * Like [ohmsLawCurrent], but each input is a [Measured] number and the result has a spread.
 * Units: V, ohm to A.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param voltage the input voltage
 * @param resistance the input resistance
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawCurrentU(voltage: Measured, resistance: Measured): Uncertain =
    JavaCircuits.ohmsLawCurrentU(voltage, resistance)

/**
 * Calls `ohms_law_resistance` of the C library.
 * Units: V, A to ohm.
 * Valid input: voltage finite; current finite and above 0.
 *
 * @param voltage the input voltage
 * @param current the input current
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawResistance(voltage: Double, current: Double): Double =
    JavaCircuits.ohmsLawResistance(voltage, current)

/**
 * Like [ohmsLawResistance], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, A to ohm.
 * Valid input: voltage finite; current finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawResistancePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.ohmsLawResistancePropagate(values, stdDevs, correlation)

/**
 * Like [ohmsLawResistance], but each input is a [Measured] number and the result has a spread.
 * Units: V, A to ohm.
 * Valid input: voltage finite; current finite and above 0.
 *
 * @param voltage the input voltage
 * @param current the input current
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawResistanceU(voltage: Measured, current: Measured): Uncertain =
    JavaCircuits.ohmsLawResistanceU(voltage, current)

/**
 * Calls `ohms_law_voltage` of the C library.
 * Units: A, ohm to V.
 * Valid input: current finite; resistance finite and not negative; result finite.
 *
 * @param current the input current
 * @param resistance the input resistance
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawVoltage(current: Double, resistance: Double): Double =
    JavaCircuits.ohmsLawVoltage(current, resistance)

/**
 * Like [ohmsLawVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: A, ohm to V.
 * Valid input: current finite; resistance finite and not negative; result finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.ohmsLawVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [ohmsLawVoltage], but each input is a [Measured] number and the result has a spread.
 * Units: A, ohm to V.
 * Valid input: current finite; resistance finite and not negative; result finite.
 *
 * @param current the input current
 * @param resistance the input resistance
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun ohmsLawVoltageU(current: Measured, resistance: Measured): Uncertain =
    JavaCircuits.ohmsLawVoltageU(current, resistance)

/**
 * Calls `opamp_bandwidth_hz` of the C library.
 * Units: Hz, none to Hz.
 * Valid input: both above 0.
 *
 * @param gainBandwidthHz the input gainBandwidthHz
 * @param noiseGain the input noiseGain
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun opampBandwidthHz(gainBandwidthHz: Double, noiseGain: Double): Double =
    JavaCircuits.opampBandwidthHz(gainBandwidthHz, noiseGain)

/**
 * Like [opampBandwidthHz], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, none to Hz.
 * Valid input: both above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun opampBandwidthHzPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.opampBandwidthHzPropagate(values, stdDevs, correlation)

/**
 * Like [opampBandwidthHz], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, none to Hz.
 * Valid input: both above 0.
 *
 * @param gainBandwidthHz the input gainBandwidthHz
 * @param noiseGain the input noiseGain
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun opampBandwidthHzU(gainBandwidthHz: Measured, noiseGain: Measured): Uncertain =
    JavaCircuits.opampBandwidthHzU(gainBandwidthHz, noiseGain)

/**
 * Calls `opamp_gain_inverting` of the C library.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_in above 0.
 *
 * @param rF the input rF
 * @param rIn the input rIn
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainInverting(rF: Double, rIn: Double): Double =
    JavaCircuits.opampGainInverting(rF, rIn)

/**
 * Like [opampGainInverting], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_in above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainInvertingPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.opampGainInvertingPropagate(values, stdDevs, correlation)

/**
 * Like [opampGainInverting], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_in above 0.
 *
 * @param rF the input rF
 * @param rIn the input rIn
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainInvertingU(rF: Measured, rIn: Measured): Uncertain =
    JavaCircuits.opampGainInvertingU(rF, rIn)

/**
 * Calls `opamp_gain_noninverting` of the C library.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_g above 0.
 *
 * @param rF the input rF
 * @param rG the input rG
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainNoninverting(rF: Double, rG: Double): Double =
    JavaCircuits.opampGainNoninverting(rF, rG)

/**
 * Like [opampGainNoninverting], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_g above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainNoninvertingPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.opampGainNoninvertingPropagate(values, stdDevs, correlation)

/**
 * Like [opampGainNoninverting], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, ohm to none.
 * Valid input: r_f not negative; r_g above 0.
 *
 * @param rF the input rF
 * @param rG the input rG
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun opampGainNoninvertingU(rF: Measured, rG: Measured): Uncertain =
    JavaCircuits.opampGainNoninvertingU(rF, rG)

/**
 * Calls `opamp_output_difference` of the C library.
 * Units: none, V, V to V.
 * Valid input: all finite; result finite.
 *
 * @param gain the input gain
 * @param vPlus the input vPlus
 * @param vMinus the input vMinus
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun opampOutputDifference(gain: Double, vPlus: Double, vMinus: Double): Double =
    JavaCircuits.opampOutputDifference(gain, vPlus, vMinus)

/**
 * Like [opampOutputDifference], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: none, V, V to V.
 * Valid input: all finite; result finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun opampOutputDifferencePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.opampOutputDifferencePropagate(values, stdDevs, correlation)

/**
 * Like [opampOutputDifference], but each input is a [Measured] number and the result has a spread.
 * Units: none, V, V to V.
 * Valid input: all finite; result finite.
 *
 * @param gain the input gain
 * @param vPlus the input vPlus
 * @param vMinus the input vMinus
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun opampOutputDifferenceU(gain: Measured, vPlus: Measured, vMinus: Measured): Uncertain =
    JavaCircuits.opampOutputDifferenceU(gain, vPlus, vMinus)

/**
 * Calls `parallel` of the C library.
 * Units: ohm.
 * Valid input: at least one value; each finite and above 0.
 *
 * @param values the input values
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun parallel(values: DoubleArray): Double =
    JavaCircuits.parallel(values)

/**
 * Calls `parallel_exact` of the C library.
 * Units: any unit of the integers to (numerator, denominator).
 * Valid input: at least one value; each above 0; the fraction fits in u64.
 *
 * @param values the input values
 * @return the exact fraction
 * @throws CircuitsException when the library rejects an input
 */
fun parallelExact(values: LongArray): Fraction =
    JavaCircuits.parallelExact(values)

/**
 * Like [parallel], but each input is a [Measured] number and the result has a spread.
 * Units: ohm.
 * Valid input: at least one value; each finite and above 0.
 *
 * @param values the input values
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun parallelU(values: Array<Measured>): Uncertain =
    JavaCircuits.parallelU(values)

/**
 * Calls `power_from_current` of the C library.
 * Units: A, ohm to W.
 * Valid input: current finite; resistance finite and not negative.
 *
 * @param current the input current
 * @param resistance the input resistance
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromCurrent(current: Double, resistance: Double): Double =
    JavaCircuits.powerFromCurrent(current, resistance)

/**
 * Like [powerFromCurrent], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: A, ohm to W.
 * Valid input: current finite; resistance finite and not negative.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromCurrentPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.powerFromCurrentPropagate(values, stdDevs, correlation)

/**
 * Like [powerFromCurrent], but each input is a [Measured] number and the result has a spread.
 * Units: A, ohm to W.
 * Valid input: current finite; resistance finite and not negative.
 *
 * @param current the input current
 * @param resistance the input resistance
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromCurrentU(current: Measured, resistance: Measured): Uncertain =
    JavaCircuits.powerFromCurrentU(current, resistance)

/**
 * Calls `power_from_voltage` of the C library.
 * Units: V, ohm to W.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param voltage the input voltage
 * @param resistance the input resistance
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromVoltage(voltage: Double, resistance: Double): Double =
    JavaCircuits.powerFromVoltage(voltage, resistance)

/**
 * Like [powerFromVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm to W.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.powerFromVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [powerFromVoltage], but each input is a [Measured] number and the result has a spread.
 * Units: V, ohm to W.
 * Valid input: voltage finite; resistance finite and above 0.
 *
 * @param voltage the input voltage
 * @param resistance the input resistance
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun powerFromVoltageU(voltage: Measured, resistance: Measured): Uncertain =
    JavaCircuits.powerFromVoltageU(voltage, resistance)

/**
 * Calls `power_ratio_from_db` of the C library.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param db the input db
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun powerRatioFromDb(db: Double): Double =
    JavaCircuits.powerRatioFromDb(db)

/**
 * Like [powerRatioFromDb], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun powerRatioFromDbPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.powerRatioFromDbPropagate(values, stdDevs, correlation)

/**
 * Like [powerRatioFromDb], but each input is a [Measured] number and the result has a spread.
 * Units: dB to none.
 * Valid input: db finite; result finite.
 *
 * @param db the input db
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun powerRatioFromDbU(db: Measured): Uncertain =
    JavaCircuits.powerRatioFromDbU(db)

/**
 * Calls `quality_factor_parallel` of the C library.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorParallel(r: Double, inductanceH: Double, capacitanceF: Double): Double =
    JavaCircuits.qualityFactorParallel(r, inductanceH, capacitanceF)

/**
 * Like [qualityFactorParallel], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorParallelPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.qualityFactorParallelPropagate(values, stdDevs, correlation)

/**
 * Like [qualityFactorParallel], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorParallelU(r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain =
    JavaCircuits.qualityFactorParallelU(r, inductanceH, capacitanceF)

/**
 * Calls `quality_factor_series` of the C library.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorSeries(r: Double, inductanceH: Double, capacitanceF: Double): Double =
    JavaCircuits.qualityFactorSeries(r, inductanceH, capacitanceF)

/**
 * Like [qualityFactorSeries], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorSeriesPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.qualityFactorSeriesPropagate(values, stdDevs, correlation)

/**
 * Like [qualityFactorSeries], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, H, F to number.
 * Valid input: all finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @param capacitanceF the input capacitanceF
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun qualityFactorSeriesU(r: Measured, inductanceH: Measured, capacitanceF: Measured): Uncertain =
    JavaCircuits.qualityFactorSeriesU(r, inductanceH, capacitanceF)

/**
 * Calls `rc_charge_voltage` of the C library.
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
fun rcChargeVoltage(vIn: Double, r: Double, c: Double, timeS: Double): Double =
    JavaCircuits.rcChargeVoltage(vIn, r, c, timeS)

/**
 * Like [rcChargeVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm, F, s to V.
 * Valid input: v_in finite; r and c above 0; time not negative.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcChargeVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcChargeVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [rcChargeVoltage], but each input is a [Measured] number and the result has a spread.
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
fun rcChargeVoltageU(vIn: Measured, r: Measured, c: Measured, timeS: Measured): Uncertain =
    JavaCircuits.rcChargeVoltageU(vIn, r, c, timeS)

/**
 * Calls `rc_cutoff_hz` of the C library.
 * Units: ohm, F to Hz.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcCutoffHz(r: Double, c: Double): Double =
    JavaCircuits.rcCutoffHz(r, c)

/**
 * Like [rcCutoffHz], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, F to Hz.
 * Valid input: r and c finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcCutoffHzPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcCutoffHzPropagate(values, stdDevs, correlation)

/**
 * Like [rcCutoffHz], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, F to Hz.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcCutoffHzU(r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcCutoffHzU(r, c)

/**
 * Calls `rc_discharge_voltage` of the C library.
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
fun rcDischargeVoltage(vStart: Double, r: Double, c: Double, timeS: Double): Double =
    JavaCircuits.rcDischargeVoltage(vStart, r, c, timeS)

/**
 * Like [rcDischargeVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm, F, s to V.
 * Valid input: v_start finite; r and c above 0; time not negative.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcDischargeVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcDischargeVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [rcDischargeVoltage], but each input is a [Measured] number and the result has a spread.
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
fun rcDischargeVoltageU(vStart: Measured, r: Measured, c: Measured, timeS: Measured): Uncertain =
    JavaCircuits.rcDischargeVoltageU(vStart, r, c, timeS)

/**
 * Calls `rc_highpass_gain` of the C library.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassGain(frequencyHz: Double, r: Double, c: Double): Double =
    JavaCircuits.rcHighpassGain(frequencyHz, r, c)

/**
 * Like [rcHighpassGain], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassGainPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcHighpassGainPropagate(values, stdDevs, correlation)

/**
 * Like [rcHighpassGain], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassGainU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcHighpassGainU(frequencyHz, r, c)

/**
 * Calls `rc_highpass_phase_rad` of the C library.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassPhaseRad(frequencyHz: Double, r: Double, c: Double): Double =
    JavaCircuits.rcHighpassPhaseRad(frequencyHz, r, c)

/**
 * Like [rcHighpassPhaseRad], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassPhaseRadPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcHighpassPhaseRadPropagate(values, stdDevs, correlation)

/**
 * Like [rcHighpassPhaseRad], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcHighpassPhaseRadU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcHighpassPhaseRadU(frequencyHz, r, c)

/**
 * Calls `rc_lowpass_gain` of the C library.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassGain(frequencyHz: Double, r: Double, c: Double): Double =
    JavaCircuits.rcLowpassGain(frequencyHz, r, c)

/**
 * Like [rcLowpassGain], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassGainPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcLowpassGainPropagate(values, stdDevs, correlation)

/**
 * Like [rcLowpassGain], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, ohm, F to number.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassGainU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcLowpassGainU(frequencyHz, r, c)

/**
 * Calls `rc_lowpass_phase_rad` of the C library.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassPhaseRad(frequencyHz: Double, r: Double, c: Double): Double =
    JavaCircuits.rcLowpassPhaseRad(frequencyHz, r, c)

/**
 * Like [rcLowpassPhaseRad], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassPhaseRadPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcLowpassPhaseRadPropagate(values, stdDevs, correlation)

/**
 * Like [rcLowpassPhaseRad], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, ohm, F to rad.
 * Valid input: frequency finite and not negative; r and c above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcLowpassPhaseRadU(frequencyHz: Measured, r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcLowpassPhaseRadU(frequencyHz, r, c)

/**
 * Calls `rc_pair_for_cutoff` of the C library.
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
fun rcPairForCutoff(frequencyHz: Double, series: ESeries, cMinF: Double, cMaxF: Double): PartPair =
    JavaCircuits.rcPairForCutoff(frequencyHz, series, cMinF, cMaxF)

/**
 * Calls `rc_time_constant` of the C library.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rcTimeConstant(r: Double, c: Double): Double =
    JavaCircuits.rcTimeConstant(r, c)

/**
 * Like [rcTimeConstant], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcTimeConstantPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcTimeConstantPropagate(values, stdDevs, correlation)

/**
 * Like [rcTimeConstant], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rcTimeConstantU(r: Measured, c: Measured): Uncertain =
    JavaCircuits.rcTimeConstantU(r, c)

/**
 * Calls `rc_time_to_voltage` of the C library.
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
fun rcTimeToVoltage(vIn: Double, r: Double, c: Double, vTarget: Double): Double =
    JavaCircuits.rcTimeToVoltage(vIn, r, c, vTarget)

/**
 * Like [rcTimeToVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm, F, V to s.
 * Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included).
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rcTimeToVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rcTimeToVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [rcTimeToVoltage], but each input is a [Measured] number and the result has a spread.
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
fun rcTimeToVoltageU(vIn: Measured, r: Measured, c: Measured, vTarget: Measured): Uncertain =
    JavaCircuits.rcTimeToVoltageU(vIn, r, c, vTarget)

/**
 * Calls `reactance_capacitor` of the C library.
 * Units: Hz, F to ohm.
 * Valid input: frequency and capacitance finite and above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param capacitanceF the input capacitanceF
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceCapacitor(frequencyHz: Double, capacitanceF: Double): Double =
    JavaCircuits.reactanceCapacitor(frequencyHz, capacitanceF)

/**
 * Like [reactanceCapacitor], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, F to ohm.
 * Valid input: frequency and capacitance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceCapacitorPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.reactanceCapacitorPropagate(values, stdDevs, correlation)

/**
 * Like [reactanceCapacitor], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, F to ohm.
 * Valid input: frequency and capacitance finite and above 0.
 *
 * @param frequencyHz the input frequencyHz
 * @param capacitanceF the input capacitanceF
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceCapacitorU(frequencyHz: Measured, capacitanceF: Measured): Uncertain =
    JavaCircuits.reactanceCapacitorU(frequencyHz, capacitanceF)

/**
 * Calls `reactance_inductor` of the C library.
 * Units: Hz, H to ohm.
 * Valid input: frequency and inductance finite and not negative.
 *
 * @param frequencyHz the input frequencyHz
 * @param inductanceH the input inductanceH
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceInductor(frequencyHz: Double, inductanceH: Double): Double =
    JavaCircuits.reactanceInductor(frequencyHz, inductanceH)

/**
 * Like [reactanceInductor], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: Hz, H to ohm.
 * Valid input: frequency and inductance finite and not negative.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceInductorPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.reactanceInductorPropagate(values, stdDevs, correlation)

/**
 * Like [reactanceInductor], but each input is a [Measured] number and the result has a spread.
 * Units: Hz, H to ohm.
 * Valid input: frequency and inductance finite and not negative.
 *
 * @param frequencyHz the input frequencyHz
 * @param inductanceH the input inductanceH
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun reactanceInductorU(frequencyHz: Measured, inductanceH: Measured): Uncertain =
    JavaCircuits.reactanceInductorU(frequencyHz, inductanceH)

/**
 * Calls `resistor_best_pair` of the C library.
 * Units: ohm.
 * Valid input: value finite, from 1e-12 to 1e15.
 *
 * @param value the input value
 * @param series the input series
 * @return the kind, the parts and the value
 * @throws CircuitsException when the library rejects an input
 */
fun resistorBestPair(value: Double, series: ESeries): ResistorPair =
    JavaCircuits.resistorBestPair(value, series)

/**
 * Calls `resistor_color_code` of the C library.
 * Units: ohm, percent.
 * Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
 *
 * @param value the input value
 * @param tolerancePercent the input tolerancePercent
 * @param bands the input bands
 * @return the colours of the bands
 * @throws CircuitsException when the library rejects an input
 */
fun resistorColorCode(value: Double, tolerancePercent: Double, bands: Int): Array<Color> =
    JavaCircuits.resistorColorCode(value, tolerancePercent, bands)

/**
 * Like [resistorColorCode], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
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
fun resistorColorCodePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null, tolerancePercent: Double, bands: Int): ColorCode =
    JavaCircuits.resistorColorCodePropagate(values, stdDevs, correlation, tolerancePercent, bands)

/**
 * Like [resistorColorCode], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, percent.
 * Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5.
 *
 * @param value the input value
 * @param tolerancePercent the input tolerancePercent
 * @param bands the input bands
 * @return the bands, the result and the gradient
 * @throws CircuitsException when the library rejects an input
 */
fun resistorColorCodeU(value: Measured, tolerancePercent: Double, bands: Int): ColorCode =
    JavaCircuits.resistorColorCodeU(value, tolerancePercent, bands)

/**
 * Calls `resistor_from_colors` of the C library.
 * Units: ohm, percent, ppm per kelvin.
 * Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow.
 *
 * @param bands the input bands
 * @return the value, the tolerance and the temperature coefficient
 * @throws CircuitsException when the library rejects an input
 */
fun resistorFromColors(bands: Array<Color>): ResistorColors =
    JavaCircuits.resistorFromColors(bands)

/**
 * Calls `resistor_from_mark` of the C library.
 * Units: ohm.
 * Valid input: 3 or 4 characters, digits and at most one of R, K, M.
 *
 * @param text the input text
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun resistorFromMark(text: String): Double =
    JavaCircuits.resistorFromMark(text)

/**
 * Calls `rl_cutoff_hz` of the C library.
 * Units: ohm, H to Hz.
 * Valid input: r and inductance finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rlCutoffHz(r: Double, inductanceH: Double): Double =
    JavaCircuits.rlCutoffHz(r, inductanceH)

/**
 * Like [rlCutoffHz], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, H to Hz.
 * Valid input: r and inductance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rlCutoffHzPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rlCutoffHzPropagate(values, stdDevs, correlation)

/**
 * Like [rlCutoffHz], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, H to Hz.
 * Valid input: r and inductance finite and above 0.
 *
 * @param r the input r
 * @param inductanceH the input inductanceH
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rlCutoffHzU(r: Measured, inductanceH: Measured): Uncertain =
    JavaCircuits.rlCutoffHzU(r, inductanceH)

/**
 * Calls `rl_time_constant` of the C library.
 * Units: H, ohm to s.
 * Valid input: inductance and r finite and above 0.
 *
 * @param inductanceH the input inductanceH
 * @param r the input r
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun rlTimeConstant(inductanceH: Double, r: Double): Double =
    JavaCircuits.rlTimeConstant(inductanceH, r)

/**
 * Like [rlTimeConstant], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: H, ohm to s.
 * Valid input: inductance and r finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun rlTimeConstantPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.rlTimeConstantPropagate(values, stdDevs, correlation)

/**
 * Like [rlTimeConstant], but each input is a [Measured] number and the result has a spread.
 * Units: H, ohm to s.
 * Valid input: inductance and r finite and above 0.
 *
 * @param inductanceH the input inductanceH
 * @param r the input r
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun rlTimeConstantU(inductanceH: Measured, r: Measured): Uncertain =
    JavaCircuits.rlTimeConstantU(inductanceH, r)

/**
 * Calls `series` of the C library.
 * Units: ohm.
 * Valid input: at least one value; each finite and not negative; sum finite.
 *
 * @param values the input values
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun series(values: DoubleArray): Double =
    JavaCircuits.series(values)

/**
 * Calls `series_tolerance_percent` of the C library.
 * Units: percent.
 * Valid input: every Series but E3.
 *
 * @param series the input series
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun seriesTolerancePercent(series: ESeries): Double =
    JavaCircuits.seriesTolerancePercent(series)

/**
 * Like [series], but each input is a [Measured] number and the result has a spread.
 * Units: ohm.
 * Valid input: at least one value; each finite and not negative; sum finite.
 *
 * @param values the input values
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun seriesU(values: Array<Measured>): Uncertain =
    JavaCircuits.seriesU(values)

/**
 * Calls `timer_555_astable` of the C library.
 * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
 * Valid input: ra, rb and c finite and above 0.
 *
 * @param ra the input ra
 * @param rb the input rb
 * @param c the input c
 * @return the times, the period, the frequency and the duty
 * @throws CircuitsException when the library rejects an input
 */
fun timer555Astable(ra: Double, rb: Double, c: Double): Astable555 =
    JavaCircuits.timer555Astable(ra, rb, c)

/**
 * Like [timer555Astable], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
 * Valid input: ra, rb and c finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the results and their Jacobian
 * @throws CircuitsException when the library rejects an input
 */
fun timer555AstablePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): PropagatedSet =
    JavaCircuits.timer555AstablePropagate(values, stdDevs, correlation)

/**
 * Like [timer555Astable], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, ohm, F to s (high, low, period), Hz, duty.
 * Valid input: ra, rb and c finite and above 0.
 *
 * @param ra the input ra
 * @param rb the input rb
 * @param c the input c
 * @return the results with their spread
 * @throws CircuitsException when the library rejects an input
 */
fun timer555AstableU(ra: Measured, rb: Measured, c: Measured): Array<Uncertain> =
    JavaCircuits.timer555AstableU(ra, rb, c)

/**
 * Calls `timer_555_monostable` of the C library.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun timer555Monostable(r: Double, c: Double): Double =
    JavaCircuits.timer555Monostable(r, c)

/**
 * Like [timer555Monostable], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun timer555MonostablePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.timer555MonostablePropagate(values, stdDevs, correlation)

/**
 * Like [timer555Monostable], but each input is a [Measured] number and the result has a spread.
 * Units: ohm, F to s.
 * Valid input: r and c finite and above 0.
 *
 * @param r the input r
 * @param c the input c
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun timer555MonostableU(r: Measured, c: Measured): Uncertain =
    JavaCircuits.timer555MonostableU(r, c)

/**
 * Calls `timer_555_parts` of the C library.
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
fun timer555Parts(frequencyHz: Double, duty: Double, series: ESeries, c: Double): PartPair =
    JavaCircuits.timer555Parts(frequencyHz, duty, series, c)

/**
 * Calls `tolerance` of the C library.
 * Units: value in any unit; percent in percent.
 * Valid input: value finite; percent finite and not negative.
 *
 * @param value the input value
 * @param percent the input percent
 * @return the value and its standard deviation
 * @throws CircuitsException when the library rejects an input
 */
fun tolerance(value: Double, percent: Double): Measured =
    JavaCircuits.tolerance(value, percent)

/**
 * Calls `voltage_divider` of the C library.
 * Units: V, ohm, ohm to V.
 * Valid input: v_in finite; resistances finite, not negative, not both 0.
 *
 * @param vIn the input vIn
 * @param rTop the input rTop
 * @param rBottom the input rBottom
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun voltageDivider(vIn: Double, rTop: Double, rBottom: Double): Double =
    JavaCircuits.voltageDivider(vIn, rTop, rBottom)

/**
 * Calls `voltage_divider_loaded` of the C library.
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
fun voltageDividerLoaded(vIn: Double, rTop: Double, rBottom: Double, rLoad: Double): Double =
    JavaCircuits.voltageDividerLoaded(vIn, rTop, rBottom, rLoad)

/**
 * Like [voltageDividerLoaded], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm, ohm, ohm to V.
 * Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun voltageDividerLoadedPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.voltageDividerLoadedPropagate(values, stdDevs, correlation)

/**
 * Like [voltageDividerLoaded], but each input is a [Measured] number and the result has a spread.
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
fun voltageDividerLoadedU(vIn: Measured, rTop: Measured, rBottom: Measured, rLoad: Measured): Uncertain =
    JavaCircuits.voltageDividerLoadedU(vIn, rTop, rBottom, rLoad)

/**
 * Like [voltageDivider], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm, ohm to V.
 * Valid input: v_in finite; resistances finite, not negative, not both 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun voltageDividerPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.voltageDividerPropagate(values, stdDevs, correlation)

/**
 * Like [voltageDivider], but each input is a [Measured] number and the result has a spread.
 * Units: V, ohm, ohm to V.
 * Valid input: v_in finite; resistances finite, not negative, not both 0.
 *
 * @param vIn the input vIn
 * @param rTop the input rTop
 * @param rBottom the input rBottom
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun voltageDividerU(vIn: Measured, rTop: Measured, rBottom: Measured): Uncertain =
    JavaCircuits.voltageDividerU(vIn, rTop, rBottom)

/**
 * Calls `watt_from_dbm` of the C library.
 * Units: dBm to W.
 * Valid input: dbm finite; result finite.
 *
 * @param dbm the input dbm
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun wattFromDbm(dbm: Double): Double =
    JavaCircuits.wattFromDbm(dbm)

/**
 * Like [wattFromDbm], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: dBm to W.
 * Valid input: dbm finite; result finite.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun wattFromDbmPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.wattFromDbmPropagate(values, stdDevs, correlation)

/**
 * Like [wattFromDbm], but each input is a [Measured] number and the result has a spread.
 * Units: dBm to W.
 * Valid input: dbm finite; result finite.
 *
 * @param dbm the input dbm
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun wattFromDbmU(dbm: Measured): Uncertain =
    JavaCircuits.wattFromDbmU(dbm)

/**
 * Calls `wheatstone_unknown` of the C library.
 * Units: ohm x3 to ohm.
 * Valid input: each resistance finite and above 0.
 *
 * @param r1 the input r1
 * @param r2 the input r2
 * @param r3 the input r3
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun wheatstoneUnknown(r1: Double, r2: Double, r3: Double): Double =
    JavaCircuits.wheatstoneUnknown(r1, r2, r3)

/**
 * Like [wheatstoneUnknown], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm x3 to ohm.
 * Valid input: each resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun wheatstoneUnknownPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.wheatstoneUnknownPropagate(values, stdDevs, correlation)

/**
 * Like [wheatstoneUnknown], but each input is a [Measured] number and the result has a spread.
 * Units: ohm x3 to ohm.
 * Valid input: each resistance finite and above 0.
 *
 * @param r1 the input r1
 * @param r2 the input r2
 * @param r3 the input r3
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun wheatstoneUnknownU(r1: Measured, r2: Measured, r3: Measured): Uncertain =
    JavaCircuits.wheatstoneUnknownU(r1, r2, r3)

/**
 * Calls `wheatstone_voltage` of the C library.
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
fun wheatstoneVoltage(vIn: Double, r1: Double, r2: Double, r3: Double, r4: Double): Double =
    JavaCircuits.wheatstoneVoltage(vIn, r1, r2, r3, r4)

/**
 * Like [wheatstoneVoltage], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: V, ohm x4 to V.
 * Valid input: v_in finite; each resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun wheatstoneVoltagePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.wheatstoneVoltagePropagate(values, stdDevs, correlation)

/**
 * Like [wheatstoneVoltage], but each input is a [Measured] number and the result has a spread.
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
fun wheatstoneVoltageU(vIn: Measured, r1: Measured, r2: Measured, r3: Measured, r4: Measured): Uncertain =
    JavaCircuits.wheatstoneVoltageU(vIn, r1, r2, r3, r4)

/**
 * Calls `wire_resistance` of the C library.
 * Units: m, m^2, ohm m to ohm.
 * Valid input: length and resistivity finite and not negative; area finite and above 0.
 *
 * @param lengthM the input lengthM
 * @param areaM2 the input areaM2
 * @param resistivityOhmM the input resistivityOhmM
 * @return the result
 * @throws CircuitsException when the library rejects an input
 */
fun wireResistance(lengthM: Double, areaM2: Double, resistivityOhmM: Double): Double =
    JavaCircuits.wireResistance(lengthM, areaM2, resistivityOhmM)

/**
 * Like [wireResistance], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: m, m^2, ohm m to ohm.
 * Valid input: length and resistivity finite and not negative; area finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the result and its gradient
 * @throws CircuitsException when the library rejects an input
 */
fun wireResistancePropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): Propagated =
    JavaCircuits.wireResistancePropagate(values, stdDevs, correlation)

/**
 * Like [wireResistance], but each input is a [Measured] number and the result has a spread.
 * Units: m, m^2, ohm m to ohm.
 * Valid input: length and resistivity finite and not negative; area finite and above 0.
 *
 * @param lengthM the input lengthM
 * @param areaM2 the input areaM2
 * @param resistivityOhmM the input resistivityOhmM
 * @return the result with its spread
 * @throws CircuitsException when the library rejects an input
 */
fun wireResistanceU(lengthM: Measured, areaM2: Measured, resistivityOhmM: Measured): Uncertain =
    JavaCircuits.wireResistanceU(lengthM, areaM2, resistivityOhmM)

/**
 * Calls `wire_voltage_drop` of the C library.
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
fun wireVoltageDrop(currentA: Double, lengthM: Double, areaMm2: Double, resistivityOhmM: Double, vSupply: Double, circuit: Int): WireVoltageDrop =
    JavaCircuits.wireVoltageDrop(currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit)

/**
 * Like [wireVoltageDrop], but each input is a [Measured] number and the result has a spread.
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
fun wireVoltageDropU(currentA: Measured, lengthM: Measured, areaMm2: Measured, resistivityOhmM: Measured, vSupply: Measured, circuit: Int): Uncertain =
    JavaCircuits.wireVoltageDropU(currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit)

/**
 * Calls `wye_to_delta` of the C library.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param rA the input rA
 * @param rB the input rB
 * @param rC the input rC
 * @return the numbers
 * @throws CircuitsException when the library rejects an input
 */
fun wyeToDelta(rA: Double, rB: Double, rC: Double): DoubleArray =
    JavaCircuits.wyeToDelta(rA, rB, rC)

/**
 * Like [wyeToDelta], with the values, their standard deviations and an optional correlation matrix; gives the gradient too.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param values one number for each input
 * @param stdDevs the standard deviation of each input
 * @param correlation a square matrix with one row for each input, or null for independent inputs
 * @return the results and their Jacobian
 * @throws CircuitsException when the library rejects an input
 */
fun wyeToDeltaPropagate(values: DoubleArray, stdDevs: DoubleArray, correlation: Array<DoubleArray>? = null): PropagatedSet =
    JavaCircuits.wyeToDeltaPropagate(values, stdDevs, correlation)

/**
 * Like [wyeToDelta], but each input is a [Measured] number and the result has a spread.
 * Units: ohm x3 to ohm x3.
 * Valid input: each resistance finite and above 0.
 *
 * @param rA the input rA
 * @param rB the input rB
 * @param rC the input rC
 * @return the results with their spread
 * @throws CircuitsException when the library rejects an input
 */
fun wyeToDeltaU(rA: Measured, rB: Measured, rC: Measured): Array<Uncertain> =
    JavaCircuits.wyeToDeltaU(rA, rB, rC)
