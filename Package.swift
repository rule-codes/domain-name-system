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
            name: "Domain Name System Test Support",
            targets: ["Domain Name System Test Support"]
        ),
        .library(
            name: "Domain Name System ISO 9945",
            targets: ["Domain Name System ISO 9945"]
        ),
        .library(
            name: "Domain Name System IETF RFC 3986",
            targets: ["Domain Name System IETF RFC 3986"]
        ),
    ],
    traits: [
        .trait(name: "ISO_9945", description: "The live resolver over the system's getaddrinfo"),
        .trait(name: "IETF_RFC_3986", description: "The addresses of the host of a URI, over any resolver"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/thread", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/ip-address",
            branch: "main",
            traits: [.defaults, .trait(name: "ISO_9945", condition: .when(traits: ["ISO_9945"]))]
        ),
        .package(url: "https://github.com/rule-codes/iso-9945", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Domain Name System",
            dependencies: [
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
            ]
        ),
        .target(
            name: "Domain Name System ISO 9945",
            dependencies: [
                .target(name: "Domain Name System"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035", condition: .when(traits: ["ISO_9945"])),
                .product(name: "IP Address", package: "ip-address", condition: .when(traits: ["ISO_9945"])),
                .product(
                    name: "IP Address ISO 9945",
                    package: "ip-address",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])
                ),
                .product(
                    name: "ISO 9945 Kernel Socket Address",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])
                ),
                .product(name: "Thread", package: "thread", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
                .product(name: "Either", package: "either", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
            ]
        ),
        .target(
            name: "Domain Name System IETF RFC 3986",
            dependencies: [
                .target(name: "Domain Name System"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IP Address", package: "ip-address", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "Either", package: "either", condition: .when(traits: ["IETF_RFC_3986"])),
            ]
        ),
        .target(
            name: "Domain Name System Test Support",
            dependencies: [
                .target(name: "Domain Name System"),
                .product(name: "IP Address", package: "ip-address"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Domain Name System Tests",
            dependencies: [
                .target(name: "Domain Name System"),
                .target(name: "Domain Name System Test Support"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Domain Name System ISO 9945 Tests",
            dependencies: [
                .target(name: "Domain Name System ISO 9945"),
                .target(name: "Domain Name System"),
                .target(name: "Domain Name System Test Support"),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
                .product(
                    name: "ISO 9945 Kernel Socket Address",
                    package: "iso-9945",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])
                ),
                .product(name: "Thread", package: "thread", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
                .product(name: "Either", package: "either", condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .linux], traits: ["ISO_9945"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Domain Name System IETF RFC 3986 Tests",
            dependencies: [
                .target(name: "Domain Name System IETF RFC 3986"),
                .target(name: "Domain Name System"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "IETF RFC 1035", package: "ietf-rfc-1035"),
                .product(name: "IP Address", package: "ip-address"),
                .product(name: "Either", package: "either", condition: .when(traits: ["IETF_RFC_3986"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
