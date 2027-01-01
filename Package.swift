// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "calendar",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Calendar", targets: ["Calendar"]),
        .library(name: "Calendar Gregorian", targets: ["Calendar Gregorian"]),
        .library(name: "Calendar Dependency", targets: ["Calendar Dependency"]),
    ],
    traits: [
        .trait(name: "Gregorian", description: "Calendar.Gregorian, the proleptic Gregorian calendar"),
        .trait(name: "Julian", description: "Julian integration of Calendar.Gregorian", enabledTraits: ["Gregorian"]),
        .trait(name: "Dependency", description: "Calendar Dependency: the key `calendar` of the dependency values, a `Calendar.System<Calendar.Gregorian.Date>`", enabledTraits: ["Gregorian"]),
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
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/dependency", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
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
                .product(name: "Product Macro", package: "product"),
            ],
            path: "Sources/Calendar"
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
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
        .target(
            name: "Calendar Dependency",
            dependencies: [
                .target(name: "Calendar"),
                .target(name: "Calendar Gregorian"),
                .product(name: "Dependency", package: "dependency", condition: .when(traits: ["Dependency"])),
            ],
            path: "Sources/Calendar Dependency"
        ),
        .testTarget(
            name: "Calendar Dependency Tests",
            dependencies: [
                .target(name: "Calendar"),
                .target(name: "Calendar Gregorian"),
                .target(name: "Calendar Dependency"),
                .product(name: "Dependency Test Support", package: "dependency", condition: .when(traits: ["Dependency"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Dependency"])),
            ],
            path: "Tests/Calendar Dependency Tests"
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
