// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "RedditApp",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "RedditApp", path: "Sources/RedditApp")
    ]
)
