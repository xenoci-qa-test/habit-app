// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "App", platforms: [.iOS(.v17), .macOS(.v14)], products: [.library(name: "App", targets: ["App"])], targets: [.target(name: "App"), .testTarget(name: "AppTests", dependencies: ["App"])])
