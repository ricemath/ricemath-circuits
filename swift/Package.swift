// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "RiceMathCircuits",
    products: [
        .library(name: "RiceMathCircuits", targets: ["RiceMathCircuits"]),
        .executable(name: "RiceMathCircuitsExample", targets: ["RiceMathCircuitsExample"]),
    ],
    targets: [
        .systemLibrary(name: "CRiceMathCircuits", path: "Sources/CRiceMathCircuits"),
        .target(name: "RiceMathCircuits", dependencies: ["CRiceMathCircuits"]),
        .executableTarget(
            name: "RiceMathCircuitsExample", dependencies: ["RiceMathCircuits"]),
        .testTarget(
            name: "RiceMathCircuitsTests",
            dependencies: ["RiceMathCircuits"],
            path: "tests/RiceMathCircuitsTests"),
    ],
    swiftLanguageModes: [.v6]
)
