// swift-tools-version: 6.2

/* Native */
import PackageDescription

let package = Package(
    name: "AlertKit",
    platforms: [
        .iOS(.v26),
    ],
    products: [
        .library(
            name: "AlertKit",
            targets: ["AlertKit"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/grantbrooksgoodman/translator",
            exact: "10.0.1"
        ),
    ],
    targets: [
        .target(
            name: "AlertKit",
            dependencies: [
                .product(
                    name: "Translator",
                    package: "translator",
                    moduleAliases: nil
                ),
            ],
            path: "Sources",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
