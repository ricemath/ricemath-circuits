import XCTest

@testable import RiceMathCircuits

/// Replays the fixtures of tests/data (written by the generators of tools/oracle) at 1e-12.
final class ReplayTests: XCTestCase {
    static let tolerance = 1e-12
    static let floatTolerance = 1e-6

    func rows() throws -> [[String]] {
        let dir = repositoryRoot().appendingPathComponent("tests/data")
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path)
            .filter { $0.hasSuffix(".tsv") }.sorted()
        XCTAssertFalse(files.isEmpty, "tests/data has no .tsv file")
        var out: [[String]] = []
        for file in files {
            let text = try String(contentsOf: dir.appendingPathComponent(file), encoding: .utf8)
            for line in text.split(separator: "\n", omittingEmptySubsequences: true) where !line.hasPrefix("#") {
                out.append(line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init))
            }
        }
        return out
    }

    func testReplayOfTheFixtures() throws {
        var replayed = 0
        var floats = 0
        var other = 0
        var names = Set<String>()
        for f in try rows() {
            switch f[0] {
            case "fn":
                let input = numbers(f[2])
                guard let entry = replayTable[f[1]], entry.arity == input.count else { continue }
                let got = try entry.double(input)
                let want = numbers(f[3])
                XCTAssertEqual(got.count, want.count, "\(f[1]): output count")
                for (i, w) in want.enumerated() where i < got.count {
                    XCTAssertTrue(relativeClose(got[i], w, Self.tolerance), "\(f[1]) output \(i): got \(got[i]), want \(w)")
                }
                names.insert(f[1])
                replayed += 1
                if let float = entry.float {
                    // The Float form rounds the inputs to Float, so compare it with the Double form
                    // at the same rounded inputs.
                    let rounded = input.map { Double(Float($0)) }
                    let reference = try entry.double(rounded)
                    let small = try float(rounded)
                    XCTAssertEqual(small.count, reference.count, "\(f[1]): float output count")
                    for (i, w) in reference.enumerated() where i < small.count {
                        XCTAssertTrue(relativeClose(small[i], w, Self.floatTolerance), "\(f[1]) float output \(i): got \(small[i]), want \(w)")
                    }
                    floats += 1
                }
            case "exact":
                let values = f[1].split(separator: " ").compactMap { UInt64($0) }
                let r = try parallelExact(values: values)
                XCTAssertEqual(String(r.numerator), f[2], "exact \(f[1])")
                XCTAssertEqual(String(r.denominator), f[3], "exact \(f[1])")
                names.insert("parallel_exact")
                other += 1
            case "slice" where f[1] == "series" || f[1] == "parallel":
                let input = numbers(f[2])
                let got = f[1] == "series" ? try series(values: input) : try parallel(values: input)
                XCTAssertTrue(relativeClose(got, Double(f[3]) ?? .nan, Self.tolerance), "slice \(f[1])")
                names.insert(f[1])
                other += 1
            case "divider":
                guard let s = seriesNamed(f[1]) else { return XCTFail("series \(f[1])") }
                let p = try dividerBestPair(ratio: Double(f[2]) ?? 0, series: s, totalMin: Double(f[3]) ?? 0, totalMax: Double(f[4]) ?? 0)
                XCTAssertEqual(p.first, Double(f[5]), "divider \(f[1]) \(f[2])")
                XCTAssertEqual(p.second, Double(f[6]), "divider \(f[1]) \(f[2])")
                names.insert("divider_best_pair")
                other += 1
            case "pair" where ["single", "series", "parallel"].contains(f[3]):
                guard let s = seriesNamed(f[1]) else { return XCTFail("series \(f[1])") }
                let p = try resistorBestPair(value: Double(f[2]) ?? 0, series: s)
                XCTAssertEqual("\(p.kind)", f[3], "pair kind \(f[2])")
                names.insert("resistor_best_pair")
                other += 1
            default:
                continue
            }
        }
        XCTAssertGreaterThanOrEqual(replayed, 100, "only \(replayed) fixture rows replayed")
        XCTAssertGreaterThanOrEqual(other, 50, "only \(other) other fixture rows replayed")
        XCTAssertGreaterThan(floats, 0, "no row was replayed in float")
        let header = headerFunctions(try readText("capi/include/ricemath_circuits.h"))
        for name in header.map({ String($0.dropFirst("rm_circuits_".count)) }) where !names.contains(name) {
            let reason = name.hasSuffix("_u") || name.hasSuffix("_propagate")
                ? "the fixtures hold the plain form only"
                : "no fixture row calls it with numbers only"
            print("NO REPLAY DATA: \(name): \(reason)")
        }
        print("ReplayTests: \(replayed) fn rows (\(floats) also in float), \(other) other rows")
    }
}
