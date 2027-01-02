// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "watercolor",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Watercolor", targets: ["Watercolor"]),
        .library(name: "Watercolor Test Support", targets: ["Watercolor Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/easing", branch: "main"),
        .package(url: "https://github.com/rule-codes/geometry", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/noise", branch: "main"),
        .package(url: "https://github.com/rule-codes/numeric", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/threefry", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/picture", branch: "main", traits: ["CPU", "Coder", "Drawing", "Metal", "PNG", "FileCache"]),
        .package(url: "https://github.com/rule-codes/cache", branch: "main"),
        .package(url: "https://github.com/rule-codes/hash", branch: "main"),
        .package(url: "https://github.com/rule-codes/raster", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Watercolor",
            dependencies: [
                .product(name: "Cache", package: "cache"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Easing", package: "easing"),
                .product(name: "Geometry", package: "geometry"),
                .product(name: "Hash", package: "hash"),
                .product(name: "Noise", package: "noise"),
                .product(name: "Numeric", package: "numeric"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Threefry", package: "threefry"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Watercolor Test Support",
            dependencies: [
                .target(name: "Watercolor")
            ]
        ),
        .testTarget(
            name: "Watercolor Tests",
            dependencies: [
                .target(name: "Watercolor"),
                .target(name: "Watercolor Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Picture CPU", package: "picture"),
                .product(name: "Raster", package: "raster"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Threefry", package: "threefry"),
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
