// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CopyPath",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "CopyPath", targets: ["CopyPath"])
    ],
    targets: [
        .executableTarget(
            name: "CopyPath",
            path: "Sources/CopyPath"
        )
    ]
)
