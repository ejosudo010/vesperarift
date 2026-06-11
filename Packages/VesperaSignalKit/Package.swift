// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "VesperaSignalKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v10_15)
    ],
    products: [
        .library(
            name: "VesperaSignalKit",
            targets: ["VesperaSignalKit"]
        )
    ],
    targets: [
        .target(name: "VesperaSignalKit")
    ]
)
