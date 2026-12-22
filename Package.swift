// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "clever-cloud",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Clever Cloud", targets: ["Clever Cloud"]),
        .library(name: "Clever Cloud Release", targets: ["Clever Cloud Release"]),
    ],
    traits: [
        .trait(name: "Release", description: "Clever Cloud Release: the host contract of release's server release, answered by a Clever Cloud application")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/process", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/git", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/release",
            branch: "main",
            traits: [.trait(name: "Server", condition: .when(traits: ["Release"]))]
        ),
    ],
    targets: [
        .target(
            name: "Clever Cloud",
            dependencies: [
                .product(name: "Interface", package: "interface"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Interface", package: "process"),
                .product(name: "Path", package: "path"),
                .product(name: "Git", package: "git"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
            ]
        ),
        .target(
            name: "Clever Cloud Release",
            dependencies: [
                .target(name: "Clever Cloud"),
                .product(name: "Release Server", package: "release", condition: .when(traits: ["Release"])),
            ]
        ),
        .testTarget(
            name: "Clever Cloud Tests",
            dependencies: [
                .target(name: "Clever Cloud")
            ]
        ),
        .testTarget(
            name: "Clever Cloud Release Tests",
            dependencies: [
                .target(name: "Clever Cloud"),
                .target(name: "Clever Cloud Release"),
                .product(name: "Release Server", package: "release", condition: .when(traits: ["Release"])),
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
