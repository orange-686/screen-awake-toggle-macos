// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "屏幕常亮开关",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "ScreenAwakeToggle",
            targets: ["ScreenAwakeToggle"]
        )
    ],
    targets: [
        .executableTarget(
            name: "ScreenAwakeToggle",
            path: "Sources/ScreenAwakeToggle"
        )
    ]
)
