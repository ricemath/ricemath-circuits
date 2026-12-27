import XCTest

final class CoverageTests: XCTestCase {
    /// The functions that have no call in the wrapper and no line in the list of exceptions.
    static func missing(header: [String], wrapper: String, excluded: Set<String>) -> [String] {
        header.filter { !wrapper.contains("\($0)(") && !excluded.contains($0) }
    }

    static func excludedNames(_ text: String) throws -> Set<String> {
        var names = Set<String>()
        for line in text.split(separator: "\n") where !line.hasPrefix("#") && !line.isEmpty {
            let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
            XCTAssertEqual(fields.count, 2, "not-in-this-package.tsv: need function, tab, reason: \(line)")
            XCTAssertFalse(fields.last?.isEmpty ?? true, "no reason for \(line)")
            names.insert(String(fields[0]))
        }
        return names
    }

    func testEveryFunctionOfTheHeaderHasACallOrAReason() throws {
        let header = headerFunctions(try readText("capi/include/ricemath_circuits.h"))
        XCTAssertFalse(header.isEmpty, "the header has no function")
        let wrapper = try readText("swift/Sources/RiceMathCircuits/Functions.swift")
        let excluded = try Self.excludedNames(try readText("swift/not-in-this-package.tsv"))
        for name in excluded {
            XCTAssertTrue(header.contains(name), "not-in-this-package.tsv names \(name): not in the header")
        }
        let missing = Self.missing(header: header, wrapper: wrapper, excluded: excluded)
        XCTAssertEqual(missing, [], "no Swift call and no reason for: \(missing.joined(separator: ", "))")
    }

    func testAFunctionWithNoCallIsNamed() throws {
        let header = ["rm_circuits_alpha", "rm_circuits_beta", "rm_circuits_gamma"]
        let wrapper = "let s = rm_circuits_alpha(1)"
        XCTAssertEqual(
            Self.missing(header: header, wrapper: wrapper, excluded: ["rm_circuits_gamma"]),
            ["rm_circuits_beta"])
        XCTAssertEqual(
            Self.missing(header: header, wrapper: wrapper, excluded: []),
            ["rm_circuits_beta", "rm_circuits_gamma"])
    }

    func testEveryFunctionIsOnThePage() throws {
        let header = headerFunctions(try readText("capi/include/ricemath_circuits.h"))
        let page = try readText("swift/README.md")
        let excluded = try Self.excludedNames(try readText("swift/not-in-this-package.tsv"))
        for name in header where !excluded.contains(name) {
            XCTAssertTrue(page.contains("`\(swiftName(name))`"), "the page has no line for \(name)")
        }
        XCTAssertFalse(page.contains("<!-- package: in preparation -->"))
    }

    func testTheGeneratedFilesSayDoNotEdit() throws {
        for file in ["Types.swift", "Functions.swift"] {
            let text = try readText("swift/Sources/RiceMathCircuits/\(file)")
            XCTAssertTrue(text.split(separator: "\n").prefix(3).contains { $0.contains("DO NOT EDIT") }, file)
        }
    }

    func testTheManifestHasNoUnsafeFlags() throws {
        XCTAssertFalse(try readText("swift/Package.swift").contains("unsafeFlags"))
    }
}
