// swift-tools-version:5.9
import PackageDescription
let package = Package(name: "ScreenCastKit", targets: [
    .target(name: "FrameProtocol", path: "Shared"),
    .testTarget(name: "FrameProtocolTests", dependencies: ["FrameProtocol"], path: "Tests/FrameProtocolTests"),
])
