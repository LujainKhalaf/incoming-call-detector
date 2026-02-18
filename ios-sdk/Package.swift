// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CallIdentifierSDK",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        // SDK library that apps will integrate
        .library(
            name: "CallIdentifierSDK",
            targets: ["CallIdentifierSDK"]
        ),
    ],
    dependencies: [
        // No external dependencies - uses only native iOS frameworks
    ],
    targets: [
        // Main SDK target
        .target(
            name: "CallIdentifierSDK",
            dependencies: [],
            path: "Sources/CallIdentifierSDK"
        ),
        
        // Tests
        .testTarget(
            name: "CallIdentifierSDKTests",
            dependencies: ["CallIdentifierSDK"]
        ),
    ]
)
