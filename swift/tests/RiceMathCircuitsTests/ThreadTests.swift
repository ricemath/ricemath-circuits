import Foundation
import XCTest

@testable import RiceMathCircuits

private final class Collected: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [Double] = []

    func add(_ value: Double) {
        lock.lock()
        items.append(value)
        lock.unlock()
    }

    var all: [Double] {
        lock.lock()
        defer { lock.unlock() }
        return items
    }
}

final class ThreadTests: XCTestCase {
    func testFourThreadsGetTheSameAnswers() throws {
        let want = try rcCutoffHz(r: 10000.0, c: 1e-8)
        let wantError = Collected()
        let got = Collected()
        let group = DispatchGroup()
        for _ in 0..<4 {
            group.enter()
            let thread = Thread {
                for i in 0..<2000 {
                    if let value = try? rcCutoffHz(r: 10000.0, c: 1e-8) { got.add(value) }
                    if i % 100 == 0, (try? rcCutoffHz(r: -1.0, c: 1e-8)) == nil { wantError.add(1) }
                }
                group.leave()
            }
            thread.start()
        }
        XCTAssertEqual(group.wait(timeout: .now() + 30), .success)
        XCTAssertEqual(got.all.count, 8000)
        XCTAssertTrue(got.all.allSatisfy { $0 == want })
        XCTAssertEqual(wantError.all.count, 80)
    }
}
