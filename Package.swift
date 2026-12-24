// swift-tools-version: 5.10
import PackageDescription
let package = Package(
    name: "AppUI",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "AppUI", targets: ["AppUI"])],
    targets: [.target(name: "AppUI"), .testTarget(name: "AppUITests", dependencies: ["AppUI"])]
)
