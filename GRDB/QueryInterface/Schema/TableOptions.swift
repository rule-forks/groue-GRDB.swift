/// Table creation options.
public struct TableOptions: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) { self.rawValue = rawValue }

    #if GRDBCUSTOMSQLITE || SQLITE_HAS_CODEC
        /// Creates a [STRICT](https://www.sqlite.org/stricttables.html) table.
        public static let strict = TableOptions(rawValue: 1 << 3)
    #else
        /// Creates a [STRICT](https://www.sqlite.org/stricttables.html) table.
        @available(iOS 15.4, macOS 12.4, tvOS 15.4, watchOS 8.5, *)  // SQLite 3.37+
        public static let strict = TableOptions(rawValue: 1 << 3)
    #endif
}

extension TableOptions {

    /// Only creates the table if it does not already exist.
    public static let ifNotExists = TableOptions(rawValue: 1 << 0)

    /// Creates a temporary table.
    public static let temporary = TableOptions(rawValue: 1 << 1)

    /// Creates a [`WITHOUT ROWID`](https://www.sqlite.org/withoutrowid.html) table.
    ///
    /// Such tables cannot be tracked with <doc:DatabaseObservation> tools.
    public static let withoutRowID = TableOptions(rawValue: 1 << 2)
}
