// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Package",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(
            name: "Models",
            targets: ["Models"]
        ),
        .library(
            name: "Documents",
            targets: ["Documents"]
        ),
        .library(
            name: "Views",
            targets: ["Views"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/Kuniwak/swift-logger.git", .upToNextMajor(from: "2.0.0")),
        .package(url: "https://github.com/Kuniwak/swift-ble-assigned-numbers.git", .upToNextMajor(from: "2.0.0")),
        .package(url: "https://github.com/Kuniwak/core-bluetooth-testable.git", .upToNextMajor(from: "6.1.0")),
        .package(url: "https://github.com/Kuniwak/swift-ble-macro.git", .upToNextMajor(from: "6.0.0")),
        .package(url: "https://github.com/cezheng/Fuzi.git", .upToNextMajor(from: "3.1.3")),
        .package(url: "https://github.com/Kuniwak/MirrorDiffKit.git", .upToNextMajor(from: "6.0.0")),
        .package(url: "https://github.com/Nirma/SFSymbol.git", .upToNextMajor(from: "2.3.0")),
        .package(url: "https://github.com/jayrhynas/EditMenu.git", from: "0.0.1"),
    ],
    targets: [
        .target(
            name: "ModelFoundation",
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "Documents",
            dependencies: [
                .bleMacro,
                .fuzi,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "Catalogs",
            dependencies: [
                .bleInternal,
                .bleAssignedNumbers,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .testTarget(
            name: "CatalogTests",
            dependencies: [
                .catalogs,
                .bleAssignedNumbers,
            ],
            exclude: ["CatalogTests.xctestplan"],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "ConcurrentCombine",
            dependencies: [
                .taskExtensions,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .testTarget(
            name: "ConcurrentCombineTests",
            dependencies: [
                .concurrentCombine,
            ],
            exclude: ["ConcurrentCombineTests.xctestplan"],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "TaskExtensions",
            swiftSettings: SwiftSetting.allCases
        ),
        .testTarget(
            name: "TaskExtensionTests",
            dependencies: [
                .taskExtensions,
            ],
            exclude: ["TaskExtensionTests.xctestplan"],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "Models",
            dependencies: [
                .modelFoundation,
                .logger,
                .fuzi,
                .mirrorDiffKit,
                .concurrentCombine,
                .taskExtensions,
                .coreBluetoothTestable,
                .bleTasks,
                .bleAssignedNumbers,
                .bleMacro,
                .bleMacroCompiler,
                .bleCommand,
                .bleInterpreter,
                .bleModel,
                .catalogs,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "ModelStubs",
            dependencies: [
                .modelFoundation,
                .models,
                .bleModelStub,
                .catalogs,
                .concurrentCombine,
                .coreBluetoothTestable,
                .coreBluetoothStub,
                .mirrorDiffKit,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .testTarget(
            name: "ModelTests",
            dependencies: [
                .modelFoundation,
                .logger,
                .coreBluetoothStub,
                .coreBluetoothTestable,
                .catalogs,
                .models,
                .modelStubs,
                .mirrorDiffKit,
            ],
            exclude: ["ModelTests.xctestplan"],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "Views",
            dependencies: [
                .modelFoundation,
                .viewFoundation,
                .previewHelper,
                .models,
                .modelStubs,
                .coreBluetoothTestable,
                .coreBluetoothStub,
                .sfSymbol,
                .editMenu,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "ViewFoundation",
            dependencies: [
                .modelFoundation,
                .concurrentCombine,
            ],
            swiftSettings: SwiftSetting.allCases
        ),
        .target(
            name: "PreviewHelper",
            swiftSettings: SwiftSetting.allCases
        ),
    ],
    // NOTE: CoreBluetooth has no Sendable annotations, and this package passes its objects across tasks.
    //       The Swift 6 language mode would need `@unchecked Sendable` everywhere, which checks nothing.
    swiftLanguageModes: [.v5]
)

private extension Target.Dependency {
    static let previewHelper: Self = "PreviewHelper"
    static let viewFoundation: Self = "ViewFoundation"
    static let catalogs: Self = "Catalogs"
    static let documents: Self = "Documents"
    static let modelFoundation: Self = "ModelFoundation"
    static let models: Self = "Models"
    static let modelStubs: Self = "ModelStubs"
    static let logger: Self = .product(name: "Logger", package: "swift-logger")
    static let coreBluetoothTestable: Self = .product(name: "CoreBluetoothTestable", package: "core-bluetooth-testable")
    static let coreBluetoothStub: Self = .product(name: "CoreBluetoothStub", package: "core-bluetooth-testable")
    static let bleTasks: Self = .product(name: "BLETasks", package: "swift-ble-macro")
    static let concurrentCombine: Self = "ConcurrentCombine"
    static let taskExtensions: Self = "TaskExtensions"
    static let bleAssignedNumbers: Self = .product(name: "BLEAssignedNumbers", package: "swift-ble-assigned-numbers")
    static let bleMacro: Self = .product(name: "BLEMacro", package: "swift-ble-macro")
    static let bleCommand: Self = .product(name: "BLECommand", package: "swift-ble-macro")
    static let bleMacroCompiler: Self = .product(name: "BLEMacroCompiler", package: "swift-ble-macro")
    static let bleInterpreter: Self = .product(name: "BLEInterpreter", package: "swift-ble-macro")
    static let bleModel: Self = .product(name: "BLEModel", package: "swift-ble-macro")
    static let bleModelStub: Self = .product(name: "BLEModelStub", package: "swift-ble-macro")
    static let bleInternal: Self = .product(name: "BLEInternal", package: "swift-ble-macro")
    static let mirrorDiffKit: Self = .product(name: "MirrorDiffKit", package: "MirrorDiffKit")
    static let fuzi: Self = .product(name: "Fuzi", package: "Fuzi")
    static let sfSymbol: Self = "SFSymbol"
    static let editMenu: Self = .product(name: "EditMenu", package: "EditMenu")
}


extension SwiftSetting {
    /// Introduce existential `any`
    /// - Version: Swift 5.6
    /// - Since: SwiftPM 5.8
    /// - SeeAlso: [SE-0335: Introduce existential `any`](https://github.com/apple/swift-evolution/blob/main/proposals/0335-existential-any.md)
    static let existentialAny: Self = .enableUpcomingFeature("ExistentialAny")
}


extension SwiftSetting {
    public static var allCases: [Self] {
        [
            .existentialAny,
        ]
    }
}
