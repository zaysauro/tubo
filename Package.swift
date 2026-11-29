// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Tubo",
    platforms: [.macOS("15.0")],
    targets: [
        .executableTarget(
            name: "Tubo",
            path: "Sources/Tubo"
        )
    ]
)
