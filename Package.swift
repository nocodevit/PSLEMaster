// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PSLEMaster",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "PSLEMaster", targets: ["PSLEMaster"]),
    ],
    targets: [
        .target(name: "PSLEMaster"),
        .testTarget(name: "PSLEMasterTests", dependencies: ["PSLEMaster"]),
    ]
)
