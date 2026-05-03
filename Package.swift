// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SuffixPolishingStudio",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "SuffixPolishingCore",
            targets: ["SuffixPolishingCore"]
        ),
        .executable(
            name: "SuffixPolishingStudio",
            targets: ["SuffixPolishingStudio"]
        )
    ],
    targets: [
        .target(
            name: "SuffixPolishingCore"
        ),
        .executableTarget(
            name: "SuffixPolishingStudio",
            dependencies: ["SuffixPolishingCore"]
        ),
        .testTarget(
            name: "SuffixPolishingCoreTests",
            dependencies: ["SuffixPolishingCore"]
        )
    ]
)
