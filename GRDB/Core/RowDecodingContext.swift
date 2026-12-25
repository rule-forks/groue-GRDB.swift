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

@usableFromInline
struct RowDecodingContext {
    /// The row that is decoded
    let row: Row

    let key: RowKey?

    /// The SQL query
    let sql: String?

    /// The SQL query arguments
    let statementArguments: StatementArguments?

    @usableFromInline
    init(row: Row, key: RowKey? = nil) {
        if let statement = row.statement {
            self.key = key
            self.row = row.copy()
            self.sql = statement.sql
            self.statementArguments = statement.arguments
        } else if let sqliteStatement = unsafe row.sqliteStatement {
            self.key = key
            self.row = row.copy()
            self.sql = unsafe String(cString: sqlite3_sql(sqliteStatement)).trimmedSQLStatement
            self.statementArguments = nil  // Can't rebuild them
        } else {
            self.key = key
            self.row = row.copy()
            self.sql = nil
            self.statementArguments = nil
        }
    }

    /// Convenience initializer
    @usableFromInline
    init(statement: Statement, index: Int) {
        self.key = .columnIndex(index)
        self.row = unsafe Row(copiedFromSQLiteStatement: statement.sqliteStatement, statement: statement)
        self.sql = statement.sql
        self.statementArguments = statement.arguments
    }
}
