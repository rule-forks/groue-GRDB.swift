/// Index creation options
public struct IndexOptions: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) { self.rawValue = rawValue }
}

extension IndexOptions {

    /// Only creates the index if it does not already exist.
    public static let ifNotExists = IndexOptions(rawValue: 1 << 0)

    /// Creates a unique index.
    public static let unique = IndexOptions(rawValue: 1 << 1)
}
