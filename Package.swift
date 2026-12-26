// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AgentActionEvals",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "CartPolicy", targets: ["CartPolicy"]),
        .executable(name: "agent-lab", targets: ["AgentLab"])
    ],
    targets: [
        .target(name: "CartPolicy"),
        .executableTarget(name: "AgentLab", dependencies: ["CartPolicy"]),
        .testTarget(name: "CartPolicyTests", dependencies: ["CartPolicy"])
    ]
)
