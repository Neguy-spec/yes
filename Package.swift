// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "cubething app",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .executable(name: "cubething app", targets: ["App"]),
    ],

    targets: [
        .executableTarget(
            name: "App",
            path: "FILES",
            exclude: ["build_ipa.sh", "Info.plist"]
        )
    ],
    swiftLanguageModes: [.v5]
)
