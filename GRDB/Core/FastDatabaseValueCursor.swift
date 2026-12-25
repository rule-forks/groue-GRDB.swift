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

// MARK: - Cursors

/// A cursor of database values.
///
/// A `FastDatabaseValueCursor` iterates all rows from a database request. Its
/// elements are the database values decoded from the leftmost column.
///
/// For example:
///
/// ```swift
/// try dbQueue.read { db in
///     let names: FastDatabaseValueCursor<String> = try String.fetchCursor(db, sql: """
///         SELECT name FROM player
///         """)
///     while let name = try names.next() { // String
///         print(name)
///     }
/// }
/// ```
public final class FastDatabaseValueCursor<Value>: DatabaseCursor
where Value: DatabaseValueConvertible & StatementColumnConvertible {
    public let _statement: Statement
    public var _isDone = false
    @usableFromInline let columnIndex: CInt

    init(statement: Statement, arguments: StatementArguments? = nil, adapter: (any RowAdapter)? = nil) throws {
        self._statement = statement
        if let adapter {
            // adapter may redefine the index of the leftmost column
            columnIndex = try CInt(adapter.baseColumnIndex(atIndex: 0, layout: statement))
        } else {
            columnIndex = 0
        }

        // Assume cursor is created for immediate iteration: reset and set arguments
        try statement.prepareExecution(withArguments: arguments)
    }

    deinit {
        // Statement reset fails when sqlite3_step has previously failed.
        // Just ignore reset error.
        try? _statement.reset()
    }
}

// Explicit non-conformance to Sendable: database cursors must be used from
// a serialized database access dispatch queue.
@available(*, unavailable)
extension FastDatabaseValueCursor: Sendable {}

extension FastDatabaseValueCursor {
    public typealias Element = Value

    @inlinable
    public func _element(sqliteStatement: SQLiteStatement) throws -> Value {
        try unsafe Value.fastDecode(
            fromStatement: sqliteStatement,
            atUncheckedIndex: columnIndex,
            context: RowDecodingContext(statement: _statement, index: Int(columnIndex))
        )
    }
}
