// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "wallpapper",
    platforms: [
        .macOS(.v10_14)
    ],
    products: [
        .library(name: "WallpapperLib", targets: ["WallpapperLib"]),
        .executable(name: "wallpapper", targets: ["Wallpapper"]),
        .executable(name: "wallpapper-exif", targets: ["WallpapperExif"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.1")
    ],
    targets: [
        .target(name: "WallpapperLib", dependencies: []),
        .executableTarget(
            name: "Wallpapper",
            dependencies: [
                "WallpapperLib",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        ),
        .executableTarget(
            name: "WallpapperExif",
            dependencies: [
                "WallpapperLib",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        )
    ]
)
