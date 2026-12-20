// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MyMacPilot",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MyMacPilot", targets: ["MyMacPilot"])
    ],
    targets: [
        .executableTarget(
            name: "MyMacPilot",
            path: "Sources/MyMacPilot"
        )
    ]
)
