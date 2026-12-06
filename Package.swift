// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FloatBar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "FloatBar", path: "Sources/FloatBar")
    ]
)
