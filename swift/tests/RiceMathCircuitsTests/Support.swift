import Foundation
import XCTest

@testable import RiceMathCircuits

/// One function of the replay table: the call in `Double` and, when there is one, in `Float`.
struct Replay {
    let arity: Int
    let double: @Sendable ([Double]) throws -> [Double]
    let float: (@Sendable ([Double]) throws -> [Double])?
}

/// A result that is a list of numbers for the comparison (the same as the Java replay).
protocol Flat { var flat: [Double] { get } }

extension Double: Flat { var flat: [Double] { [self] } }
extension Float: Flat { var flat: [Double] { [Double(self)] } }
extension UInt32: Flat { var flat: [Double] { [Double(self)] } }
extension UInt64: Flat { var flat: [Double] { [Double(self)] } }
extension Bool: Flat { var flat: [Double] { [] } }
extension Array: Flat where Element: Flat { var flat: [Double] { flatMap { $0.flat } } }
extension Color: Flat { var flat: [Double] { [] } }
extension Uncertain: Flat { var flat: [Double] { [value, stdDev] } }
extension Measured: Flat { var flat: [Double] { [value, stdDev] } }
extension Astable555: Flat {
    var flat: [Double] { [timeHighS, timeLowS, periodS, frequencyHz, duty] }
}
extension LedResistorChoice: Flat {
    var flat: [Double] {
        [exactOhm, resistorOhm, realCurrentA, resistorPowerW, ledPowerW, supplyPowerW, efficiency]
    }
}
extension DividerChoice: Flat {
    var flat: [Double] {
        [rTop, rBottom, realVOut, errorPercent, currentA, powerTopW, powerBottomW,
         sourceResistanceOhm]
    }
}
extension WireVoltageDrop: Flat {
    var flat: [Double] { [resistanceOhm, dropV, dropPercent, loadVoltageV, lossW] }
}
extension Impedance: Flat { var flat: [Double] { [real, imag, magnitude, phaseRad] } }
extension ResistorPair: Flat { var flat: [Double] { [first, second, value] } }
extension ResistorColors: Flat {
    var flat: [Double] { [value, tolerancePercent] + (tempCoeffPpm.map { [$0] } ?? []) }
}

func flat<T: Flat>(_ value: T) -> [Double] { value.flat }

/// Convert a number of a data file to the integer type of a parameter.
func int<T: FixedWidthInteger>(_ value: Double) -> T { T(exactly: value) ?? 0 }

/// The root of the repository, found from this file.
func repositoryRoot(file: StaticString = #filePath) -> URL {
    var url = URL(fileURLWithPath: "\(file)")
    while url.path != "/" {
        url.deleteLastPathComponent()
        if FileManager.default.fileExists(atPath: url.appendingPathComponent("capi/include/ricemath_circuits.h").path) {
            return url
        }
    }
    return URL(fileURLWithPath: "/")
}

func readText(_ relative: String) throws -> String {
    try String(contentsOf: repositoryRoot().appendingPathComponent(relative), encoding: .utf8)
}

/// The names of the functions that a C header declares.
func headerFunctions(_ header: String) -> [String] {
    header.split(separator: "\n").compactMap { line in
        guard line.hasPrefix("int32_t rm_circuits_"), let paren = line.firstIndex(of: "(") else {
            return nil
        }
        return String(line[line.index(line.startIndex, offsetBy: 8)..<paren])
    }
}

/// The Swift name of a C function.
func swiftName(_ cName: String) -> String {
    var base = String(cName.dropFirst("rm_circuits_".count))
    var suffix = ""
    if base.hasSuffix("_u") {
        base.removeLast(2)
        suffix = "Uncertain"
    }
    let parts = base.split(separator: "_").map(String.init)
    return parts[0] + parts.dropFirst().map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined() + suffix
}

func relativeClose(_ got: Double, _ want: Double, _ tolerance: Double) -> Bool {
    abs(got - want) <= tolerance * max(abs(want), Double.leastNonzeroMagnitude)
}

func numbers(_ text: String) -> [Double] {
    text.split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap { Double($0) }
}

func seriesNamed(_ name: String) -> ESeries? {
    ["E3": .e3, "E6": .e6, "E12": .e12, "E24": .e24, "E48": .e48, "E96": .e96, "E192": .e192][name]
}
