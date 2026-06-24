// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CatPet",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "CatPet",
            path: "Sources"
        )
    ]
)
