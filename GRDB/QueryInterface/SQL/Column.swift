/// A column in a database table.
///
/// For example:
///
/// ```swift
/// struct Player: FetchableRecord, TableRecord {
///     var score: Int
///
///     enum Columns {
///         static let score = Column("score")
///     }
/// }
///
/// try dbQueue.write { db in
///     // DELETE FROM player WHERE score = 0
///     try Player
///         .filter { $0.score == 0 }
///         .deleteAll(db)
///
///     // SELECT * FROM player ORDER BY score DESC LIMIT 10
///     let bestPlayers = try Player
///         .order(\.score)
///         .limit(10)
///         .fetchAll(db)
///
///     // SELECT MAX(score) FROM player
///     let maximumScore = try Player
///         .select({ max($0.score) }, as: Int.self)
///         .fetchOne(db)
/// }
/// ```
///
/// ## Topics
///
/// ### Standard Columns
///
/// - ``rowID-3bn70``
/// - ``rank``
///
/// ### Creating A Column
///
/// - ``init(_:)-5grmu``
/// - ``init(_:)-7xc4z``
public struct Column: Sendable {

    public var name: String

    /// Creates a `Column` given its name.
    ///
    /// The name should be unqualified, such as `"score"`. Qualified names such
    /// as `"player.score"` are unsupported.
    public init(_ name: String) {
        self.name = name
    }

    /// Creates a `Column` given a `CodingKey`.
    public init(_ codingKey: some CodingKey) {
        self.name = codingKey.stringValue
    }
}

extension Column: ColumnExpression {}

extension Column {
    /// The hidden rowID column.
    public static let rowID = Column("rowid")
}
