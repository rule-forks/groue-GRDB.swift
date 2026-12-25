// MARK: - SQLExpressible

/// A type that can be used as an SQL expression.
///
/// Related SQLite documentation <https://www.sqlite.org/syntax/expr.html>
public protocol SQLExpressible {
    /// Returns an SQL expression.
    var sqlExpression: SQLExpression { get }
}

extension SQLExpressible where Self == Column {
    /// The hidden rowID column.
    ///
    /// For example:
    ///
    /// ```swift
    /// // SELECT rowid FROM player
    /// let rowids = try Player.select(.rowID).fetchSet(db)
    /// ```
    public static var rowID: Self { Column.rowID }
}
