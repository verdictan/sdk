// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Verdictan",
    platforms: [.macOS(.v12), .iOS(.v15)],
    products: [
        .library(name: "Verdictan", targets: ["Verdictan"]),
        .library(name: "VerdictanObjC", targets: ["VerdictanObjC"]),
    ],
    targets: [
        .target(name: "Verdictan", path: "swift/Sources/Verdictan"),
        .target(name: "VerdictanObjC", path: "objectivec", publicHeadersPath: "."),
    ]
)
