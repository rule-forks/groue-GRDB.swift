/// A low-level common table expression
struct SQLCTE {
    /// The table name of the common table expression.
    var tableName: String

    /// The columns of the common table expression.
    ///
    /// When nil, the CTE selects the columns of the request:
    ///
    ///     -- Columns a, b
    ///     WITH t AS (SELECT 1 AS a, 2 AS b) ...
    ///
    /// When not nil, `columns` provides the columns of the CTE:
    ///
    ///     -- Column id
    ///     WITH t(id) AS (SELECT 1) ...
    ///            ~~
    var columns: [String]?

    /// The common table expression subquery.
    ///
    ///     WITH t AS (SELECT ...)
    ///                ~~~~~~~~~~
    var sqlSubquery: SQLSubquery

    /// Whether this common table expression needs a `WITH RECURSIVE`
    /// sql clause.
    var isRecursive: Bool
}

extension SQLCTE {

    /// The number of columns in the common table expression.
    func columnCount(_ db: Database) throws -> Int {
        if let columns {
            // No need to hit the database
            return columns.count
        }

        do {
            return try sqlSubquery.columnCount(db)
        } catch let error as DatabaseError where error.resultCode == .SQLITE_ERROR {
            // Maybe the CTE refers to other CTEs: https://github.com/groue/GRDB.swift/issues/1275
            // We can't modify the CTE request by creating or extending the
            // WITH clause with other CTEs, because we'd need to parse SQL.
            // So let's rewrite the error message, and guide the user towards
            // a more precise CTE definition:
            let message = [
                [
                    """
                    Can't compute the number of columns in the \
                    \(String(reflecting: tableName)) common table expression
                    """,
                    error.message,
                ].compactMap { $0 }.joined(separator: ": "),
                """
                Check the syntax of the SQL definition, or provide the \
                explicit list of selected columns with the `columns` parameter \
                in the CommonTableExpression initializer.
                """,
            ].joined(separator: ". ")
            throw DatabaseError(
                resultCode: error.extendedResultCode,
                message: message,
                sql: error.sql,
                arguments: error.arguments,
                publicStatementArguments: error.publicStatementArguments
            )
        }
    }
}
