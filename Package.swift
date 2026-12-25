// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// Don't rely on this environment variable. It is ONLY a testing convenience:
// $ SQLITE_ENABLE_PREUPDATE_HOOK=1 swift test
let preUpdateHook = Context.environment["SQLITE_ENABLE_PREUPDATE_HOOK"] == "1"

let package = Package(
    name: "GRDB",
    defaultLocalization: "en",  // for tests
    platforms: [
        .iOS(.v27),
        .macOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "GRDBSQLite", targets: ["GRDBSQLite Shims"]),
        .library(name: "GRDB", targets: ["GRDB"]),
        .library(name: "GRDB-dynamic", type: .dynamic, targets: ["GRDB"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main")
    ],
    targets: [
        // SQLite's C library with GRDB's wrappers of its variadic functions, as the module GRDBSQLite. The library is the
        // one rule.codes links: the system's on Apple platforms, a compiled copy elsewhere.
        .target(
            name: "GRDBSQLite Shims",
            dependencies: [.product(name: "SQLite Handle C Library Shims", package: "sqlite")],
            cSettings: preUpdateHook ? [.define("GRDB_SQLITE_ENABLE_PREUPDATE_HOOK")] : []
        ),
        .target(
            name: "GRDB",
            dependencies: [
                .target(name: "GRDBSQLite Shims"),
                .product(name: "SQLite Handle", package: "sqlite"),
                .product(name: "SQLite Handle Error", package: "sqlite"),
            ],
            path: "GRDB",
            resources: [.copy("PrivacyInfo.xcprivacy")],
            cSettings: preUpdateHook ? [.define("GRDB_SQLITE_ENABLE_PREUPDATE_HOOK")] : [],
            swiftSettings: [
                .define("SQLITE_ENABLE_FTS5"),
                .define("SQLITE_ENABLE_SNAPSHOT"),
                // Not all Linux distributions have support for WAL snapshots.
                .define("SQLITE_DISABLE_SNAPSHOT", .when(platforms: [.linux])),
            ] + (preUpdateHook ? [.define("SQLITE_ENABLE_PREUPDATE_HOOK")] : [])
        ),
        .testTarget(
            name: "GRDBTests",
            dependencies: [.target(name: "GRDB"), .target(name: "GRDBSQLite Shims")],
            path: "Tests/GRDBTests",
            exclude: ["Core/DatabasePool/getThreadsCount.c"],
            resources: [
                .copy("Betty.jpeg"),
                .copy("Private/InflectionsTests.json"),
                .copy("ValueObservation/Issue1383.sqlite"),
                .copy("GRDBCipher/db.SQLCipher3"),
            ],
            cSettings: preUpdateHook ? [.define("GRDB_SQLITE_ENABLE_PREUPDATE_HOOK")] : [],
            swiftSettings: [
                .define("SQLITE_ENABLE_FTS5"),
                .define("SQLITE_ENABLE_SNAPSHOT"),
                .define("SQLITE_DISABLE_SNAPSHOT", .when(platforms: [.linux])),
                // Tests still use the Swift 5 language mode.
                .swiftLanguageMode(.v5),
                .enableUpcomingFeature("InferSendableFromCaptures"),
                .enableUpcomingFeature("GlobalActorIsolatedTypesUsability"),
            ] + (preUpdateHook ? [.define("SQLITE_ENABLE_PREUPDATE_HOOK")] : [])
        ),
    ],
    swiftLanguageModes: [.v6]
)

// Apple's SDKs have a module named SQLite3, which the tests import. On Linux this package gives them one, over the same
// C library as GRDBSQLite. It is no product: a package that depends on GRDB never sees it.
#if os(Linux)
    package.targets.append(
        .target(
            name: "SQLite3 Shims",
            dependencies: [.product(name: "SQLite Handle C Library Shims", package: "sqlite")]
        )
    )
    package.targets.first { $0.name == "GRDBTests" }?.dependencies.append(.target(name: "SQLite3 Shims"))
#endif

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
