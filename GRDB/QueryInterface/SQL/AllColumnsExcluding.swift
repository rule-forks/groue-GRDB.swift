// MARK: - AllColumnsExcluding

/// `AllColumnsExcluding` selects all columns in a database table, but the
/// ones you specify.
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
public struct AllColumnsExcluding: Sendable {
    var excludedColumns: Set<CaseInsensitiveIdentifier>

    public init(_ excludedColumns: some Swift.Collection<String>) {
        self.excludedColumns = Set(
            excludedColumns.lazy.map {
                CaseInsensitiveIdentifier(rawValue: $0)
            }
        )
    }
}

extension AllColumnsExcluding: SQLSelectable {
    public var sqlSelection: SQLSelection {
        .allColumnsExcluding(excludedColumns)
    }
}
