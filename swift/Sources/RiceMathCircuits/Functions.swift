// DO NOT EDIT: this file is generated.
// Written by tools/gen_swift.py from capi/include/ricemath_circuits.h.

import CRiceMathCircuits

/// Call `rm_circuits_adc_code` of the C library.
/// Units: V, V, none -> code.
/// - Returns: UInt32.
/// - Throws: `CircuitsError` when the library rejects an input.
public func adcCode(vIn: Double, vRef: Double, bits: UInt32) throws -> UInt32 {
    var detail = rm_circuits_detail_t()
    var out0: UInt32 = 0
    let status = rm_circuits_adc_code(vIn, vRef, bits, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_adc_voltage` of the C library.
/// Units: code, V, none -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func adcVoltage(code: UInt32, vRef: Double, bits: UInt32) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_adc_voltage(code, vRef, bits, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `adcVoltage`: the library works in `Double`.
public func adcVoltage(code: UInt32, vRef: Float, bits: UInt32) throws -> Float {
    Float(try adcVoltage(code: code, vRef: Double(vRef), bits: bits))
}

/// Call `rm_circuits_adc_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func adcVoltagePropagate(code: UInt32, bits: UInt32, values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_adc_voltage_propagate(code, bits, values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_adc_voltage_u` of the C library.
/// Units: code, V, none -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func adcVoltageUncertain(code: UInt32, vRef: Measured, bits: UInt32) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_adc_voltage_u(code, vRef.c, bits, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_amplitude_ratio_from_db` of the C library.
/// Units: dB -> none.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func amplitudeRatioFromDb(db: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_amplitude_ratio_from_db(db, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `amplitudeRatioFromDb`: the library works in `Double`.
public func amplitudeRatioFromDb(db: Float) throws -> Float {
    Float(try amplitudeRatioFromDb(db: Double(db)))
}

/// Call `rm_circuits_amplitude_ratio_from_db_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func amplitudeRatioFromDbPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_amplitude_ratio_from_db_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_amplitude_ratio_from_db_u` of the C library.
/// Units: dB -> none.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func amplitudeRatioFromDbUncertain(db: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_amplitude_ratio_from_db_u(db.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_awg_area_mm2` of the C library.
/// Units: mm^2.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func awgAreaMm2(gauge: Int32) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_awg_area_mm2(gauge, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_awg_diameter_mm` of the C library.
/// Units: mm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func awgDiameterMm(gauge: Int32) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_awg_diameter_mm(gauge, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_awg_from_diameter_mm` of the C library.
/// Units: mm in, gauge number out.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func awgFromDiameterMm(diameterMm: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_awg_from_diameter_mm(diameterMm, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `awgFromDiameterMm`: the library works in `Double`.
public func awgFromDiameterMm(diameterMm: Float) throws -> Float {
    Float(try awgFromDiameterMm(diameterMm: Double(diameterMm)))
}

/// Call `rm_circuits_awg_from_diameter_mm_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func awgFromDiameterMmPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_awg_from_diameter_mm_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_awg_from_diameter_mm_u` of the C library.
/// Units: mm in, gauge number out.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func awgFromDiameterMmUncertain(diameterMm: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_awg_from_diameter_mm_u(diameterMm.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_bandwidth_hz` of the C library.
/// Units: Hz, number -> Hz.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func bandwidthHz(centerHz: Double, q: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_bandwidth_hz(centerHz, q, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `bandwidthHz`: the library works in `Double`.
public func bandwidthHz(centerHz: Float, q: Float) throws -> Float {
    Float(try bandwidthHz(centerHz: Double(centerHz), q: Double(q)))
}

/// Call `rm_circuits_bandwidth_hz_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func bandwidthHzPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_bandwidth_hz_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_bandwidth_hz_u` of the C library.
/// Units: Hz, number -> Hz.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func bandwidthHzUncertain(centerHz: Measured, q: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_bandwidth_hz_u(centerHz.c, q.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_battery_life_h` of the C library.
/// Units: Ah, A -> h.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func batteryLifeH(capacityAh: Double, currentA: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_battery_life_h(capacityAh, currentA, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `batteryLifeH`: the library works in `Double`.
public func batteryLifeH(capacityAh: Float, currentA: Float) throws -> Float {
    Float(try batteryLifeH(capacityAh: Double(capacityAh), currentA: Double(currentA)))
}

/// Call `rm_circuits_battery_life_h_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func batteryLifeHPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_battery_life_h_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_battery_life_h_u` of the C library.
/// Units: Ah, A -> h.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func batteryLifeHUncertain(capacityAh: Measured, currentA: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_battery_life_h_u(capacityAh.c, currentA.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_capacitor_energy_j` of the C library.
/// Units: F, V -> J.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorEnergyJ(capacitanceF: Double, voltage: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_capacitor_energy_j(capacitanceF, voltage, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `capacitorEnergyJ`: the library works in `Double`.
public func capacitorEnergyJ(capacitanceF: Float, voltage: Float) throws -> Float {
    Float(try capacitorEnergyJ(capacitanceF: Double(capacitanceF), voltage: Double(voltage)))
}

/// Call `rm_circuits_capacitor_energy_j_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorEnergyJPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_capacitor_energy_j_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_capacitor_energy_j_u` of the C library.
/// Units: F, V -> J.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorEnergyJUncertain(capacitanceF: Measured, voltage: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_capacitor_energy_j_u(capacitanceF.c, voltage.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_capacitor_from_mark` of the C library.
/// Units: picofarad.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorFromMark(text: String) throws -> Double {
    let c_text = Array(text.utf8)
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_capacitor_from_mark(c_text, c_text.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_capacitors_parallel` of the C library.
/// Units: farad.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorsParallel(values: [Double]) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_capacitors_parallel(values, values.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_capacitors_parallel_u` of the C library.
/// Units: farad.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorsParallelUncertain(values: [Measured]) throws -> Uncertain {
    let c_values = values.map { $0.c }
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_capacitors_parallel_u(c_values, c_values.count, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_capacitors_series` of the C library.
/// Units: farad.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorsSeries(values: [Double]) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_capacitors_series(values, values.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_capacitors_series_u` of the C library.
/// Units: farad.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func capacitorsSeriesUncertain(values: [Measured]) throws -> Uncertain {
    let c_values = values.map { $0.c }
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_capacitors_series_u(c_values, c_values.count, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_current_divider` of the C library.
/// Units: A, ohm, ohm -> A.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func currentDivider(iIn: Double, rBranch: Double, rOther: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_current_divider(iIn, rBranch, rOther, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `currentDivider`: the library works in `Double`.
public func currentDivider(iIn: Float, rBranch: Float, rOther: Float) throws -> Float {
    Float(try currentDivider(iIn: Double(iIn), rBranch: Double(rBranch), rOther: Double(rOther)))
}

/// Call `rm_circuits_current_divider_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func currentDividerPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_current_divider_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_current_divider_u` of the C library.
/// Units: A, ohm, ohm -> A.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func currentDividerUncertain(iIn: Measured, rBranch: Measured, rOther: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_current_divider_u(iIn.c, rBranch.c, rOther.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_db_from_amplitude_ratio` of the C library.
/// Units: none -> dB.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromAmplitudeRatio(ratio: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_db_from_amplitude_ratio(ratio, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `dbFromAmplitudeRatio`: the library works in `Double`.
public func dbFromAmplitudeRatio(ratio: Float) throws -> Float {
    Float(try dbFromAmplitudeRatio(ratio: Double(ratio)))
}

/// Call `rm_circuits_db_from_amplitude_ratio_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromAmplitudeRatioPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_db_from_amplitude_ratio_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_db_from_amplitude_ratio_u` of the C library.
/// Units: none -> dB.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromAmplitudeRatioUncertain(ratio: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_db_from_amplitude_ratio_u(ratio.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_db_from_power_ratio` of the C library.
/// Units: none -> dB.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromPowerRatio(ratio: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_db_from_power_ratio(ratio, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `dbFromPowerRatio`: the library works in `Double`.
public func dbFromPowerRatio(ratio: Float) throws -> Float {
    Float(try dbFromPowerRatio(ratio: Double(ratio)))
}

/// Call `rm_circuits_db_from_power_ratio_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromPowerRatioPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_db_from_power_ratio_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_db_from_power_ratio_u` of the C library.
/// Units: none -> dB.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbFromPowerRatioUncertain(ratio: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_db_from_power_ratio_u(ratio.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_dbm_from_watt` of the C library.
/// Units: W -> dBm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbmFromWatt(watt: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_dbm_from_watt(watt, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `dbmFromWatt`: the library works in `Double`.
public func dbmFromWatt(watt: Float) throws -> Float {
    Float(try dbmFromWatt(watt: Double(watt)))
}

/// Call `rm_circuits_dbm_from_watt_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbmFromWattPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_dbm_from_watt_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_dbm_from_watt_u` of the C library.
/// Units: W -> dBm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dbmFromWattUncertain(watt: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_dbm_from_watt_u(watt.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_delta_to_wye` of the C library.
/// Units: ohm x3 -> ohm x3.
/// - Returns: [Double].
/// - Throws: `CircuitsError` when the library rejects an input.
public func deltaToWye(rAb: Double, rBc: Double, rCa: Double) throws -> [Double] {
    var detail = rm_circuits_detail_t()
    var out0 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_delta_to_wye(rAb, rBc, rCa, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_delta_to_wye_propagate` of the C library.
/// - Returns: PropagatedSet.
/// - Throws: `CircuitsError` when the library rejects an input.
public func deltaToWyePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> PropagatedSet {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 3)
    var out1 = [Double](repeating: 0, count: 9)
    let status = rm_circuits_delta_to_wye_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PropagatedSet(results: out0.map(Uncertain.init), jacobian: out1)
}

/// Call `rm_circuits_delta_to_wye_u` of the C library.
/// Units: ohm x3 -> ohm x3.
/// - Returns: [Uncertain].
/// - Throws: `CircuitsError` when the library rejects an input.
public func deltaToWyeUncertain(rAb: Measured, rBc: Measured, rCa: Measured) throws -> [Uncertain] {
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 3)
    let status = rm_circuits_delta_to_wye_u(rAb.c, rBc.c, rCa.c, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Uncertain.init)
}

/// Call `rm_circuits_divider_best_pair` of the C library.
/// Units: ohm.
/// - Returns: PartPair.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dividerBestPair(ratio: Double, series: ESeries, totalMin: Double, totalMax: Double) throws -> PartPair {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    var out1: Double = 0
    let status = rm_circuits_divider_best_pair(ratio, series.rawValue, totalMin, totalMax, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PartPair(first: out0, second: out1)
}

/// Call `rm_circuits_divider_from_e_series` of the C library.
/// Units: V, V, series, ohm, ohm -> ohm (top), ohm (bottom), V, percent, A, W (top), W (bottom), ohm (source).
/// - Returns: DividerChoice.
/// - Throws: `CircuitsError` when the library rejects an input.
public func dividerFromESeries(vIn: Double, vOut: Double, series: ESeries, totalMin: Double, totalMax: Double) throws -> DividerChoice {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_divider_choice_t()
    let status = rm_circuits_divider_from_e_series(vIn, vOut, series.rawValue, totalMin, totalMax, &out0, &detail)
    try checkStatus(status, detail)
    return DividerChoice(out0)
}

/// Call `rm_circuits_e_series_above` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesAbove(value: Double, series: ESeries) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_e_series_above(value, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `eSeriesAbove`: the library works in `Double`.
public func eSeriesAbove(value: Float, series: ESeries) throws -> Float {
    Float(try eSeriesAbove(value: Double(value), series: series))
}

/// Call `rm_circuits_e_series_above_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesAbovePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil, series: ESeries) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_e_series_above_propagate(values, stdDevs, cCorrelation, series.rawValue, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_e_series_above_u` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesAboveUncertain(value: Measured, series: ESeries) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_e_series_above_u(value.c, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_e_series_below` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesBelow(value: Double, series: ESeries) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_e_series_below(value, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `eSeriesBelow`: the library works in `Double`.
public func eSeriesBelow(value: Float, series: ESeries) throws -> Float {
    Float(try eSeriesBelow(value: Double(value), series: series))
}

/// Call `rm_circuits_e_series_below_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesBelowPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil, series: ESeries) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_e_series_below_propagate(values, stdDevs, cCorrelation, series.rawValue, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_e_series_below_u` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesBelowUncertain(value: Measured, series: ESeries) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_e_series_below_u(value.c, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_e_series_values` of the C library.
/// Units: mantissa times 100 (no unit).
/// - Returns: [UInt16].
/// - Throws: `CircuitsError` when the library rejects an input.
public func eSeriesValues(series: ESeries) throws -> [UInt16] {
    var detail = rm_circuits_detail_t()
    var out0 = [UInt16](repeating: 0, count: 1024)
    var out0Needed = 0
    let status = rm_circuits_e_series_values(series.rawValue, &out0, out0.count, &out0Needed, &detail)
    try checkStatus(status, detail)
    return Array(out0.prefix(out0Needed))
}

/// Call `rm_circuits_identity` of the C library.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func identity(value: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_identity(value, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `identity`: the library works in `Double`.
public func identity(value: Float) throws -> Float {
    Float(try identity(value: Double(value)))
}

/// Call `rm_circuits_impedance_rlc_parallel` of the C library.
/// Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
/// - Returns: Impedance.
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcParallel(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double) throws -> Impedance {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_impedance_t()
    let status = rm_circuits_impedance_rlc_parallel(frequencyHz, r, inductanceH, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return Impedance(out0)
}

/// Call `rm_circuits_impedance_rlc_parallel_propagate` of the C library.
/// - Returns: PropagatedSet.
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcParallelPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> PropagatedSet {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 4)
    var out1 = [Double](repeating: 0, count: 16)
    let status = rm_circuits_impedance_rlc_parallel_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PropagatedSet(results: out0.map(Uncertain.init), jacobian: out1)
}

/// Call `rm_circuits_impedance_rlc_parallel_u` of the C library.
/// Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
/// - Returns: [Uncertain].
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcParallelUncertain(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured) throws -> [Uncertain] {
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 4)
    let status = rm_circuits_impedance_rlc_parallel_u(frequencyHz.c, r.c, inductanceH.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Uncertain.init)
}

/// Call `rm_circuits_impedance_rlc_series` of the C library.
/// Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
/// - Returns: Impedance.
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcSeries(frequencyHz: Double, r: Double, inductanceH: Double, capacitanceF: Double) throws -> Impedance {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_impedance_t()
    let status = rm_circuits_impedance_rlc_series(frequencyHz, r, inductanceH, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return Impedance(out0)
}

/// Call `rm_circuits_impedance_rlc_series_propagate` of the C library.
/// - Returns: PropagatedSet.
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcSeriesPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> PropagatedSet {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 4)
    var out1 = [Double](repeating: 0, count: 16)
    let status = rm_circuits_impedance_rlc_series_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PropagatedSet(results: out0.map(Uncertain.init), jacobian: out1)
}

/// Call `rm_circuits_impedance_rlc_series_u` of the C library.
/// Units: Hz, ohm, H, F -> ohm (real, imag, magnitude), rad (phase).
/// - Returns: [Uncertain].
/// - Throws: `CircuitsError` when the library rejects an input.
public func impedanceRlcSeriesUncertain(frequencyHz: Measured, r: Measured, inductanceH: Measured, capacitanceF: Measured) throws -> [Uncertain] {
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 4)
    let status = rm_circuits_impedance_rlc_series_u(frequencyHz.c, r.c, inductanceH.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Uncertain.init)
}

/// Call `rm_circuits_inductor_energy_j` of the C library.
/// Units: H, A -> J.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func inductorEnergyJ(inductanceH: Double, current: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_inductor_energy_j(inductanceH, current, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `inductorEnergyJ`: the library works in `Double`.
public func inductorEnergyJ(inductanceH: Float, current: Float) throws -> Float {
    Float(try inductorEnergyJ(inductanceH: Double(inductanceH), current: Double(current)))
}

/// Call `rm_circuits_inductor_energy_j_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func inductorEnergyJPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_inductor_energy_j_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_inductor_energy_j_u` of the C library.
/// Units: H, A -> J.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func inductorEnergyJUncertain(inductanceH: Measured, current: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_inductor_energy_j_u(inductanceH.c, current.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_is_e_series` of the C library.
/// Units: any unit.
/// - Returns: Bool.
/// - Throws: `CircuitsError` when the library rejects an input.
public func isESeries(value: Double, series: ESeries) throws -> Bool {
    var detail = rm_circuits_detail_t()
    var out0: Int32 = 0
    let status = rm_circuits_is_e_series(value, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return out0 != 0
}

/// Call `rm_circuits_lc_resonance_hz` of the C library.
/// Units: H, F -> Hz.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func lcResonanceHz(inductanceH: Double, capacitanceF: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_lc_resonance_hz(inductanceH, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `lcResonanceHz`: the library works in `Double`.
public func lcResonanceHz(inductanceH: Float, capacitanceF: Float) throws -> Float {
    Float(try lcResonanceHz(inductanceH: Double(inductanceH), capacitanceF: Double(capacitanceF)))
}

/// Call `rm_circuits_lc_resonance_hz_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func lcResonanceHzPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_lc_resonance_hz_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_lc_resonance_hz_u` of the C library.
/// Units: H, F -> Hz.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func lcResonanceHzUncertain(inductanceH: Measured, capacitanceF: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_lc_resonance_hz_u(inductanceH.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_led_resistor` of the C library.
/// Units: V, V, A -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistor(vSupply: Double, vForward: Double, currentA: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_led_resistor(vSupply, vForward, currentA, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `ledResistor`: the library works in `Double`.
public func ledResistor(vSupply: Float, vForward: Float, currentA: Float) throws -> Float {
    Float(try ledResistor(vSupply: Double(vSupply), vForward: Double(vForward), currentA: Double(currentA)))
}

/// Call `rm_circuits_led_resistor_from_e_series` of the C library.
/// Units: V, V, A, count, series -> ohm (exact, selected), A, W (resistor), W (LEDs), W (supply), ratio.
/// - Returns: LedResistorChoice.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorFromESeries(vSupply: Double, vForward: Double, currentA: Double, ledsInSeries: UInt32, series: ESeries) throws -> LedResistorChoice {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_led_resistor_choice_t()
    let status = rm_circuits_led_resistor_from_e_series(vSupply, vForward, currentA, ledsInSeries, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return LedResistorChoice(out0)
}

/// Call `rm_circuits_led_resistor_power_w` of the C library.
/// Units: V, V, A -> W.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorPowerW(vSupply: Double, vForward: Double, currentA: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_led_resistor_power_w(vSupply, vForward, currentA, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `ledResistorPowerW`: the library works in `Double`.
public func ledResistorPowerW(vSupply: Float, vForward: Float, currentA: Float) throws -> Float {
    Float(try ledResistorPowerW(vSupply: Double(vSupply), vForward: Double(vForward), currentA: Double(currentA)))
}

/// Call `rm_circuits_led_resistor_power_w_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorPowerWPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_led_resistor_power_w_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_led_resistor_power_w_u` of the C library.
/// Units: V, V, A -> W.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorPowerWUncertain(vSupply: Measured, vForward: Measured, currentA: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_led_resistor_power_w_u(vSupply.c, vForward.c, currentA.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_led_resistor_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_led_resistor_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_led_resistor_u` of the C library.
/// Units: V, V, A -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ledResistorUncertain(vSupply: Measured, vForward: Measured, currentA: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_led_resistor_u(vSupply.c, vForward.c, currentA.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_nearest_e_series` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func nearestESeries(value: Double, series: ESeries) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_nearest_e_series(value, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `nearestESeries`: the library works in `Double`.
public func nearestESeries(value: Float, series: ESeries) throws -> Float {
    Float(try nearestESeries(value: Double(value), series: series))
}

/// Call `rm_circuits_nearest_e_series_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func nearestESeriesPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil, series: ESeries) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_nearest_e_series_propagate(values, stdDevs, cCorrelation, series.rawValue, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_nearest_e_series_u` of the C library.
/// Units: any unit of the part (ohm, farad, ...).
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func nearestESeriesUncertain(value: Measured, series: ESeries) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_nearest_e_series_u(value.c, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_ohms_law_current` of the C library.
/// Units: V, ohm -> A.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawCurrent(voltage: Double, resistance: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_ohms_law_current(voltage, resistance, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `ohmsLawCurrent`: the library works in `Double`.
public func ohmsLawCurrent(voltage: Float, resistance: Float) throws -> Float {
    Float(try ohmsLawCurrent(voltage: Double(voltage), resistance: Double(resistance)))
}

/// Call `rm_circuits_ohms_law_current_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawCurrentPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_ohms_law_current_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_ohms_law_current_u` of the C library.
/// Units: V, ohm -> A.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawCurrentUncertain(voltage: Measured, resistance: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_ohms_law_current_u(voltage.c, resistance.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_ohms_law_resistance` of the C library.
/// Units: V, A -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawResistance(voltage: Double, current: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_ohms_law_resistance(voltage, current, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `ohmsLawResistance`: the library works in `Double`.
public func ohmsLawResistance(voltage: Float, current: Float) throws -> Float {
    Float(try ohmsLawResistance(voltage: Double(voltage), current: Double(current)))
}

/// Call `rm_circuits_ohms_law_resistance_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawResistancePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_ohms_law_resistance_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_ohms_law_resistance_u` of the C library.
/// Units: V, A -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawResistanceUncertain(voltage: Measured, current: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_ohms_law_resistance_u(voltage.c, current.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_ohms_law_voltage` of the C library.
/// Units: A, ohm -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawVoltage(current: Double, resistance: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_ohms_law_voltage(current, resistance, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `ohmsLawVoltage`: the library works in `Double`.
public func ohmsLawVoltage(current: Float, resistance: Float) throws -> Float {
    Float(try ohmsLawVoltage(current: Double(current), resistance: Double(resistance)))
}

/// Call `rm_circuits_ohms_law_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_ohms_law_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_ohms_law_voltage_u` of the C library.
/// Units: A, ohm -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func ohmsLawVoltageUncertain(current: Measured, resistance: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_ohms_law_voltage_u(current.c, resistance.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_opamp_bandwidth_hz` of the C library.
/// Units: Hz, none -> Hz.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampBandwidthHz(gainBandwidthHz: Double, noiseGain: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_opamp_bandwidth_hz(gainBandwidthHz, noiseGain, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `opampBandwidthHz`: the library works in `Double`.
public func opampBandwidthHz(gainBandwidthHz: Float, noiseGain: Float) throws -> Float {
    Float(try opampBandwidthHz(gainBandwidthHz: Double(gainBandwidthHz), noiseGain: Double(noiseGain)))
}

/// Call `rm_circuits_opamp_bandwidth_hz_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampBandwidthHzPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_opamp_bandwidth_hz_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_opamp_bandwidth_hz_u` of the C library.
/// Units: Hz, none -> Hz.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampBandwidthHzUncertain(gainBandwidthHz: Measured, noiseGain: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_opamp_bandwidth_hz_u(gainBandwidthHz.c, noiseGain.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_opamp_gain_inverting` of the C library.
/// Units: ohm, ohm -> none.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainInverting(rF: Double, rIn: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_opamp_gain_inverting(rF, rIn, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `opampGainInverting`: the library works in `Double`.
public func opampGainInverting(rF: Float, rIn: Float) throws -> Float {
    Float(try opampGainInverting(rF: Double(rF), rIn: Double(rIn)))
}

/// Call `rm_circuits_opamp_gain_inverting_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainInvertingPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_opamp_gain_inverting_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_opamp_gain_inverting_u` of the C library.
/// Units: ohm, ohm -> none.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainInvertingUncertain(rF: Measured, rIn: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_opamp_gain_inverting_u(rF.c, rIn.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_opamp_gain_noninverting` of the C library.
/// Units: ohm, ohm -> none.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainNoninverting(rF: Double, rG: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_opamp_gain_noninverting(rF, rG, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `opampGainNoninverting`: the library works in `Double`.
public func opampGainNoninverting(rF: Float, rG: Float) throws -> Float {
    Float(try opampGainNoninverting(rF: Double(rF), rG: Double(rG)))
}

/// Call `rm_circuits_opamp_gain_noninverting_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainNoninvertingPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_opamp_gain_noninverting_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_opamp_gain_noninverting_u` of the C library.
/// Units: ohm, ohm -> none.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampGainNoninvertingUncertain(rF: Measured, rG: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_opamp_gain_noninverting_u(rF.c, rG.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_opamp_output_difference` of the C library.
/// Units: none, V, V -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampOutputDifference(gain: Double, vPlus: Double, vMinus: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_opamp_output_difference(gain, vPlus, vMinus, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `opampOutputDifference`: the library works in `Double`.
public func opampOutputDifference(gain: Float, vPlus: Float, vMinus: Float) throws -> Float {
    Float(try opampOutputDifference(gain: Double(gain), vPlus: Double(vPlus), vMinus: Double(vMinus)))
}

/// Call `rm_circuits_opamp_output_difference_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampOutputDifferencePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_opamp_output_difference_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_opamp_output_difference_u` of the C library.
/// Units: none, V, V -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func opampOutputDifferenceUncertain(gain: Measured, vPlus: Measured, vMinus: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_opamp_output_difference_u(gain.c, vPlus.c, vMinus.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_parallel` of the C library.
/// Units: ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func parallel(values: [Double]) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_parallel(values, values.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_parallel_exact` of the C library.
/// Units: any unit of the integers -> (numerator, denominator).
/// - Returns: Fraction.
/// - Throws: `CircuitsError` when the library rejects an input.
public func parallelExact(values: [UInt64]) throws -> Fraction {
    var detail = rm_circuits_detail_t()
    var out0: UInt64 = 0
    var out1: UInt64 = 0
    let status = rm_circuits_parallel_exact(values, values.count, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Fraction(numerator: out0, denominator: out1)
}

/// Call `rm_circuits_parallel_u` of the C library.
/// Units: ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func parallelUncertain(values: [Measured]) throws -> Uncertain {
    let c_values = values.map { $0.c }
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_parallel_u(c_values, c_values.count, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_power_from_current` of the C library.
/// Units: A, ohm -> W.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromCurrent(current: Double, resistance: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_power_from_current(current, resistance, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `powerFromCurrent`: the library works in `Double`.
public func powerFromCurrent(current: Float, resistance: Float) throws -> Float {
    Float(try powerFromCurrent(current: Double(current), resistance: Double(resistance)))
}

/// Call `rm_circuits_power_from_current_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromCurrentPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_power_from_current_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_power_from_current_u` of the C library.
/// Units: A, ohm -> W.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromCurrentUncertain(current: Measured, resistance: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_power_from_current_u(current.c, resistance.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_power_from_voltage` of the C library.
/// Units: V, ohm -> W.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromVoltage(voltage: Double, resistance: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_power_from_voltage(voltage, resistance, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `powerFromVoltage`: the library works in `Double`.
public func powerFromVoltage(voltage: Float, resistance: Float) throws -> Float {
    Float(try powerFromVoltage(voltage: Double(voltage), resistance: Double(resistance)))
}

/// Call `rm_circuits_power_from_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_power_from_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_power_from_voltage_u` of the C library.
/// Units: V, ohm -> W.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerFromVoltageUncertain(voltage: Measured, resistance: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_power_from_voltage_u(voltage.c, resistance.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_power_ratio_from_db` of the C library.
/// Units: dB -> none.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerRatioFromDb(db: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_power_ratio_from_db(db, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `powerRatioFromDb`: the library works in `Double`.
public func powerRatioFromDb(db: Float) throws -> Float {
    Float(try powerRatioFromDb(db: Double(db)))
}

/// Call `rm_circuits_power_ratio_from_db_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerRatioFromDbPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_power_ratio_from_db_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_power_ratio_from_db_u` of the C library.
/// Units: dB -> none.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func powerRatioFromDbUncertain(db: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_power_ratio_from_db_u(db.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_quality_factor_parallel` of the C library.
/// Units: ohm, H, F -> number.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorParallel(r: Double, inductanceH: Double, capacitanceF: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_quality_factor_parallel(r, inductanceH, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `qualityFactorParallel`: the library works in `Double`.
public func qualityFactorParallel(r: Float, inductanceH: Float, capacitanceF: Float) throws -> Float {
    Float(try qualityFactorParallel(r: Double(r), inductanceH: Double(inductanceH), capacitanceF: Double(capacitanceF)))
}

/// Call `rm_circuits_quality_factor_parallel_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorParallelPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_quality_factor_parallel_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_quality_factor_parallel_u` of the C library.
/// Units: ohm, H, F -> number.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorParallelUncertain(r: Measured, inductanceH: Measured, capacitanceF: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_quality_factor_parallel_u(r.c, inductanceH.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_quality_factor_series` of the C library.
/// Units: ohm, H, F -> number.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorSeries(r: Double, inductanceH: Double, capacitanceF: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_quality_factor_series(r, inductanceH, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `qualityFactorSeries`: the library works in `Double`.
public func qualityFactorSeries(r: Float, inductanceH: Float, capacitanceF: Float) throws -> Float {
    Float(try qualityFactorSeries(r: Double(r), inductanceH: Double(inductanceH), capacitanceF: Double(capacitanceF)))
}

/// Call `rm_circuits_quality_factor_series_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorSeriesPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_quality_factor_series_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_quality_factor_series_u` of the C library.
/// Units: ohm, H, F -> number.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func qualityFactorSeriesUncertain(r: Measured, inductanceH: Measured, capacitanceF: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_quality_factor_series_u(r.c, inductanceH.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_charge_voltage` of the C library.
/// Units: V, ohm, F, s -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcChargeVoltage(vIn: Double, r: Double, c: Double, timeS: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_charge_voltage(vIn, r, c, timeS, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcChargeVoltage`: the library works in `Double`.
public func rcChargeVoltage(vIn: Float, r: Float, c: Float, timeS: Float) throws -> Float {
    Float(try rcChargeVoltage(vIn: Double(vIn), r: Double(r), c: Double(c), timeS: Double(timeS)))
}

/// Call `rm_circuits_rc_charge_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcChargeVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 4)
    let status = rm_circuits_rc_charge_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_charge_voltage_u` of the C library.
/// Units: V, ohm, F, s -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcChargeVoltageUncertain(vIn: Measured, r: Measured, c: Measured, timeS: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_charge_voltage_u(vIn.c, r.c, c.c, timeS.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_cutoff_hz` of the C library.
/// Units: ohm, F -> Hz.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcCutoffHz(r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_cutoff_hz(r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcCutoffHz`: the library works in `Double`.
public func rcCutoffHz(r: Float, c: Float) throws -> Float {
    Float(try rcCutoffHz(r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_cutoff_hz_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcCutoffHzPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_rc_cutoff_hz_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_cutoff_hz_u` of the C library.
/// Units: ohm, F -> Hz.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcCutoffHzUncertain(r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_cutoff_hz_u(r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_discharge_voltage` of the C library.
/// Units: V, ohm, F, s -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcDischargeVoltage(vStart: Double, r: Double, c: Double, timeS: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_discharge_voltage(vStart, r, c, timeS, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcDischargeVoltage`: the library works in `Double`.
public func rcDischargeVoltage(vStart: Float, r: Float, c: Float, timeS: Float) throws -> Float {
    Float(try rcDischargeVoltage(vStart: Double(vStart), r: Double(r), c: Double(c), timeS: Double(timeS)))
}

/// Call `rm_circuits_rc_discharge_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcDischargeVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 4)
    let status = rm_circuits_rc_discharge_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_discharge_voltage_u` of the C library.
/// Units: V, ohm, F, s -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcDischargeVoltageUncertain(vStart: Measured, r: Measured, c: Measured, timeS: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_discharge_voltage_u(vStart.c, r.c, c.c, timeS.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_highpass_gain` of the C library.
/// Units: Hz, ohm, F -> number.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassGain(frequencyHz: Double, r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_highpass_gain(frequencyHz, r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcHighpassGain`: the library works in `Double`.
public func rcHighpassGain(frequencyHz: Float, r: Float, c: Float) throws -> Float {
    Float(try rcHighpassGain(frequencyHz: Double(frequencyHz), r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_highpass_gain_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassGainPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_rc_highpass_gain_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_highpass_gain_u` of the C library.
/// Units: Hz, ohm, F -> number.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassGainUncertain(frequencyHz: Measured, r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_highpass_gain_u(frequencyHz.c, r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_highpass_phase_rad` of the C library.
/// Units: Hz, ohm, F -> rad.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassPhaseRad(frequencyHz: Double, r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_highpass_phase_rad(frequencyHz, r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcHighpassPhaseRad`: the library works in `Double`.
public func rcHighpassPhaseRad(frequencyHz: Float, r: Float, c: Float) throws -> Float {
    Float(try rcHighpassPhaseRad(frequencyHz: Double(frequencyHz), r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_highpass_phase_rad_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassPhaseRadPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_rc_highpass_phase_rad_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_highpass_phase_rad_u` of the C library.
/// Units: Hz, ohm, F -> rad.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcHighpassPhaseRadUncertain(frequencyHz: Measured, r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_highpass_phase_rad_u(frequencyHz.c, r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_lowpass_gain` of the C library.
/// Units: Hz, ohm, F -> number.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassGain(frequencyHz: Double, r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_lowpass_gain(frequencyHz, r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcLowpassGain`: the library works in `Double`.
public func rcLowpassGain(frequencyHz: Float, r: Float, c: Float) throws -> Float {
    Float(try rcLowpassGain(frequencyHz: Double(frequencyHz), r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_lowpass_gain_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassGainPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_rc_lowpass_gain_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_lowpass_gain_u` of the C library.
/// Units: Hz, ohm, F -> number.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassGainUncertain(frequencyHz: Measured, r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_lowpass_gain_u(frequencyHz.c, r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_lowpass_phase_rad` of the C library.
/// Units: Hz, ohm, F -> rad.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassPhaseRad(frequencyHz: Double, r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_lowpass_phase_rad(frequencyHz, r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcLowpassPhaseRad`: the library works in `Double`.
public func rcLowpassPhaseRad(frequencyHz: Float, r: Float, c: Float) throws -> Float {
    Float(try rcLowpassPhaseRad(frequencyHz: Double(frequencyHz), r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_lowpass_phase_rad_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassPhaseRadPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_rc_lowpass_phase_rad_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_lowpass_phase_rad_u` of the C library.
/// Units: Hz, ohm, F -> rad.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcLowpassPhaseRadUncertain(frequencyHz: Measured, r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_lowpass_phase_rad_u(frequencyHz.c, r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_pair_for_cutoff` of the C library.
/// Units: Hz, series, F, F -> (ohm, F).
/// - Returns: PartPair.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcPairForCutoff(frequencyHz: Double, series: ESeries, cMinF: Double, cMaxF: Double) throws -> PartPair {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    var out1: Double = 0
    let status = rm_circuits_rc_pair_for_cutoff(frequencyHz, series.rawValue, cMinF, cMaxF, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PartPair(first: out0, second: out1)
}

/// Call `rm_circuits_rc_time_constant` of the C library.
/// Units: ohm, F -> s.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeConstant(r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_time_constant(r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcTimeConstant`: the library works in `Double`.
public func rcTimeConstant(r: Float, c: Float) throws -> Float {
    Float(try rcTimeConstant(r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_rc_time_constant_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeConstantPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_rc_time_constant_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_time_constant_u` of the C library.
/// Units: ohm, F -> s.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeConstantUncertain(r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_time_constant_u(r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rc_time_to_voltage` of the C library.
/// Units: V, ohm, F, V -> s.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeToVoltage(vIn: Double, r: Double, c: Double, vTarget: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rc_time_to_voltage(vIn, r, c, vTarget, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rcTimeToVoltage`: the library works in `Double`.
public func rcTimeToVoltage(vIn: Float, r: Float, c: Float, vTarget: Float) throws -> Float {
    Float(try rcTimeToVoltage(vIn: Double(vIn), r: Double(r), c: Double(c), vTarget: Double(vTarget)))
}

/// Call `rm_circuits_rc_time_to_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeToVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 4)
    let status = rm_circuits_rc_time_to_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rc_time_to_voltage_u` of the C library.
/// Units: V, ohm, F, V -> s.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rcTimeToVoltageUncertain(vIn: Measured, r: Measured, c: Measured, vTarget: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rc_time_to_voltage_u(vIn.c, r.c, c.c, vTarget.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_reactance_capacitor` of the C library.
/// Units: Hz, F -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceCapacitor(frequencyHz: Double, capacitanceF: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_reactance_capacitor(frequencyHz, capacitanceF, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `reactanceCapacitor`: the library works in `Double`.
public func reactanceCapacitor(frequencyHz: Float, capacitanceF: Float) throws -> Float {
    Float(try reactanceCapacitor(frequencyHz: Double(frequencyHz), capacitanceF: Double(capacitanceF)))
}

/// Call `rm_circuits_reactance_capacitor_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceCapacitorPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_reactance_capacitor_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_reactance_capacitor_u` of the C library.
/// Units: Hz, F -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceCapacitorUncertain(frequencyHz: Measured, capacitanceF: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_reactance_capacitor_u(frequencyHz.c, capacitanceF.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_reactance_inductor` of the C library.
/// Units: Hz, H -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceInductor(frequencyHz: Double, inductanceH: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_reactance_inductor(frequencyHz, inductanceH, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `reactanceInductor`: the library works in `Double`.
public func reactanceInductor(frequencyHz: Float, inductanceH: Float) throws -> Float {
    Float(try reactanceInductor(frequencyHz: Double(frequencyHz), inductanceH: Double(inductanceH)))
}

/// Call `rm_circuits_reactance_inductor_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceInductorPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_reactance_inductor_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_reactance_inductor_u` of the C library.
/// Units: Hz, H -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func reactanceInductorUncertain(frequencyHz: Measured, inductanceH: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_reactance_inductor_u(frequencyHz.c, inductanceH.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_resistor_best_pair` of the C library.
/// Units: ohm.
/// - Returns: ResistorPair.
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorBestPair(value: Double, series: ESeries) throws -> ResistorPair {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_pair_t()
    let status = rm_circuits_resistor_best_pair(value, series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return ResistorPair(out0)
}

/// Call `rm_circuits_resistor_color_code` of the C library.
/// Units: ohm, percent.
/// - Returns: [Color].
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorColorCode(value: Double, tolerancePercent: Double, bands: Int) throws -> [Color] {
    var detail = rm_circuits_detail_t()
    var out0 = [Int32](repeating: 0, count: max(bands, 0))
    let status = rm_circuits_resistor_color_code(value, tolerancePercent, bands, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Color.init(code:))
}

/// Call `rm_circuits_resistor_color_code_propagate` of the C library.
/// - Returns: ColorCodePropagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorColorCodePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil, tolerancePercent: Double, bands: Int) throws -> ColorCodePropagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = [Int32](repeating: 0, count: max(bands, 0))
    var out1 = rm_circuits_uncertain_t()
    var out2 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_resistor_color_code_propagate(values, stdDevs, cCorrelation, tolerancePercent, bands, &out0, &out1, &out2, &detail)
    try checkStatus(status, detail)
    return ColorCodePropagated(colors: out0.map(Color.init(code:)), result: Uncertain(out1), gradient: out2)
}

/// Call `rm_circuits_resistor_color_code_u` of the C library.
/// Units: ohm, percent.
/// - Returns: ColorCodeUncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorColorCodeUncertain(value: Measured, tolerancePercent: Double, bands: Int) throws -> ColorCodeUncertain {
    var detail = rm_circuits_detail_t()
    var out0 = [Int32](repeating: 0, count: max(bands, 0))
    var out1 = rm_circuits_uncertain_t()
    let status = rm_circuits_resistor_color_code_u(value.c, tolerancePercent, bands, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return ColorCodeUncertain(colors: out0.map(Color.init(code:)), result: Uncertain(out1))
}

/// Call `rm_circuits_resistor_from_colors` of the C library.
/// Units: ohm, percent, ppm per kelvin.
/// - Returns: ResistorColors.
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorFromColors(bands: [Color]) throws -> ResistorColors {
    let c_bands = bands.map { $0.rawValue }
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_resistor_colors_t()
    let status = rm_circuits_resistor_from_colors(c_bands, c_bands.count, &out0, &detail)
    try checkStatus(status, detail)
    return ResistorColors(out0)
}

/// Call `rm_circuits_resistor_from_mark` of the C library.
/// Units: ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func resistorFromMark(text: String) throws -> Double {
    let c_text = Array(text.utf8)
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_resistor_from_mark(c_text, c_text.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_rl_cutoff_hz` of the C library.
/// Units: ohm, H -> Hz.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlCutoffHz(r: Double, inductanceH: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rl_cutoff_hz(r, inductanceH, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rlCutoffHz`: the library works in `Double`.
public func rlCutoffHz(r: Float, inductanceH: Float) throws -> Float {
    Float(try rlCutoffHz(r: Double(r), inductanceH: Double(inductanceH)))
}

/// Call `rm_circuits_rl_cutoff_hz_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlCutoffHzPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_rl_cutoff_hz_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rl_cutoff_hz_u` of the C library.
/// Units: ohm, H -> Hz.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlCutoffHzUncertain(r: Measured, inductanceH: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rl_cutoff_hz_u(r.c, inductanceH.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_rl_time_constant` of the C library.
/// Units: H, ohm -> s.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlTimeConstant(inductanceH: Double, r: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_rl_time_constant(inductanceH, r, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `rlTimeConstant`: the library works in `Double`.
public func rlTimeConstant(inductanceH: Float, r: Float) throws -> Float {
    Float(try rlTimeConstant(inductanceH: Double(inductanceH), r: Double(r)))
}

/// Call `rm_circuits_rl_time_constant_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlTimeConstantPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_rl_time_constant_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_rl_time_constant_u` of the C library.
/// Units: H, ohm -> s.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func rlTimeConstantUncertain(inductanceH: Measured, r: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_rl_time_constant_u(inductanceH.c, r.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_series` of the C library.
/// Units: ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func series(values: [Double]) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_series(values, values.count, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_series_tolerance_percent` of the C library.
/// Units: percent.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func seriesTolerancePercent(series: ESeries) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_series_tolerance_percent(series.rawValue, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_series_u` of the C library.
/// Units: ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func seriesUncertain(values: [Measured]) throws -> Uncertain {
    let c_values = values.map { $0.c }
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_series_u(c_values, c_values.count, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_timer_555_astable` of the C library.
/// Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
/// - Returns: Astable555.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555Astable(ra: Double, rb: Double, c: Double) throws -> Astable555 {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_astable555_t()
    let status = rm_circuits_timer_555_astable(ra, rb, c, &out0, &detail)
    try checkStatus(status, detail)
    return Astable555(out0)
}

/// Call `rm_circuits_timer_555_astable_propagate` of the C library.
/// - Returns: PropagatedSet.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555AstablePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> PropagatedSet {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 5)
    var out1 = [Double](repeating: 0, count: 15)
    let status = rm_circuits_timer_555_astable_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PropagatedSet(results: out0.map(Uncertain.init), jacobian: out1)
}

/// Call `rm_circuits_timer_555_astable_u` of the C library.
/// Units: ohm, ohm, F -> s (high, low, period), Hz, duty.
/// - Returns: [Uncertain].
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555AstableUncertain(ra: Measured, rb: Measured, c: Measured) throws -> [Uncertain] {
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 5)
    let status = rm_circuits_timer_555_astable_u(ra.c, rb.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Uncertain.init)
}

/// Call `rm_circuits_timer_555_monostable` of the C library.
/// Units: ohm, F -> s.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555Monostable(r: Double, c: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_timer_555_monostable(r, c, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `timer555Monostable`: the library works in `Double`.
public func timer555Monostable(r: Float, c: Float) throws -> Float {
    Float(try timer555Monostable(r: Double(r), c: Double(c)))
}

/// Call `rm_circuits_timer_555_monostable_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555MonostablePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 2, "values")
    try requireCount(stdDevs, 2, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 2)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 2)
    let status = rm_circuits_timer_555_monostable_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_timer_555_monostable_u` of the C library.
/// Units: ohm, F -> s.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555MonostableUncertain(r: Measured, c: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_timer_555_monostable_u(r.c, c.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_timer_555_parts` of the C library.
/// Units: Hz, none, series, F -> ohm, ohm.
/// - Returns: PartPair.
/// - Throws: `CircuitsError` when the library rejects an input.
public func timer555Parts(frequencyHz: Double, duty: Double, series: ESeries, c: Double) throws -> PartPair {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    var out1: Double = 0
    let status = rm_circuits_timer_555_parts(frequencyHz, duty, series.rawValue, c, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PartPair(first: out0, second: out1)
}

/// Call `rm_circuits_tolerance` of the C library.
/// Units: value in any unit; percent in percent.
/// - Returns: Measured.
/// - Throws: `CircuitsError` when the library rejects an input.
public func tolerance(value: Double, percent: Double) throws -> Measured {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_measured_t()
    let status = rm_circuits_tolerance(value, percent, &out0, &detail)
    try checkStatus(status, detail)
    return Measured(out0)
}

/// Call `rm_circuits_voltage_divider` of the C library.
/// Units: V, ohm, ohm -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDivider(vIn: Double, rTop: Double, rBottom: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_voltage_divider(vIn, rTop, rBottom, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `voltageDivider`: the library works in `Double`.
public func voltageDivider(vIn: Float, rTop: Float, rBottom: Float) throws -> Float {
    Float(try voltageDivider(vIn: Double(vIn), rTop: Double(rTop), rBottom: Double(rBottom)))
}

/// Call `rm_circuits_voltage_divider_loaded` of the C library.
/// Units: V, ohm, ohm, ohm -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDividerLoaded(vIn: Double, rTop: Double, rBottom: Double, rLoad: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_voltage_divider_loaded(vIn, rTop, rBottom, rLoad, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `voltageDividerLoaded`: the library works in `Double`.
public func voltageDividerLoaded(vIn: Float, rTop: Float, rBottom: Float, rLoad: Float) throws -> Float {
    Float(try voltageDividerLoaded(vIn: Double(vIn), rTop: Double(rTop), rBottom: Double(rBottom), rLoad: Double(rLoad)))
}

/// Call `rm_circuits_voltage_divider_loaded_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDividerLoadedPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 4, "values")
    try requireCount(stdDevs, 4, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 4)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 4)
    let status = rm_circuits_voltage_divider_loaded_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_voltage_divider_loaded_u` of the C library.
/// Units: V, ohm, ohm, ohm -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDividerLoadedUncertain(vIn: Measured, rTop: Measured, rBottom: Measured, rLoad: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_voltage_divider_loaded_u(vIn.c, rTop.c, rBottom.c, rLoad.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_voltage_divider_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDividerPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_voltage_divider_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_voltage_divider_u` of the C library.
/// Units: V, ohm, ohm -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func voltageDividerUncertain(vIn: Measured, rTop: Measured, rBottom: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_voltage_divider_u(vIn.c, rTop.c, rBottom.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_watt_from_dbm` of the C library.
/// Units: dBm -> W.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wattFromDbm(dbm: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_watt_from_dbm(dbm, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `wattFromDbm`: the library works in `Double`.
public func wattFromDbm(dbm: Float) throws -> Float {
    Float(try wattFromDbm(dbm: Double(dbm)))
}

/// Call `rm_circuits_watt_from_dbm_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wattFromDbmPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 1, "values")
    try requireCount(stdDevs, 1, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 1)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 1)
    let status = rm_circuits_watt_from_dbm_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_watt_from_dbm_u` of the C library.
/// Units: dBm -> W.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wattFromDbmUncertain(dbm: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_watt_from_dbm_u(dbm.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_wheatstone_unknown` of the C library.
/// Units: ohm x3 -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneUnknown(r1: Double, r2: Double, r3: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_wheatstone_unknown(r1, r2, r3, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `wheatstoneUnknown`: the library works in `Double`.
public func wheatstoneUnknown(r1: Float, r2: Float, r3: Float) throws -> Float {
    Float(try wheatstoneUnknown(r1: Double(r1), r2: Double(r2), r3: Double(r3)))
}

/// Call `rm_circuits_wheatstone_unknown_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneUnknownPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_wheatstone_unknown_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_wheatstone_unknown_u` of the C library.
/// Units: ohm x3 -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneUnknownUncertain(r1: Measured, r2: Measured, r3: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_wheatstone_unknown_u(r1.c, r2.c, r3.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_wheatstone_voltage` of the C library.
/// Units: V, ohm x4 -> V.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneVoltage(vIn: Double, r1: Double, r2: Double, r3: Double, r4: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_wheatstone_voltage(vIn, r1, r2, r3, r4, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `wheatstoneVoltage`: the library works in `Double`.
public func wheatstoneVoltage(vIn: Float, r1: Float, r2: Float, r3: Float, r4: Float) throws -> Float {
    Float(try wheatstoneVoltage(vIn: Double(vIn), r1: Double(r1), r2: Double(r2), r3: Double(r3), r4: Double(r4)))
}

/// Call `rm_circuits_wheatstone_voltage_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneVoltagePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 5, "values")
    try requireCount(stdDevs, 5, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 5)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 5)
    let status = rm_circuits_wheatstone_voltage_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_wheatstone_voltage_u` of the C library.
/// Units: V, ohm x4 -> V.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wheatstoneVoltageUncertain(vIn: Measured, r1: Measured, r2: Measured, r3: Measured, r4: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_wheatstone_voltage_u(vIn.c, r1.c, r2.c, r3.c, r4.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_wire_resistance` of the C library.
/// Units: m, m^2, ohm m -> ohm.
/// - Returns: Double.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wireResistance(lengthM: Double, areaM2: Double, resistivityOhmM: Double) throws -> Double {
    var detail = rm_circuits_detail_t()
    var out0: Double = 0
    let status = rm_circuits_wire_resistance(lengthM, areaM2, resistivityOhmM, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// The `Float` form of `wireResistance`: the library works in `Double`.
public func wireResistance(lengthM: Float, areaM2: Float, resistivityOhmM: Float) throws -> Float {
    Float(try wireResistance(lengthM: Double(lengthM), areaM2: Double(areaM2), resistivityOhmM: Double(resistivityOhmM)))
}

/// Call `rm_circuits_wire_resistance_propagate` of the C library.
/// - Returns: Propagated.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wireResistancePropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> Propagated {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    var out1 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_wire_resistance_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return Propagated(result: Uncertain(out0), gradient: out1)
}

/// Call `rm_circuits_wire_resistance_u` of the C library.
/// Units: m, m^2, ohm m -> ohm.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wireResistanceUncertain(lengthM: Measured, areaM2: Measured, resistivityOhmM: Measured) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_wire_resistance_u(lengthM.c, areaM2.c, resistivityOhmM.c, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_wire_voltage_drop` of the C library.
/// Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
/// - Returns: WireVoltageDrop.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wireVoltageDrop(currentA: Double, lengthM: Double, areaMm2: Double, resistivityOhmM: Double, vSupply: Double, circuit: Int32) throws -> WireVoltageDrop {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_wire_voltage_drop_t()
    let status = rm_circuits_wire_voltage_drop(currentA, lengthM, areaMm2, resistivityOhmM, vSupply, circuit, &out0, &detail)
    try checkStatus(status, detail)
    return WireVoltageDrop(out0)
}

/// Call `rm_circuits_wire_voltage_drop_u` of the C library.
/// Units: A, m (one way), mm^2, ohm m, V -> ohm, V, percent, V, W.
/// - Returns: Uncertain.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wireVoltageDropUncertain(currentA: Measured, lengthM: Measured, areaMm2: Measured, resistivityOhmM: Measured, vSupply: Measured, circuit: Int32) throws -> Uncertain {
    var detail = rm_circuits_detail_t()
    var out0 = rm_circuits_uncertain_t()
    let status = rm_circuits_wire_voltage_drop_u(currentA.c, lengthM.c, areaMm2.c, resistivityOhmM.c, vSupply.c, circuit, &out0, &detail)
    try checkStatus(status, detail)
    return Uncertain(out0)
}

/// Call `rm_circuits_wye_to_delta` of the C library.
/// Units: ohm x3 -> ohm x3.
/// - Returns: [Double].
/// - Throws: `CircuitsError` when the library rejects an input.
public func wyeToDelta(rA: Double, rB: Double, rC: Double) throws -> [Double] {
    var detail = rm_circuits_detail_t()
    var out0 = [Double](repeating: 0, count: 3)
    let status = rm_circuits_wye_to_delta(rA, rB, rC, &out0, &detail)
    try checkStatus(status, detail)
    return out0
}

/// Call `rm_circuits_wye_to_delta_propagate` of the C library.
/// - Returns: PropagatedSet.
/// - Throws: `CircuitsError` when the library rejects an input.
public func wyeToDeltaPropagate(values: [Double], stdDevs: [Double], correlation: [[Double]]? = nil) throws -> PropagatedSet {
    try requireCount(values, 3, "values")
    try requireCount(stdDevs, 3, "stdDevs")
    let cCorrelation = try flatCorrelation(correlation, 3)
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 3)
    var out1 = [Double](repeating: 0, count: 9)
    let status = rm_circuits_wye_to_delta_propagate(values, stdDevs, cCorrelation, &out0, &out1, &detail)
    try checkStatus(status, detail)
    return PropagatedSet(results: out0.map(Uncertain.init), jacobian: out1)
}

/// Call `rm_circuits_wye_to_delta_u` of the C library.
/// Units: ohm x3 -> ohm x3.
/// - Returns: [Uncertain].
/// - Throws: `CircuitsError` when the library rejects an input.
public func wyeToDeltaUncertain(rA: Measured, rB: Measured, rC: Measured) throws -> [Uncertain] {
    var detail = rm_circuits_detail_t()
    var out0 = [rm_circuits_uncertain_t](repeating: rm_circuits_uncertain_t(), count: 3)
    let status = rm_circuits_wye_to_delta_u(rA.c, rB.c, rC.c, &out0, &detail)
    try checkStatus(status, detail)
    return out0.map(Uncertain.init)
}
