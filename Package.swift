// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "domain-name-system",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Domain Name System",
            targets: ["Domain Name System"]
        ),
        .library(
            name: "Domain Name System ISO 9945",
            targets: ["Domain Name System ISO 9945"]
        ),
    ],
    traits: [
        .trait(name: "ISO_9945", description: "The live resolver over the system's getaddrinfo")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main"),
        .package(url: "https://github.com/rule-codes/ip-address", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9945", branch: "main"),
    ],
    targets: [
        .target(
            name: "Domain Name System",
            dependencies: [
                .product(name: "RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
            ]
        ),
        .target(
            name: "Domain Name System ISO 9945",
            dependencies: [
                .target(name: "Domain Name System"),
                .product(name: "RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
                .product(
                    name: "ISO 9945 Kernel Socket Address",
                    package: "iso-9945",
                    condition: .when(
                        platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux],
                        traits: ["ISO_9945"]
                    )
                ),
            ]
        ),
        .testTarget(
            name: "Domain Name System Tests",
            dependencies: [
                .target(name: "Domain Name System"),
                .product(name: "RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
            ]
        ),
        .testTarget(
            name: "Domain Name System ISO 9945 Tests",
            dependencies: [
                .target(name: "Domain Name System ISO 9945"),
                .target(name: "Domain Name System"),
                .product(name: "RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
                .product(
                    name: "ISO 9945 Kernel Socket Address",
                    package: "iso-9945",
                    condition: .when(
                        platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux],
                        traits: ["ISO_9945"]
                    )
                ),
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
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
