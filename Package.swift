// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "TOAppRater",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "TOAppRater",
            targets: ["TOAppRater"]
        )
    ],
    targets: [
        .target(
            name: "TOAppRater",
            path: "TOAppRater",
            resources: [.process("Resources")],
            publicHeadersPath: "."
        ),
        .testTarget(
            name: "TOAppRaterTests",
            dependencies: ["TOAppRater"],
            path: "Tests/TOAppRaterTests"
        )
    ]
)
