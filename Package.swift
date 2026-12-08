// swift-tools-version: 6.4
import PackageDescription

let dependencies: [Target.Dependency] = [
  .product(name: "Algorithms", package: "swift-algorithms"),
  .product(name: "Collections", package: "swift-collections"),
  .product(name: "ArgumentParser", package: "swift-argument-parser"),
  .product(name: "Subprocess", package: "swift-subprocess"),
]

let package = Package(
  name: "AdventOfCode",
  platforms: [
    .macOS(.v27),
    .iOS(.v27),
    .watchOS(.v27),
    .tvOS(.v27),
  ],
  dependencies: [
    .package(
      url: "https://github.com/apple/swift-algorithms.git",
      .upToNextMajor(from: "1.2.1")),
    .package(
      url: "https://github.com/apple/swift-collections.git",
      .upToNextMajor(from: "1.7.7")),
    .package(
      url: "https://github.com/apple/swift-argument-parser.git",
      .upToNextMajor(from: "1.8.2")),
    .package(
      url: "https://github.com/swiftlang/swift-format.git",
      .upToNextMajor(from: "604.0.0")),
    .package(
      url: "https://github.com/swiftlang/swift-subprocess.git",
      .upToNextMajor(from: "1.0.2")),
  ],
  targets: [
    .executableTarget(
      name: "AdventOfCode",
      dependencies: dependencies,
      resources: [
        .copy("Data"),
        .copy("Scripts"),
      ],
    ),
    .testTarget(
      name: "AdventOfCodeTests",
      dependencies: ["AdventOfCode"] + dependencies
    )
  ],
  swiftLanguageModes: [.v6]
)
