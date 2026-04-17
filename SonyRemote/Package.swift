// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SonyRemote",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(name: "SonyRemote", targets: ["SonyRemote"])
    ],
    targets: [
        .target(name: "SonyRemote", path: "SonyRemote")
    ]
)
