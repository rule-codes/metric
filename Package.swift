// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "metric",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Metric", targets: ["Metric"]),
        .library(name: "Metric Test Support", targets: ["Metric Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/lock", branch: "main")
    ],
    targets: [
        .target(name: "Metric"),
        .target(
            name: "Metric Test Support",
            dependencies: [
                .target(name: "Metric"),
                .product(name: "Lock Test Support", package: "lock"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Metric Tests",
            dependencies: [
                .target(name: "Metric"),
                .target(name: "Metric Test Support"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
