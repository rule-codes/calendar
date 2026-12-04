// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "calendar",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Calendar", targets: ["Calendar"]),

        .library(
            name: "Calendar Foundation Integration",
            targets: ["Calendar Foundation Integration"]
        ),
        .library(name: "Calendar Test Support", targets: ["Calendar Test Support"]),
        .library(name: "Calendar Gregorian", targets: ["Calendar Gregorian"]),
    ],
    traits: [
        .trait(name: "Gregorian", description: "Calendar.Gregorian, the proleptic Gregorian calendar"),
        .trait(name: "Julian", description: "Julian integration of Calendar.Gregorian", enabledTraits: ["Gregorian"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/coordinate", branch: "main"),
        .package(url: "https://github.com/rule-codes/polarity", branch: "main"),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(url: "https://github.com/rule-codes/either", branch: "main"),
        .package(url: "https://github.com/rule-codes/translation", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
    ],
    targets: [
        .target(
            name: "Calendar",
            dependencies: [
                .product(name: "Coordinate", package: "coordinate"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Polarity", package: "polarity"),
                .product(name: "Time", package: "time"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Either", package: "either"),
            ],
            path: "Sources/Calendar"
        ),

        .target(
            name: "Calendar Foundation Integration",
            dependencies: [
                .target(name: "Calendar")
            ],
            path: "Sources/Calendar Foundation Integration"
        ),
        .target(
            name: "Calendar Test Support",
            dependencies: [
                .target(name: "Calendar")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Calendar Tests",
            dependencies: [
                .product(name: "Polarity", package: "polarity"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Cardinal", package: "cardinal"),
                .target(name: "Calendar"),
                .product(name: "Time", package: "time"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Optic", package: "optic"),
                .product(name: "Either", package: "either"),
                .target(name: "Calendar Test Support"),
            ],
            path: "Tests/Calendar Tests"
        ),
        .target(
            name: "Calendar Gregorian",
            dependencies: [
                .target(name: "Calendar"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Polarity", package: "polarity"),
                .product(name: "Translation", package: "translation"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Calendar Gregorian Tests",
            dependencies: [
                .product(name: "Rational", package: "rational"),
                .target(name: "Calendar Gregorian"),
                .target(name: "Calendar"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Gregorian Julian Tests",
            dependencies: [
                .target(name: "Calendar Gregorian"),
                .target(name: "Calendar"),
                .product(name: "Time", package: "time"),
                .product(name: "Tagged", package: "tagged"),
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
