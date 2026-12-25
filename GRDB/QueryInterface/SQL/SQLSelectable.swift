// MARK: - SQLSelectable

/// A type that can be used as SQL result columns.
///
/// Related SQLite documentation <https://www.sqlite.org/syntax/result-column.html>
///
/// ## Topics
///
/// ### Standard Selections
///
/// - ``rowID``
/// - ``allColumns``
/// - ``allColumns(excluding:)-3sg4w``
/// - ``allColumns(excluding:)-3blq4``
///
/// ### Supporting Types
///
/// - ``AllColumns``
/// - ``AllColumnsExcluding``
/// - ``SQLSelection``
public protocol SQLSelectable {
    /// Returns an SQL selection.
    var sqlSelection: SQLSelection { get }
}

extension SQLSelectable where Self == Column {
    /// The hidden rowID column.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: FetchableRecord, TableRecord {
    ///     static var databaseSelection: [any SQLSelectable] {
    ///         [.allColumns, .rowID]
    ///     }
    /// }
    ///
    /// // SELECT *, rowid FROM player
    /// Player.fetchAll(db)
    /// ```
    public static var rowID: Self { Column.rowID }
}

extension SQLSelectable where Self == AllColumns {
    /// All columns of the requested table.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: FetchableRecord, TableRecord {
    ///     static var databaseSelection: [any SQLSelectable] {
    ///         [.allColumns, .rowID]
    ///     }
    /// }
    ///
    /// // SELECT *, rowid FROM player
    /// Player.fetchAll(db)
    /// ```
    public static var allColumns: AllColumns { AllColumns() }
}

extension SQLSelectable where Self == AllColumnsExcluding {
    /// All columns of the requested table, excluding the provided columns.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: TableRecord {
    ///     static var databaseSelection: [any SQLSelectable] {
    ///         [.allColumns(excluding: ["generatedColumn"])]
    ///     }
    /// }
    ///
    /// // SELECT id, name, score FROM player
    /// Player.fetchAll(db)
    /// ```
    public static func allColumns(excluding excludedColumns: some Swift.Collection<String>) -> Self {
        AllColumnsExcluding(excludedColumns)
    }

    /// All columns of the requested table, excluding the provided columns.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: TableRecord {
    ///     static var databaseSelection: [any SQLSelectable] {
    ///         [.allColumns(excluding: [Column("generatedColumn")])]
    ///     }
    /// }
    ///
    /// // SELECT id, name, score FROM player
    /// Player.fetchAll(db)
    /// ```
    public static func allColumns(excluding excludedColumns: some Swift.Collection<any ColumnExpression>) -> Self {
        AllColumnsExcluding(excludedColumns.map(\.name))
    }
}
