// DO NOT EDIT: this file is generated.
// Written by tools/gen_swift.py from capi/include/ricemath_circuits.h.

import CRiceMathCircuits

/// The kind of an error of the library.
public enum CircuitsErrorKind: Int32, Sendable, Equatable {
    /// An input is not valid.
    case invalid = 1
    /// A length is wrong.
    case length = 2
    /// A number does not fit.
    case overflow = 3
    /// A required value is missing.
    case null = 4
    /// The library has a fault.
    case `internal` = 5
}

/// The error of every function: the kind, the name of the argument and the reason.
public struct CircuitsError: Error, Sendable, Equatable {
    /// The kind of the error.
    public let kind: CircuitsErrorKind
    /// The name of the argument that was rejected (may be empty).
    public let argument: String
    /// The reason, in plain words.
    public let reason: String

    /// Make an error.
    public init(kind: CircuitsErrorKind, argument: String, reason: String) {
        self.kind = kind
        self.argument = argument
        self.reason = reason
    }
}

extension CircuitsError: CustomStringConvertible {
    /// The kind, the argument and the reason in one line.
    public var description: String { "\(kind) \(argument) \(reason)" }
}

/// A series of standard values (the order of the C library).
public enum ESeries: Int32, Sendable, CaseIterable {
    case e3 = 0, e6, e12, e24, e48, e96, e192
}

/// The colour of a resistor band (the order of the C library).
public enum Color: Int32, Sendable, CaseIterable {
    case black = 0, brown, red, orange, yellow, green, blue, violet, grey, white, gold, silver
    case noBand

    init(code: Int32) { self = Color(rawValue: code) ?? .noBand }
}

/// The warning of an uncertain result.
public enum Warning: Int32, Sendable {
    /// No warning.
    case clear = 0
    /// An input is near a limit of the valid range.
    case nearLimit = 1
    /// An input is outside the range of the calibration.
    case outsideCalibration = 2
}

/// How a pair of parts is joined.
public enum PairKind: Int32, Sendable {
    /// One part.
    case single = 0
    /// Two parts in series.
    case series = 1
    /// Two parts in parallel.
    case parallel = 2
}

/// A value with its standard deviation.
public struct Measured: Sendable, Equatable {
    /// The value.
    public let value: Double
    /// The standard deviation of the value.
    public let stdDev: Double

    /// Make a value with a standard deviation.
    public init(value: Double, stdDev: Double) {
        self.value = value
        self.stdDev = stdDev
    }

    init(_ c: rm_circuits_measured_t) { self.init(value: c.value, stdDev: c.std_dev) }

    var c: rm_circuits_measured_t { rm_circuits_measured_t(value: value, std_dev: stdDev) }
}

/// A result with its standard deviation and a warning.
public struct Uncertain: Sendable, Equatable {
    /// The value.
    public let value: Double
    /// The standard deviation of the value.
    public let stdDev: Double
    /// The warning.
    public let warning: Warning

    init(_ c: rm_circuits_uncertain_t) {
        value = c.value
        stdDev = c.std_dev
        warning = Warning(rawValue: c.warning) ?? .clear
    }
}

/// A result with its standard deviation and the gradient of the inputs.
public struct Propagated: Sendable, Equatable {
    /// The result.
    public let result: Uncertain
    /// The derivative of the result for each input.
    public let gradient: [Double]
}

/// Several results with their standard deviations and the Jacobian matrix (row by row).
public struct PropagatedSet: Sendable, Equatable {
    /// The results.
    public let results: [Uncertain]
    /// The derivatives, row by row.
    public let jacobian: [Double]
}

/// The colour bands and the result with its standard deviation.
public struct ColorCodeUncertain: Sendable, Equatable {
    /// The colour bands.
    public let colors: [Color]
    /// The result.
    public let result: Uncertain
}

/// The colour bands, the result with its standard deviation and the gradient.
public struct ColorCodePropagated: Sendable, Equatable {
    /// The colour bands.
    public let colors: [Color]
    /// The result.
    public let result: Uncertain
    /// The derivative of the result for the input.
    public let gradient: [Double]
}

/// Two part values.
public struct PartPair: Sendable, Equatable {
    /// The first value.
    public let first: Double
    /// The second value.
    public let second: Double
}

/// An exact fraction of two unsigned 64-bit integers.
public struct Fraction: Sendable, Equatable {
    /// The numerator.
    public let numerator: UInt64
    /// The denominator.
    public let denominator: UInt64
}

/// The times and the frequency of a 555 timer in astable mode.
public struct Astable555: Sendable, Equatable {
    public let timeHighS: Double
    public let timeLowS: Double
    public let periodS: Double
    public let frequencyHz: Double
    public let duty: Double

