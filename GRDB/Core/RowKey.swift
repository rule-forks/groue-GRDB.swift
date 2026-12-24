#if GRDBCIPHER  // CocoaPods (SQLCipher subspec)
    import SQLCipher
#elseif GRDBFRAMEWORK  // GRDB.xcodeproj or CocoaPods (standard subspec)
    import SQLite3
#elseif GRDBCUSTOMSQLITE  // GRDBCustom Framework
#elseif SQLCipher
    import SQLCipher
#else  // Default SPM trait must be the default. It impossible to detect from Xcode.
    import GRDBSQLite
#endif

/// A key that is used to decode a value in a row
@usableFromInline
enum RowKey: Hashable, Sendable {
    /// A column name
    case columnName(String)

    /// A column index
    case columnIndex(Int)

    /// A scope
    case scope(String)

    /// A key of prefetched rows
    case prefetchKey(String)
}
