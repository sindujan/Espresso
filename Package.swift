// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Espresso",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "Espresso", targets: ["Espresso"]),
        .library(name: "EspressoCore", targets: ["EspressoCore"]),
    ],
    targets: [
        .target(
            name: "EspressoCore",
            linkerSettings: [.linkedFramework("IOKit")]
        ),
        .executableTarget(name: "Espresso", dependencies: ["EspressoCore"]),
        .testTarget(name: "EspressoCoreTests", dependencies: ["EspressoCore"]),
    ]
)
