// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Tubo",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Tubo",
            path: "Sources/Tubo"
        )
    ]
)
