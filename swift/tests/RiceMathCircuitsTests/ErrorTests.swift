import XCTest

@testable import RiceMathCircuits

final class ErrorTests: XCTestCase {
    func testAnInvalidInputGivesKindArgumentAndReason() {
        XCTAssertThrowsError(try rcCutoffHz(r: -1.0, c: 1e-8)) { error in
            guard let error = error as? CircuitsError else { return XCTFail("not a CircuitsError") }
            XCTAssertEqual(error.kind, .invalid)
            XCTAssertEqual(error.argument, "r")
            XCTAssertFalse(error.reason.isEmpty)
        }
    }

    func testAWrongLengthGivesKindLength() {
        XCTAssertThrowsError(
            try adcVoltagePropagate(code: 10, bits: 8, values: [1.0, 2.0], stdDevs: [0.1])
        ) { error in
            XCTAssertEqual((error as? CircuitsError)?.kind, .length)
            XCTAssertEqual((error as? CircuitsError)?.argument, "values")
        }
        XCTAssertThrowsError(
            try adcVoltagePropagate(
                code: 10, bits: 8, values: [1.0], stdDevs: [0.1], correlation: [[1.0, 0.0]])
        ) { XCTAssertEqual(($0 as? CircuitsError)?.kind, .length) }
    }

    func testAnEmptyListIsAnError() {
        XCTAssertThrowsError(try series(values: [])) { XCTAssertTrue($0 is CircuitsError) }
    }

    func testTheProgramGoesOnAfterAnError() throws {
        XCTAssertThrowsError(try rcCutoffHz(r: 0.0, c: 0.0))
        XCTAssertEqual(try rcCutoffHz(r: 10000.0, c: 1e-8), 1591.5494309189535, accuracy: 1e-9)
    }

    func testTheFloatFormAndTheDoubleFormAgree() throws {
        let d = try rcCutoffHz(r: 10000.0, c: 1e-8)
        let f = try rcCutoffHz(r: Float(10000.0), c: Float(1e-8))
        XCTAssertEqual(Double(f), d, accuracy: abs(d) * 1e-6)
        XCTAssertThrowsError(try rcCutoffHz(r: Float(-1.0), c: Float(1e-8)))
    }

    func testAResultWithAStandardDeviationAndItsWarning() throws {
        let u = try bandwidthHzUncertain(
            centerHz: Measured(value: 1000.0, stdDev: 10.0), q: Measured(value: 5.0, stdDev: 0.1))
        XCTAssertEqual(u.value, 200.0, accuracy: 1e-9)
        XCTAssertEqual(u.stdDev, 4.47213595499958, accuracy: 1e-9)
        XCTAssertEqual(u.warning, .clear)
    }

    func testColourBandsAndTheExactFraction() throws {
        XCTAssertEqual(
            try resistorColorCode(value: 4700.0, tolerancePercent: 5.0, bands: 4),
            [.yellow, .violet, .red, .gold])
        let r = try parallelExact(values: [2, 2])
        XCTAssertEqual(r.numerator, 1)
        XCTAssertEqual(r.denominator, 1)
    }
}