    init(_ c: rm_circuits_astable555_t) {
        timeHighS = c.time_high_s
        timeLowS = c.time_low_s
        periodS = c.period_s
        frequencyHz = c.frequency_hz
        duty = c.duty
    }
}

/// The resistor chosen for an LED, with the power values.
public struct LedResistorChoice: Sendable, Equatable {
    public let exactOhm: Double
    public let resistorOhm: Double
    public let realCurrentA: Double
    public let resistorPowerW: Double
    public let ledPowerW: Double
    public let supplyPowerW: Double
    public let efficiency: Double

    init(_ c: rm_circuits_led_resistor_choice_t) {
        exactOhm = c.exact_ohm
        resistorOhm = c.resistor_ohm
        realCurrentA = c.real_current_a
        resistorPowerW = c.resistor_power_w
        ledPowerW = c.led_power_w
        supplyPowerW = c.supply_power_w
        efficiency = c.efficiency
    }
}

/// The two resistors chosen for a voltage divider, with the real output.
public struct DividerChoice: Sendable, Equatable {
    public let rTop: Double
    public let rBottom: Double
    public let realVOut: Double
    public let errorPercent: Double
    public let currentA: Double
    public let powerTopW: Double
    public let powerBottomW: Double
    public let sourceResistanceOhm: Double

    init(_ c: rm_circuits_divider_choice_t) {
        rTop = c.r_top
        rBottom = c.r_bottom
        realVOut = c.real_v_out
        errorPercent = c.error_percent
        currentA = c.current_a
        powerTopW = c.power_top_w
        powerBottomW = c.power_bottom_w
        sourceResistanceOhm = c.source_resistance_ohm
    }
}

/// The voltage drop of a wire.
public struct WireVoltageDrop: Sendable, Equatable {
    public let resistanceOhm: Double
    public let dropV: Double
    public let dropPercent: Double
    public let loadVoltageV: Double
    public let lossW: Double

    init(_ c: rm_circuits_wire_voltage_drop_t) {
        resistanceOhm = c.resistance_ohm
        dropV = c.drop_v
        dropPercent = c.drop_percent
        loadVoltageV = c.load_voltage_v
        lossW = c.loss_w
    }
}

/// A complex impedance.
public struct Impedance: Sendable, Equatable {
    public let real: Double
    public let imag: Double
    public let magnitude: Double
    public let phaseRad: Double

    init(_ c: rm_circuits_impedance_t) {
        real = c.real
        imag = c.imag
        magnitude = c.magnitude
        phaseRad = c.phase_rad
    }
}

/// The best way to make a resistance from one or two standard parts.
public struct ResistorPair: Sendable, Equatable {
    public let kind: PairKind
    public let first: Double
    public let second: Double
    public let value: Double

    init(_ c: rm_circuits_pair_t) {
        kind = PairKind(rawValue: c.kind) ?? .single
        first = c.first
        second = c.second
        value = c.value
    }
}

/// The value read from the colour bands of a resistor.
public struct ResistorColors: Sendable, Equatable {
    public let value: Double
    public let tolerancePercent: Double
    /// The temperature coefficient in ppm per kelvin (only with 6 bands).
    public let tempCoeffPpm: Double?

    init(_ c: rm_circuits_resistor_colors_t) {
        value = c.value
        tolerancePercent = c.tolerance_percent
        tempCoeffPpm = c.has_temp_coeff != 0 ? c.temp_coeff_ppm : nil
    }
}

func text<T>(of field: T) -> String {
    withUnsafeBytes(of: field) { raw in String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self) }
}

func checkStatus(_ status: Int32, _ detail: rm_circuits_detail_t) throws {
    if status == 0 { return }
    let kind = CircuitsErrorKind(rawValue: status) ?? .internal
    throw CircuitsError(
        kind: kind, argument: text(of: detail.argument), reason: text(of: detail.reason))
}

func requireCount(_ values: [Double], _ count: Int, _ name: String) throws {
    if values.count != count {
        throw CircuitsError(
            kind: .length, argument: name, reason: "needs \(count) numbers, has \(values.count)")
    }
}

func flatCorrelation(_ rows: [[Double]]?, _ count: Int) throws -> [Double]? {
    guard let rows else { return nil }
    if rows.count != count || rows.contains(where: { $0.count != count }) {
        throw CircuitsError(
            kind: .length, argument: "correlation",
            reason: "needs \(count) rows of \(count) numbers")
    }
    return rows.flatMap { $0 }
}
