// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "qkill",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "qkill", targets: ["QKill"])
    ],
    targets: [
        .executableTarget(
            name: "QKill"
        ),
        .testTarget(
            name: "QKillTests",
            dependencies: ["QKill"]
        )
    ]
)
