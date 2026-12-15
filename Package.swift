// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "lock",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Lock", targets: ["Lock"]),
        .library(name: "Lock Test Support", targets: ["Lock Test Support"]),
    ],
    targets: [
        .target(
            name: "Lock",
            path: "Sources/Lock",
            swiftSettings: [
                .enableExperimentalFeature("RawLayout"),
                .enableExperimentalFeature("StaticExclusiveOnly"),
            ]
        ),
        .target(
            name: "Lock Test Support",
            dependencies: [
                .target(name: "Lock")
            ],
            path: "Tests/Support"
        ),
        .executableTarget(
            name: "Lock Embedded Tests",
            dependencies: [
                .target(name: "Lock"),
                .target(name: "Lock Test Support"),
            ],
            path: "Tests/Lock Embedded Tests"
        ),
        .testTarget(
            name: "Lock Tests",
            dependencies: [
                .target(name: "Lock"),
                .target(name: "Lock Test Support"),
            ],
            path: "Tests/Lock Tests"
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
