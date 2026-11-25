// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BurgersKit",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "BurgersKit", targets: ["BurgersKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-markdown.git", from: "0.9.0"),
        .package(url: "https://github.com/smittytone/HighlighterSwift.git", from: "3.1.0"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing.git", from: "1.17.0"),
    ],
    targets: [
        .target(
            name: "BurgersKit",
            dependencies: [
                .product(name: "Markdown", package: "swift-markdown"),
                .product(name: "Highlighter", package: "HighlighterSwift"),
            ],
            resources: [.process("Resources")]),
        .testTarget(
            name: "BurgersKitTests",
            dependencies: ["BurgersKit", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]),
    ])
