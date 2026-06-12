// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "AR-Mapper",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "AR-Mapper",
            targets: ["AR-Mapper"]),
    ],
    dependencies: [
        // Firebase removed - using local storage instead (FREE!)
    ],
    targets: [
        .target(
            name: "AR-Mapper",
            dependencies: [
                // No external dependencies needed!
            ],
            path: "AR-Mapper",
            exclude: [
                "Info.plist",
                "Base.lproj"
            ],
            resources: [
                .process("Base.lproj")
            ]
        )
    ]
)
