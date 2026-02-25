// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "GhostScreen",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "GhostScreen",
            targets: ["GhostScreen"]
        )
    ],
    targets: [
        .target(
            name: "GhostScreen",
            path: "Sources/GhostScreen"
        ),
        .testTarget(
            name: "GhostScreenTests",
            dependencies: ["GhostScreen"],
            path: "Tests/GhostScreenTests"
        )
    ]
)
