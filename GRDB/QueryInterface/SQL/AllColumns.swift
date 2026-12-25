// MARK: - AllColumns

/// `AllColumns` is the `*` in `SELECT *`.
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
public struct AllColumns: Sendable {
    /// The `*` selection.
    public init() {}
}

extension AllColumns: SQLSelectable {
    public var sqlSelection: SQLSelection {
        .allColumns
    }
}
