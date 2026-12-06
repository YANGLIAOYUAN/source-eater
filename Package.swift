// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SourceEaterCore",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "SourceEaterCore", targets: ["SourceEaterCore"])
    ],
    targets: [
        .target(
            name: "SourceEaterCore",
            path: "源食者",
            sources: [
                "Models/FamilyModels.swift",
                "Data/FamilyStore.swift"
            ]
        ),
        .testTarget(
            name: "SourceEaterCoreTests",
            dependencies: ["SourceEaterCore"],
            path: "Tests/SourceEaterCoreTests"
        )
    ]
)
