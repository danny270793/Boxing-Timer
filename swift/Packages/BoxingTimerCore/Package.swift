// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "BoxingTimerCore",
  platforms: [.iOS(.v26), .macOS(.v26)],
  products: [
    .library(name: "BoxingTimerCore", targets: ["BoxingTimerCore"])
  ],
  targets: [
    // Pure domain: modes, presets, the timer state machine and persistence. No UI.
    .target(name: "BoxingTimerCore"),
    .testTarget(name: "BoxingTimerCoreTests", dependencies: ["BoxingTimerCore"]),
  ]
)
