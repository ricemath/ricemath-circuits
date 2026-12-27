import XCTest
@testable import RiceMathCircuits

final class SmokeTests: XCTestCase {
    func testCutoff() throws {
        XCTAssertEqual(try rcCutoffHz(r: 10000.0, c: 1e-8), 1591.5494309189535, accuracy: 1e-9)
    }
}
