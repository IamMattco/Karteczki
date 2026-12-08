// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Karteczki",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "Karteczki", path: "Sources/Karteczki")
    ]
)
