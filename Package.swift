// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-7301",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "RFC 7301", targets: ["RFC 7301"]),
        .library(name: "RFC 7301 Standard Library Integration", targets: ["RFC 7301 Standard Library Integration"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8446", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
    ],
    targets: [
        .target(
            name: "RFC 7301",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "RFC 8446", package: "ietf-rfc-8446"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .target(
            name: "RFC 7301 Standard Library Integration",
            dependencies: [
                .target(name: "RFC 7301"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .testTarget(
            name: "RFC 7301 Tests",
            dependencies: [
                .product(name: "Binary", package: "binary"),
                .target(name: "RFC 7301"),
            ]
        ),
        .testTarget(
            name: "RFC 7301 Standard Library Integration Tests",
            dependencies: [
                .target(name: "RFC 7301"),
                .target(name: "RFC 7301 Standard Library Integration"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableExperimentalFeature("SuppressedAssociatedTypes"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
