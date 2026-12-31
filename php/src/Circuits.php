<?php
// Circuits.php: one static method for each C function. Written by tools/gen_php.py from capi/include/ricemath_circuits.h. DO NOT EDIT.

declare(strict_types=1);

namespace RiceMath\Circuits;

/** The functions of the circuits library. */
final class Circuits
{
    /**
     * Call rm_circuits_adc_code of the library. Units: V, V, none -> code. Valid input: v_ref above 0; v_in from 0 to v_ref; bits 1 to 24. Returns an int.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function adcCode(float $vIn, float $vRef, int $bits): int
    {
        return Native::call('adcCode', [$vIn, $vRef, $bits]);
    }

    /**
     * Call rm_circuits_adc_voltage of the library. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function adcVoltage(int $code, float $vRef, int $bits): float
    {
        return Native::call('adcVoltage', [$code, $vRef, $bits]);
    }

    /**
     * Like adcVoltage, with lists of values and standard deviations. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function adcVoltagePropagate(int $code, int $bits, array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('adcVoltagePropagate', [$code, $bits, $values, $stdDevs, $correlation]);
    }

    /**
     * Like adcVoltage, with a Measured for each input; gives an Uncertain. Units: code, V, none -> V. Valid input: v_ref above 0; bits 1 to 24; code below 2^bits. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function adcVoltageU(int $code, Measured $vRef, int $bits): Uncertain
    {
        return Native::call('adcVoltageU', [$code, $vRef, $bits]);
    }

    /**
     * Call rm_circuits_amplitude_ratio_from_db of the library. Units: dB -> none. Valid input: db finite; result finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function amplitudeRatioFromDb(float $db): float
    {
        return Native::call('amplitudeRatioFromDb', [$db]);
    }

    /**
     * Like amplitudeRatioFromDb, with lists of values and standard deviations. Units: dB -> none. Valid input: db finite; result finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function amplitudeRatioFromDbPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('amplitudeRatioFromDbPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like amplitudeRatioFromDb, with a Measured for each input; gives an Uncertain. Units: dB -> none. Valid input: db finite; result finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function amplitudeRatioFromDbU(Measured $db): Uncertain
    {
        return Native::call('amplitudeRatioFromDbU', [$db]);
    }

    /**
     * Call rm_circuits_awg_area_mm2 of the library. Units: mm^2. Valid input: gauge from -3 (4/0) to 60. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function awgAreaMm2(int $gauge): float
    {
        return Native::call('awgAreaMm2', [$gauge]);
    }

    /**
     * Call rm_circuits_awg_diameter_mm of the library. Units: mm. Valid input: gauge from -3 (4/0) to 60. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function awgDiameterMm(int $gauge): float
    {
        return Native::call('awgDiameterMm', [$gauge]);
    }

    /**
     * Call rm_circuits_awg_from_diameter_mm of the library. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function awgFromDiameterMm(float $diameterMm): float
    {
        return Native::call('awgFromDiameterMm', [$diameterMm]);
    }

    /**
     * Like awgFromDiameterMm, with lists of values and standard deviations. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function awgFromDiameterMmPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('awgFromDiameterMmPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like awgFromDiameterMm, with a Measured for each input; gives an Uncertain. Units: mm in, gauge number out. Valid input: finite, from the diameter of gauge 60 to that of gauge -3. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function awgFromDiameterMmU(Measured $diameterMm): Uncertain
    {
        return Native::call('awgFromDiameterMmU', [$diameterMm]);
    }

    /**
     * Call rm_circuits_bandwidth_hz of the library. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function bandwidthHz(float $centerHz, float $q): float
    {
        return Native::call('bandwidthHz', [$centerHz, $q]);
    }

    /**
     * Like bandwidthHz, with lists of values and standard deviations. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function bandwidthHzPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('bandwidthHzPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like bandwidthHz, with a Measured for each input; gives an Uncertain. Units: Hz, number -> Hz. Valid input: both finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function bandwidthHzU(Measured $centerHz, Measured $q): Uncertain
    {
        return Native::call('bandwidthHzU', [$centerHz, $q]);
    }

    /**
     * Call rm_circuits_battery_life_h of the library. Units: Ah, A -> h. Valid input: both above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function batteryLifeH(float $capacityAh, float $currentA): float
    {
        return Native::call('batteryLifeH', [$capacityAh, $currentA]);
    }

    /**
     * Like batteryLifeH, with lists of values and standard deviations. Units: Ah, A -> h. Valid input: both above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function batteryLifeHPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('batteryLifeHPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like batteryLifeH, with a Measured for each input; gives an Uncertain. Units: Ah, A -> h. Valid input: both above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function batteryLifeHU(Measured $capacityAh, Measured $currentA): Uncertain
    {
        return Native::call('batteryLifeHU', [$capacityAh, $currentA]);
    }

    /**
     * Call rm_circuits_capacitor_energy_j of the library. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorEnergyJ(float $capacitanceF, float $voltage): float
    {
        return Native::call('capacitorEnergyJ', [$capacitanceF, $voltage]);
    }

    /**
     * Like capacitorEnergyJ, with lists of values and standard deviations. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorEnergyJPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('capacitorEnergyJPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like capacitorEnergyJ, with a Measured for each input; gives an Uncertain. Units: F, V -> J. Valid input: capacitance finite and not negative; voltage finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorEnergyJU(Measured $capacitanceF, Measured $voltage): Uncertain
    {
        return Native::call('capacitorEnergyJU', [$capacitanceF, $voltage]);
    }

    /**
     * Call rm_circuits_capacitor_from_mark of the library. Units: picofarad. Valid input: 1 to 4 characters, digits and at most one of p, R, n, u. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorFromMark(string $text): float
    {
        return Native::call('capacitorFromMark', [$text]);
    }

    /**
     * Call rm_circuits_capacitors_parallel of the library. Units: farad. Valid input: at least one value; each finite and not negative. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorsParallel(array $values): float
    {
        return Native::call('capacitorsParallel', [$values]);
    }

    /**
     * Like capacitorsParallel, with a Measured for each input; gives an Uncertain. Units: farad. Valid input: at least one value; each finite and not negative. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorsParallelU(array $values): Uncertain
    {
        return Native::call('capacitorsParallelU', [$values]);
    }

    /**
     * Call rm_circuits_capacitors_series of the library. Units: farad. Valid input: at least one value; each finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorsSeries(array $values): float
    {
        return Native::call('capacitorsSeries', [$values]);
    }

    /**
     * Like capacitorsSeries, with a Measured for each input; gives an Uncertain. Units: farad. Valid input: at least one value; each finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function capacitorsSeriesU(array $values): Uncertain
    {
        return Native::call('capacitorsSeriesU', [$values]);
    }

    /**
     * Call rm_circuits_current_divider of the library. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function currentDivider(float $iIn, float $rBranch, float $rOther): float
    {
        return Native::call('currentDivider', [$iIn, $rBranch, $rOther]);
    }

    /**
     * Like currentDivider, with lists of values and standard deviations. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function currentDividerPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('currentDividerPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like currentDivider, with a Measured for each input; gives an Uncertain. Units: A, ohm, ohm -> A. Valid input: i_in finite; resistances finite, not negative, not both 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function currentDividerU(Measured $iIn, Measured $rBranch, Measured $rOther): Uncertain
    {
        return Native::call('currentDividerU', [$iIn, $rBranch, $rOther]);
    }

    /**
     * Call rm_circuits_db_from_amplitude_ratio of the library. Units: none -> dB. Valid input: ratio above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromAmplitudeRatio(float $ratio): float
    {
        return Native::call('dbFromAmplitudeRatio', [$ratio]);
    }

    /**
     * Like dbFromAmplitudeRatio, with lists of values and standard deviations. Units: none -> dB. Valid input: ratio above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromAmplitudeRatioPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('dbFromAmplitudeRatioPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like dbFromAmplitudeRatio, with a Measured for each input; gives an Uncertain. Units: none -> dB. Valid input: ratio above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromAmplitudeRatioU(Measured $ratio): Uncertain
    {
        return Native::call('dbFromAmplitudeRatioU', [$ratio]);
    }

    /**
     * Call rm_circuits_db_from_power_ratio of the library. Units: none -> dB. Valid input: ratio above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromPowerRatio(float $ratio): float
    {
        return Native::call('dbFromPowerRatio', [$ratio]);
    }

    /**
     * Like dbFromPowerRatio, with lists of values and standard deviations. Units: none -> dB. Valid input: ratio above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromPowerRatioPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('dbFromPowerRatioPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like dbFromPowerRatio, with a Measured for each input; gives an Uncertain. Units: none -> dB. Valid input: ratio above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbFromPowerRatioU(Measured $ratio): Uncertain
    {
        return Native::call('dbFromPowerRatioU', [$ratio]);
    }

    /**
     * Call rm_circuits_dbm_from_watt of the library. Units: W -> dBm. Valid input: watt above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbmFromWatt(float $watt): float
    {
        return Native::call('dbmFromWatt', [$watt]);
    }

    /**
     * Like dbmFromWatt, with lists of values and standard deviations. Units: W -> dBm. Valid input: watt above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbmFromWattPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('dbmFromWattPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like dbmFromWatt, with a Measured for each input; gives an Uncertain. Units: W -> dBm. Valid input: watt above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dbmFromWattU(Measured $watt): Uncertain
    {
        return Native::call('dbmFromWattU', [$watt]);
    }

    /**
     * Call rm_circuits_delta_to_wye of the library. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of floats.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function deltaToWye(float $rAb, float $rBc, float $rCa): array
    {
        return Native::call('deltaToWye', [$rAb, $rBc, $rCa]);
    }

    /**
     * Like deltaToWye, with lists of values and standard deviations. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function deltaToWyePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('deltaToWyePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like deltaToWye, with a Measured for each input; gives an Uncertain. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function deltaToWyeU(Measured $rAb, Measured $rBc, Measured $rCa): array
    {
        return Native::call('deltaToWyeU', [$rAb, $rBc, $rCa]);
    }

    /**
     * Call rm_circuits_divider_best_pair of the library. Units: ohm. Valid input: ratio above 0 and below 1; 0 < total_min <= total_max <= 1e15. Returns a PartPair.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dividerBestPair(float $ratio, ESeries|string $series, float $totalMin, float $totalMax): PartPair
    {
        return Native::call('dividerBestPair', [$ratio, $series, $totalMin, $totalMax]);
    }

    /**
     * Call rm_circuits_divider_from_e_series of the library. Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source). Valid input: all finite; v_in above 0; v_out above 0 and below v_in; 0 < total_min <= total_max <= 1e15. Returns a DividerChoice.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function dividerFromESeries(float $vIn, float $vOut, ESeries|string $series, float $totalMin, float $totalMax): DividerChoice
    {
        return Native::call('dividerFromESeries', [$vIn, $vOut, $series, $totalMin, $totalMax]);
    }

    /**
     * Call rm_circuits_e_series_above of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesAbove(float $value, ESeries|string $series): float
    {
        return Native::call('eSeriesAbove', [$value, $series]);
    }

    /**
     * Like eSeriesAbove, with lists of values and standard deviations. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesAbovePropagate(ESeries|string $series, array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('eSeriesAbovePropagate', [$series, $values, $stdDevs, $correlation]);
    }

    /**
     * Like eSeriesAbove, with a Measured for each input; gives an Uncertain. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesAboveU(Measured $value, ESeries|string $series): Uncertain
    {
        return Native::call('eSeriesAboveU', [$value, $series]);
    }

    /**
     * Call rm_circuits_e_series_below of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesBelow(float $value, ESeries|string $series): float
    {
        return Native::call('eSeriesBelow', [$value, $series]);
    }

    /**
     * Like eSeriesBelow, with lists of values and standard deviations. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesBelowPropagate(ESeries|string $series, array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('eSeriesBelowPropagate', [$series, $values, $stdDevs, $correlation]);
    }

    /**
     * Like eSeriesBelow, with a Measured for each input; gives an Uncertain. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesBelowU(Measured $value, ESeries|string $series): Uncertain
    {
        return Native::call('eSeriesBelowU', [$value, $series]);
    }

    /**
     * Call rm_circuits_e_series_values of the library. Units: mantissa times 100 (no unit). Valid input: every Series. Returns a list of ints.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function eSeriesValues(ESeries|string $series): array
    {
        return Native::call('eSeriesValues', [$series]);
    }

    /**
     * Call rm_circuits_identity of the library. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function identity(float $value): float
    {
        return Native::call('identity', [$value]);
    }

    /**
     * Call rm_circuits_impedance_rlc_parallel of the library. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns an Impedance.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcParallel(float $frequencyHz, float $r, float $inductanceH, float $capacitanceF): Impedance
    {
        return Native::call('impedanceRlcParallel', [$frequencyHz, $r, $inductanceH, $capacitanceF]);
    }

    /**
     * Like impedanceRlcParallel, with lists of values and standard deviations. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcParallelPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('impedanceRlcParallelPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like impedanceRlcParallel, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: all four above 0. Returns a list of Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcParallelU(Measured $frequencyHz, Measured $r, Measured $inductanceH, Measured $capacitanceF): array
    {
        return Native::call('impedanceRlcParallelU', [$frequencyHz, $r, $inductanceH, $capacitanceF]);
    }

    /**
     * Call rm_circuits_impedance_rlc_series of the library. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns an Impedance.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcSeries(float $frequencyHz, float $r, float $inductanceH, float $capacitanceF): Impedance
    {
        return Native::call('impedanceRlcSeries', [$frequencyHz, $r, $inductanceH, $capacitanceF]);
    }

    /**
     * Like impedanceRlcSeries, with lists of values and standard deviations. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcSeriesPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('impedanceRlcSeriesPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like impedanceRlcSeries, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase). Valid input: frequency and capacitance above 0; r and inductance not negative. Returns a list of Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function impedanceRlcSeriesU(Measured $frequencyHz, Measured $r, Measured $inductanceH, Measured $capacitanceF): array
    {
        return Native::call('impedanceRlcSeriesU', [$frequencyHz, $r, $inductanceH, $capacitanceF]);
    }

    /**
     * Call rm_circuits_inductor_energy_j of the library. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function inductorEnergyJ(float $inductanceH, float $current): float
    {
        return Native::call('inductorEnergyJ', [$inductanceH, $current]);
    }

    /**
     * Like inductorEnergyJ, with lists of values and standard deviations. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function inductorEnergyJPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('inductorEnergyJPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like inductorEnergyJ, with a Measured for each input; gives an Uncertain. Units: H, A -> J. Valid input: inductance finite and not negative; current finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function inductorEnergyJU(Measured $inductanceH, Measured $current): Uncertain
    {
        return Native::call('inductorEnergyJU', [$inductanceH, $current]);
    }

    /**
     * Call rm_circuits_is_e_series of the library. Units: any unit. Valid input: any f64; false outside 1e-12 to 1e15. Returns a bool.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function isESeries(float $value, ESeries|string $series): bool
    {
        return Native::call('isESeries', [$value, $series]);
    }

    /**
     * Call rm_circuits_lc_resonance_hz of the library. Units: H, F -> Hz. Valid input: both finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function lcResonanceHz(float $inductanceH, float $capacitanceF): float
    {
        return Native::call('lcResonanceHz', [$inductanceH, $capacitanceF]);
    }

    /**
     * Like lcResonanceHz, with lists of values and standard deviations. Units: H, F -> Hz. Valid input: both finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function lcResonanceHzPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('lcResonanceHzPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like lcResonanceHz, with a Measured for each input; gives an Uncertain. Units: H, F -> Hz. Valid input: both finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function lcResonanceHzU(Measured $inductanceH, Measured $capacitanceF): Uncertain
    {
        return Native::call('lcResonanceHzU', [$inductanceH, $capacitanceF]);
    }

    /**
     * Call rm_circuits_led_resistor of the library. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistor(float $vSupply, float $vForward, float $currentA): float
    {
        return Native::call('ledResistor', [$vSupply, $vForward, $currentA]);
    }

    /**
     * Call rm_circuits_led_resistor_from_e_series of the library. Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio. Valid input: all finite; v_forward not negative; current_a above 0; leds_in_series 1 to 1000; leds_in_series times v_forward below v_supply. Returns a LedResistorChoice.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorFromESeries(float $vSupply, float $vForward, float $currentA, int $ledsInSeries, ESeries|string $series): LedResistorChoice
    {
        return Native::call('ledResistorFromESeries', [$vSupply, $vForward, $currentA, $ledsInSeries, $series]);
    }

    /**
     * Call rm_circuits_led_resistor_power_w of the library. Units: V, V, A -> W. Valid input: as led_resistor. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorPowerW(float $vSupply, float $vForward, float $currentA): float
    {
        return Native::call('ledResistorPowerW', [$vSupply, $vForward, $currentA]);
    }

    /**
     * Like ledResistorPowerW, with lists of values and standard deviations. Units: V, V, A -> W. Valid input: as led_resistor. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorPowerWPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('ledResistorPowerWPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like ledResistorPowerW, with a Measured for each input; gives an Uncertain. Units: V, V, A -> W. Valid input: as led_resistor. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorPowerWU(Measured $vSupply, Measured $vForward, Measured $currentA): Uncertain
    {
        return Native::call('ledResistorPowerWU', [$vSupply, $vForward, $currentA]);
    }

    /**
     * Like ledResistor, with lists of values and standard deviations. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('ledResistorPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like ledResistor, with a Measured for each input; gives an Uncertain. Units: V, V, A -> ohm. Valid input: v_supply above v_forward; v_forward not negative; current_a above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ledResistorU(Measured $vSupply, Measured $vForward, Measured $currentA): Uncertain
    {
        return Native::call('ledResistorU', [$vSupply, $vForward, $currentA]);
    }

    /**
     * Call rm_circuits_nearest_e_series of the library. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function nearestESeries(float $value, ESeries|string $series): float
    {
        return Native::call('nearestESeries', [$value, $series]);
    }

    /**
     * Like nearestESeries, with lists of values and standard deviations. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function nearestESeriesPropagate(ESeries|string $series, array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('nearestESeriesPropagate', [$series, $values, $stdDevs, $correlation]);
    }

    /**
     * Like nearestESeries, with a Measured for each input; gives an Uncertain. Units: any unit of the part (ohm, farad, ...). Valid input: value finite, from 1e-12 to 1e15. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function nearestESeriesU(Measured $value, ESeries|string $series): Uncertain
    {
        return Native::call('nearestESeriesU', [$value, $series]);
    }

    /**
     * Call rm_circuits_ohms_law_current of the library. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawCurrent(float $voltage, float $resistance): float
    {
        return Native::call('ohmsLawCurrent', [$voltage, $resistance]);
    }

    /**
     * Like ohmsLawCurrent, with lists of values and standard deviations. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawCurrentPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('ohmsLawCurrentPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like ohmsLawCurrent, with a Measured for each input; gives an Uncertain. Units: V, ohm -> A. Valid input: voltage finite; resistance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawCurrentU(Measured $voltage, Measured $resistance): Uncertain
    {
        return Native::call('ohmsLawCurrentU', [$voltage, $resistance]);
    }

    /**
     * Call rm_circuits_ohms_law_resistance of the library. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawResistance(float $voltage, float $current): float
    {
        return Native::call('ohmsLawResistance', [$voltage, $current]);
    }

    /**
     * Like ohmsLawResistance, with lists of values and standard deviations. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawResistancePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('ohmsLawResistancePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like ohmsLawResistance, with a Measured for each input; gives an Uncertain. Units: V, A -> ohm. Valid input: voltage finite; current finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawResistanceU(Measured $voltage, Measured $current): Uncertain
    {
        return Native::call('ohmsLawResistanceU', [$voltage, $current]);
    }

    /**
     * Call rm_circuits_ohms_law_voltage of the library. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawVoltage(float $current, float $resistance): float
    {
        return Native::call('ohmsLawVoltage', [$current, $resistance]);
    }

    /**
     * Like ohmsLawVoltage, with lists of values and standard deviations. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('ohmsLawVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like ohmsLawVoltage, with a Measured for each input; gives an Uncertain. Units: A, ohm -> V. Valid input: current finite; resistance finite and not negative; result finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function ohmsLawVoltageU(Measured $current, Measured $resistance): Uncertain
    {
        return Native::call('ohmsLawVoltageU', [$current, $resistance]);
    }

    /**
     * Call rm_circuits_opamp_bandwidth_hz of the library. Units: Hz, none -> Hz. Valid input: both above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampBandwidthHz(float $gainBandwidthHz, float $noiseGain): float
    {
        return Native::call('opampBandwidthHz', [$gainBandwidthHz, $noiseGain]);
    }

    /**
     * Like opampBandwidthHz, with lists of values and standard deviations. Units: Hz, none -> Hz. Valid input: both above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampBandwidthHzPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('opampBandwidthHzPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like opampBandwidthHz, with a Measured for each input; gives an Uncertain. Units: Hz, none -> Hz. Valid input: both above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampBandwidthHzU(Measured $gainBandwidthHz, Measured $noiseGain): Uncertain
    {
        return Native::call('opampBandwidthHzU', [$gainBandwidthHz, $noiseGain]);
    }

    /**
     * Call rm_circuits_opamp_gain_inverting of the library. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainInverting(float $rF, float $rIn): float
    {
        return Native::call('opampGainInverting', [$rF, $rIn]);
    }

    /**
     * Like opampGainInverting, with lists of values and standard deviations. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainInvertingPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('opampGainInvertingPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like opampGainInverting, with a Measured for each input; gives an Uncertain. Units: ohm, ohm -> none. Valid input: r_f not negative; r_in above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainInvertingU(Measured $rF, Measured $rIn): Uncertain
    {
        return Native::call('opampGainInvertingU', [$rF, $rIn]);
    }

    /**
     * Call rm_circuits_opamp_gain_noninverting of the library. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainNoninverting(float $rF, float $rG): float
    {
        return Native::call('opampGainNoninverting', [$rF, $rG]);
    }

    /**
     * Like opampGainNoninverting, with lists of values and standard deviations. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainNoninvertingPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('opampGainNoninvertingPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like opampGainNoninverting, with a Measured for each input; gives an Uncertain. Units: ohm, ohm -> none. Valid input: r_f not negative; r_g above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampGainNoninvertingU(Measured $rF, Measured $rG): Uncertain
    {
        return Native::call('opampGainNoninvertingU', [$rF, $rG]);
    }

    /**
     * Call rm_circuits_opamp_output_difference of the library. Units: none, V, V -> V. Valid input: all finite; result finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampOutputDifference(float $gain, float $vPlus, float $vMinus): float
    {
        return Native::call('opampOutputDifference', [$gain, $vPlus, $vMinus]);
    }

    /**
     * Like opampOutputDifference, with lists of values and standard deviations. Units: none, V, V -> V. Valid input: all finite; result finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampOutputDifferencePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('opampOutputDifferencePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like opampOutputDifference, with a Measured for each input; gives an Uncertain. Units: none, V, V -> V. Valid input: all finite; result finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function opampOutputDifferenceU(Measured $gain, Measured $vPlus, Measured $vMinus): Uncertain
    {
        return Native::call('opampOutputDifferenceU', [$gain, $vPlus, $vMinus]);
    }

    /**
     * Call rm_circuits_parallel of the library. Units: ohm. Valid input: at least one value; each finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function parallel(array $values): float
    {
        return Native::call('parallel', [$values]);
    }

    /**
     * Call rm_circuits_parallel_exact of the library. Units: any unit of the integers -> (numerator, denominator). Valid input: at least one value; each above 0; the fraction fits in u64. Returns a Fraction.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function parallelExact(array $values): Fraction
    {
        return Native::call('parallelExact', [$values]);
    }

    /**
     * Like parallel, with a Measured for each input; gives an Uncertain. Units: ohm. Valid input: at least one value; each finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function parallelU(array $values): Uncertain
    {
        return Native::call('parallelU', [$values]);
    }

    /**
     * Call rm_circuits_power_from_current of the library. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromCurrent(float $current, float $resistance): float
    {
        return Native::call('powerFromCurrent', [$current, $resistance]);
    }

    /**
     * Like powerFromCurrent, with lists of values and standard deviations. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromCurrentPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('powerFromCurrentPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like powerFromCurrent, with a Measured for each input; gives an Uncertain. Units: A, ohm -> W. Valid input: current finite; resistance finite and not negative. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromCurrentU(Measured $current, Measured $resistance): Uncertain
    {
        return Native::call('powerFromCurrentU', [$current, $resistance]);
    }

    /**
     * Call rm_circuits_power_from_voltage of the library. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromVoltage(float $voltage, float $resistance): float
    {
        return Native::call('powerFromVoltage', [$voltage, $resistance]);
    }

    /**
     * Like powerFromVoltage, with lists of values and standard deviations. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('powerFromVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like powerFromVoltage, with a Measured for each input; gives an Uncertain. Units: V, ohm -> W. Valid input: voltage finite; resistance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerFromVoltageU(Measured $voltage, Measured $resistance): Uncertain
    {
        return Native::call('powerFromVoltageU', [$voltage, $resistance]);
    }

    /**
     * Call rm_circuits_power_ratio_from_db of the library. Units: dB -> none. Valid input: db finite; result finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerRatioFromDb(float $db): float
    {
        return Native::call('powerRatioFromDb', [$db]);
    }

    /**
     * Like powerRatioFromDb, with lists of values and standard deviations. Units: dB -> none. Valid input: db finite; result finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerRatioFromDbPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('powerRatioFromDbPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like powerRatioFromDb, with a Measured for each input; gives an Uncertain. Units: dB -> none. Valid input: db finite; result finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function powerRatioFromDbU(Measured $db): Uncertain
    {
        return Native::call('powerRatioFromDbU', [$db]);
    }

    /**
     * Call rm_circuits_quality_factor_parallel of the library. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorParallel(float $r, float $inductanceH, float $capacitanceF): float
    {
        return Native::call('qualityFactorParallel', [$r, $inductanceH, $capacitanceF]);
    }

    /**
     * Like qualityFactorParallel, with lists of values and standard deviations. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorParallelPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('qualityFactorParallelPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like qualityFactorParallel, with a Measured for each input; gives an Uncertain. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorParallelU(Measured $r, Measured $inductanceH, Measured $capacitanceF): Uncertain
    {
        return Native::call('qualityFactorParallelU', [$r, $inductanceH, $capacitanceF]);
    }

    /**
     * Call rm_circuits_quality_factor_series of the library. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorSeries(float $r, float $inductanceH, float $capacitanceF): float
    {
        return Native::call('qualityFactorSeries', [$r, $inductanceH, $capacitanceF]);
    }

    /**
     * Like qualityFactorSeries, with lists of values and standard deviations. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorSeriesPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('qualityFactorSeriesPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like qualityFactorSeries, with a Measured for each input; gives an Uncertain. Units: ohm, H, F -> number. Valid input: all finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function qualityFactorSeriesU(Measured $r, Measured $inductanceH, Measured $capacitanceF): Uncertain
    {
        return Native::call('qualityFactorSeriesU', [$r, $inductanceH, $capacitanceF]);
    }

    /**
     * Call rm_circuits_rc_charge_voltage of the library. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcChargeVoltage(float $vIn, float $r, float $c, float $timeS): float
    {
        return Native::call('rcChargeVoltage', [$vIn, $r, $c, $timeS]);
    }

    /**
     * Like rcChargeVoltage, with lists of values and standard deviations. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcChargeVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcChargeVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcChargeVoltage, with a Measured for each input; gives an Uncertain. Units: V, ohm, F, s -> V. Valid input: v_in finite; r and c above 0; time not negative. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcChargeVoltageU(Measured $vIn, Measured $r, Measured $c, Measured $timeS): Uncertain
    {
        return Native::call('rcChargeVoltageU', [$vIn, $r, $c, $timeS]);
    }

    /**
     * Call rm_circuits_rc_cutoff_hz of the library. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcCutoffHz(float $r, float $c): float
    {
        return Native::call('rcCutoffHz', [$r, $c]);
    }

    /**
     * Like rcCutoffHz, with lists of values and standard deviations. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcCutoffHzPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcCutoffHzPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcCutoffHz, with a Measured for each input; gives an Uncertain. Units: ohm, F -> Hz. Valid input: r and c finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcCutoffHzU(Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcCutoffHzU', [$r, $c]);
    }

    /**
     * Call rm_circuits_rc_discharge_voltage of the library. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcDischargeVoltage(float $vStart, float $r, float $c, float $timeS): float
    {
        return Native::call('rcDischargeVoltage', [$vStart, $r, $c, $timeS]);
    }

    /**
     * Like rcDischargeVoltage, with lists of values and standard deviations. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcDischargeVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcDischargeVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcDischargeVoltage, with a Measured for each input; gives an Uncertain. Units: V, ohm, F, s -> V. Valid input: v_start finite; r and c above 0; time not negative. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcDischargeVoltageU(Measured $vStart, Measured $r, Measured $c, Measured $timeS): Uncertain
    {
        return Native::call('rcDischargeVoltageU', [$vStart, $r, $c, $timeS]);
    }

    /**
     * Call rm_circuits_rc_highpass_gain of the library. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassGain(float $frequencyHz, float $r, float $c): float
    {
        return Native::call('rcHighpassGain', [$frequencyHz, $r, $c]);
    }

    /**
     * Like rcHighpassGain, with lists of values and standard deviations. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassGainPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcHighpassGainPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcHighpassGain, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassGainU(Measured $frequencyHz, Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcHighpassGainU', [$frequencyHz, $r, $c]);
    }

    /**
     * Call rm_circuits_rc_highpass_phase_rad of the library. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassPhaseRad(float $frequencyHz, float $r, float $c): float
    {
        return Native::call('rcHighpassPhaseRad', [$frequencyHz, $r, $c]);
    }

    /**
     * Like rcHighpassPhaseRad, with lists of values and standard deviations. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassPhaseRadPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcHighpassPhaseRadPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcHighpassPhaseRad, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcHighpassPhaseRadU(Measured $frequencyHz, Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcHighpassPhaseRadU', [$frequencyHz, $r, $c]);
    }

    /**
     * Call rm_circuits_rc_lowpass_gain of the library. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassGain(float $frequencyHz, float $r, float $c): float
    {
        return Native::call('rcLowpassGain', [$frequencyHz, $r, $c]);
    }

    /**
     * Like rcLowpassGain, with lists of values and standard deviations. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassGainPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcLowpassGainPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcLowpassGain, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, F -> number. Valid input: frequency finite and not negative; r and c above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassGainU(Measured $frequencyHz, Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcLowpassGainU', [$frequencyHz, $r, $c]);
    }

    /**
     * Call rm_circuits_rc_lowpass_phase_rad of the library. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassPhaseRad(float $frequencyHz, float $r, float $c): float
    {
        return Native::call('rcLowpassPhaseRad', [$frequencyHz, $r, $c]);
    }

    /**
     * Like rcLowpassPhaseRad, with lists of values and standard deviations. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassPhaseRadPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcLowpassPhaseRadPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcLowpassPhaseRad, with a Measured for each input; gives an Uncertain. Units: Hz, ohm, F -> rad. Valid input: frequency finite and not negative; r and c above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcLowpassPhaseRadU(Measured $frequencyHz, Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcLowpassPhaseRadU', [$frequencyHz, $r, $c]);
    }

    /**
     * Call rm_circuits_rc_pair_for_cutoff of the library. Units: Hz, series, F, F -> (ohm, F). Valid input: frequency above 0; 0 < c_min_f <= c_max_f <= 1e15. Returns a PartPair.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcPairForCutoff(float $frequencyHz, ESeries|string $series, float $cMinF, float $cMaxF): PartPair
    {
        return Native::call('rcPairForCutoff', [$frequencyHz, $series, $cMinF, $cMaxF]);
    }

    /**
     * Call rm_circuits_rc_time_constant of the library. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeConstant(float $r, float $c): float
    {
        return Native::call('rcTimeConstant', [$r, $c]);
    }

    /**
     * Like rcTimeConstant, with lists of values and standard deviations. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeConstantPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcTimeConstantPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcTimeConstant, with a Measured for each input; gives an Uncertain. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeConstantU(Measured $r, Measured $c): Uncertain
    {
        return Native::call('rcTimeConstantU', [$r, $c]);
    }

    /**
     * Call rm_circuits_rc_time_to_voltage of the library. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeToVoltage(float $vIn, float $r, float $c, float $vTarget): float
    {
        return Native::call('rcTimeToVoltage', [$vIn, $r, $c, $vTarget]);
    }

    /**
     * Like rcTimeToVoltage, with lists of values and standard deviations. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeToVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rcTimeToVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rcTimeToVoltage, with a Measured for each input; gives an Uncertain. Units: V, ohm, F, V -> s. Valid input: v_in not 0; r and c above 0; v_target between 0 (included) and v_in (not included). Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rcTimeToVoltageU(Measured $vIn, Measured $r, Measured $c, Measured $vTarget): Uncertain
    {
        return Native::call('rcTimeToVoltageU', [$vIn, $r, $c, $vTarget]);
    }

    /**
     * Call rm_circuits_reactance_capacitor of the library. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceCapacitor(float $frequencyHz, float $capacitanceF): float
    {
        return Native::call('reactanceCapacitor', [$frequencyHz, $capacitanceF]);
    }

    /**
     * Like reactanceCapacitor, with lists of values and standard deviations. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceCapacitorPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('reactanceCapacitorPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like reactanceCapacitor, with a Measured for each input; gives an Uncertain. Units: Hz, F -> ohm. Valid input: frequency and capacitance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceCapacitorU(Measured $frequencyHz, Measured $capacitanceF): Uncertain
    {
        return Native::call('reactanceCapacitorU', [$frequencyHz, $capacitanceF]);
    }

    /**
     * Call rm_circuits_reactance_inductor of the library. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceInductor(float $frequencyHz, float $inductanceH): float
    {
        return Native::call('reactanceInductor', [$frequencyHz, $inductanceH]);
    }

    /**
     * Like reactanceInductor, with lists of values and standard deviations. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceInductorPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('reactanceInductorPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like reactanceInductor, with a Measured for each input; gives an Uncertain. Units: Hz, H -> ohm. Valid input: frequency and inductance finite and not negative. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function reactanceInductorU(Measured $frequencyHz, Measured $inductanceH): Uncertain
    {
        return Native::call('reactanceInductorU', [$frequencyHz, $inductanceH]);
    }

    /**
     * Call rm_circuits_resistor_best_pair of the library. Units: ohm. Valid input: value finite, from 1e-12 to 1e15. Returns a ResistorPair.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorBestPair(float $value, ESeries|string $series): ResistorPair
    {
        return Native::call('resistorBestPair', [$value, $series]);
    }

    /**
     * Call rm_circuits_resistor_color_code of the library. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns a list of Color.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorColorCode(float $value, float $tolerancePercent, int $bands): array
    {
        return Native::call('resistorColorCode', [$value, $tolerancePercent, $bands]);
    }

    /**
     * Like resistorColorCode, with lists of values and standard deviations. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorColorCodePropagate(float $tolerancePercent, int $bands, array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('resistorColorCodePropagate', [$tolerancePercent, $bands, $values, $stdDevs, $correlation]);
    }

    /**
     * Like resistorColorCode, with a Measured for each input; gives an Uncertain. Units: ohm, percent. Valid input: value finite, 0.1 to 1e12, exactly digits times a multiplier; tolerance one of 0.1, 0.25, 0.5, 1, 2, 5, 10, 20; bands 3, 4 or 5. Returns a PartPair.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorColorCodeU(Measured $value, float $tolerancePercent, int $bands): PartPair
    {
        return Native::call('resistorColorCodeU', [$value, $tolerancePercent, $bands]);
    }

    /**
     * Call rm_circuits_resistor_from_colors of the library. Units: ohm, percent, ppm per kelvin. Valid input: 3 to 6 bands; each colour fits its place; sixth band brown, red, orange or yellow. Returns a ResistorColors.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorFromColors(array $bands): ResistorColors
    {
        return Native::call('resistorFromColors', [$bands]);
    }

    /**
     * Call rm_circuits_resistor_from_mark of the library. Units: ohm. Valid input: 3 or 4 characters, digits and at most one of R, K, M. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function resistorFromMark(string $text): float
    {
        return Native::call('resistorFromMark', [$text]);
    }

    /**
     * Call rm_circuits_rl_cutoff_hz of the library. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlCutoffHz(float $r, float $inductanceH): float
    {
        return Native::call('rlCutoffHz', [$r, $inductanceH]);
    }

    /**
     * Like rlCutoffHz, with lists of values and standard deviations. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlCutoffHzPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rlCutoffHzPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rlCutoffHz, with a Measured for each input; gives an Uncertain. Units: ohm, H -> Hz. Valid input: r and inductance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlCutoffHzU(Measured $r, Measured $inductanceH): Uncertain
    {
        return Native::call('rlCutoffHzU', [$r, $inductanceH]);
    }

    /**
     * Call rm_circuits_rl_time_constant of the library. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlTimeConstant(float $inductanceH, float $r): float
    {
        return Native::call('rlTimeConstant', [$inductanceH, $r]);
    }

    /**
     * Like rlTimeConstant, with lists of values and standard deviations. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlTimeConstantPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('rlTimeConstantPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like rlTimeConstant, with a Measured for each input; gives an Uncertain. Units: H, ohm -> s. Valid input: inductance and r finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function rlTimeConstantU(Measured $inductanceH, Measured $r): Uncertain
    {
        return Native::call('rlTimeConstantU', [$inductanceH, $r]);
    }

    /**
     * Call rm_circuits_series of the library. Units: ohm. Valid input: at least one value; each finite and not negative; sum finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function series(array $values): float
    {
        return Native::call('series', [$values]);
    }

    /**
     * Call rm_circuits_series_tolerance_percent of the library. Units: percent. Valid input: every Series but E3. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function seriesTolerancePercent(ESeries|string $series): float
    {
        return Native::call('seriesTolerancePercent', [$series]);
    }

    /**
     * Like series, with a Measured for each input; gives an Uncertain. Units: ohm. Valid input: at least one value; each finite and not negative; sum finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function seriesU(array $values): Uncertain
    {
        return Native::call('seriesU', [$values]);
    }

    /**
     * Call rm_circuits_timer_555_astable of the library. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns an Astable555.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555Astable(float $ra, float $rb, float $c): Astable555
    {
        return Native::call('timer555Astable', [$ra, $rb, $c]);
    }

    /**
     * Like timer555Astable, with lists of values and standard deviations. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555AstablePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('timer555AstablePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like timer555Astable, with a Measured for each input; gives an Uncertain. Units: ohm, ohm, F -> s (high, low, period), Hz, duty. Valid input: ra, rb and c finite and above 0. Returns a list of Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555AstableU(Measured $ra, Measured $rb, Measured $c): array
    {
        return Native::call('timer555AstableU', [$ra, $rb, $c]);
    }

    /**
     * Call rm_circuits_timer_555_monostable of the library. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555Monostable(float $r, float $c): float
    {
        return Native::call('timer555Monostable', [$r, $c]);
    }

    /**
     * Like timer555Monostable, with lists of values and standard deviations. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555MonostablePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('timer555MonostablePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like timer555Monostable, with a Measured for each input; gives an Uncertain. Units: ohm, F -> s. Valid input: r and c finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555MonostableU(Measured $r, Measured $c): Uncertain
    {
        return Native::call('timer555MonostableU', [$r, $c]);
    }

    /**
     * Call rm_circuits_timer_555_parts of the library. Units: Hz, none, series, F -> ohm, ohm. Valid input: frequency_hz and c above 0; duty above 1/2 and below 1. Returns a PartPair.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function timer555Parts(float $frequencyHz, float $duty, ESeries|string $series, float $c): PartPair
    {
        return Native::call('timer555Parts', [$frequencyHz, $duty, $series, $c]);
    }

    /**
     * Call rm_circuits_tolerance of the library. Units: value in any unit; percent in percent. Valid input: value finite; percent finite and not negative. Returns a Measured.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function tolerance(float $value, float $percent): Measured
    {
        return Native::call('tolerance', [$value, $percent]);
    }

    /**
     * Call rm_circuits_voltage_divider of the library. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDivider(float $vIn, float $rTop, float $rBottom): float
    {
        return Native::call('voltageDivider', [$vIn, $rTop, $rBottom]);
    }

    /**
     * Call rm_circuits_voltage_divider_loaded of the library. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDividerLoaded(float $vIn, float $rTop, float $rBottom, float $rLoad): float
    {
        return Native::call('voltageDividerLoaded', [$vIn, $rTop, $rBottom, $rLoad]);
    }

    /**
     * Like voltageDividerLoaded, with lists of values and standard deviations. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDividerLoadedPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('voltageDividerLoadedPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like voltageDividerLoaded, with a Measured for each input; gives an Uncertain. Units: V, ohm, ohm, ohm -> V. Valid input: v_in finite; r_top finite and not negative; r_bottom and r_load finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDividerLoadedU(Measured $vIn, Measured $rTop, Measured $rBottom, Measured $rLoad): Uncertain
    {
        return Native::call('voltageDividerLoadedU', [$vIn, $rTop, $rBottom, $rLoad]);
    }

    /**
     * Like voltageDivider, with lists of values and standard deviations. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDividerPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('voltageDividerPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like voltageDivider, with a Measured for each input; gives an Uncertain. Units: V, ohm, ohm -> V. Valid input: v_in finite; resistances finite, not negative, not both 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function voltageDividerU(Measured $vIn, Measured $rTop, Measured $rBottom): Uncertain
    {
        return Native::call('voltageDividerU', [$vIn, $rTop, $rBottom]);
    }

    /**
     * Call rm_circuits_watt_from_dbm of the library. Units: dBm -> W. Valid input: dbm finite; result finite. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wattFromDbm(float $dbm): float
    {
        return Native::call('wattFromDbm', [$dbm]);
    }

    /**
     * Like wattFromDbm, with lists of values and standard deviations. Units: dBm -> W. Valid input: dbm finite; result finite. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wattFromDbmPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('wattFromDbmPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like wattFromDbm, with a Measured for each input; gives an Uncertain. Units: dBm -> W. Valid input: dbm finite; result finite. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wattFromDbmU(Measured $dbm): Uncertain
    {
        return Native::call('wattFromDbmU', [$dbm]);
    }

    /**
     * Call rm_circuits_wheatstone_unknown of the library. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneUnknown(float $r1, float $r2, float $r3): float
    {
        return Native::call('wheatstoneUnknown', [$r1, $r2, $r3]);
    }

    /**
     * Like wheatstoneUnknown, with lists of values and standard deviations. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneUnknownPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('wheatstoneUnknownPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like wheatstoneUnknown, with a Measured for each input; gives an Uncertain. Units: ohm x3 -> ohm. Valid input: each resistance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneUnknownU(Measured $r1, Measured $r2, Measured $r3): Uncertain
    {
        return Native::call('wheatstoneUnknownU', [$r1, $r2, $r3]);
    }

    /**
     * Call rm_circuits_wheatstone_voltage of the library. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneVoltage(float $vIn, float $r1, float $r2, float $r3, float $r4): float
    {
        return Native::call('wheatstoneVoltage', [$vIn, $r1, $r2, $r3, $r4]);
    }

    /**
     * Like wheatstoneVoltage, with lists of values and standard deviations. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneVoltagePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('wheatstoneVoltagePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like wheatstoneVoltage, with a Measured for each input; gives an Uncertain. Units: V, ohm x4 -> V. Valid input: v_in finite; each resistance finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wheatstoneVoltageU(Measured $vIn, Measured $r1, Measured $r2, Measured $r3, Measured $r4): Uncertain
    {
        return Native::call('wheatstoneVoltageU', [$vIn, $r1, $r2, $r3, $r4]);
    }

    /**
     * Call rm_circuits_wire_resistance of the library. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns a float.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wireResistance(float $lengthM, float $areaM2, float $resistivityOhmM): float
    {
        return Native::call('wireResistance', [$lengthM, $areaM2, $resistivityOhmM]);
    }

    /**
     * Like wireResistance, with lists of values and standard deviations. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wireResistancePropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('wireResistancePropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like wireResistance, with a Measured for each input; gives an Uncertain. Units: m, m^2, ohm m -> ohm. Valid input: length and resistivity finite and not negative; area finite and above 0. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wireResistanceU(Measured $lengthM, Measured $areaM2, Measured $resistivityOhmM): Uncertain
    {
        return Native::call('wireResistanceU', [$lengthM, $areaM2, $resistivityOhmM]);
    }

    /**
     * Call rm_circuits_wire_voltage_drop of the library. Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W. Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply. Returns a WireVoltageDrop.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wireVoltageDrop(float $currentA, float $lengthM, float $areaMm2, float $resistivityOhmM, float $vSupply, int $circuit): WireVoltageDrop
    {
        return Native::call('wireVoltageDrop', [$currentA, $lengthM, $areaMm2, $resistivityOhmM, $vSupply, $circuit]);
    }

    /**
     * Like wireVoltageDrop, with a Measured for each input; gives an Uncertain. Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W. Valid input: current_a and length_m finite and not negative; area_mm2, resistivity_ohm_m and v_supply finite and above 0; the drop is less than v_supply. Returns an Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wireVoltageDropU(Measured $currentA, Measured $lengthM, Measured $areaMm2, Measured $resistivityOhmM, Measured $vSupply, int $circuit): Uncertain
    {
        return Native::call('wireVoltageDropU', [$currentA, $lengthM, $areaMm2, $resistivityOhmM, $vSupply, $circuit]);
    }

    /**
     * Call rm_circuits_wye_to_delta of the library. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of floats.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wyeToDelta(float $rA, float $rB, float $rC): array
    {
        return Native::call('wyeToDelta', [$rA, $rB, $rC]);
    }

    /**
     * Like wyeToDelta, with lists of values and standard deviations. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a Propagated.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wyeToDeltaPropagate(array $values, array $stdDevs, ?array $correlation = null): Propagated
    {
        return Native::call('wyeToDeltaPropagate', [$values, $stdDevs, $correlation]);
    }

    /**
     * Like wyeToDelta, with a Measured for each input; gives an Uncertain. Units: ohm x3 -> ohm x3. Valid input: each resistance finite and above 0. Returns a list of Uncertain.
     *
     * @throws CircuitsException when the library rejects an input
     */
    public static function wyeToDeltaU(Measured $rA, Measured $rB, Measured $rC): array
    {
        return Native::call('wyeToDeltaU', [$rA, $rB, $rC]);
    }
}
