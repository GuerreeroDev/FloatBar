import PackageDescription

let package = Package(
    name: "FloatBar",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "FloatBar", path: "Sources/FloatBar")
    ]
)
