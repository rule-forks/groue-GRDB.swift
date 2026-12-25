/// Virtual table creation options.
public struct VirtualTableOptions: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) { self.rawValue = rawValue }
}

extension VirtualTableOptions {

    /// Only creates the table if it does not already exist.
    public static let ifNotExists = VirtualTableOptions(rawValue: 1 << 0)

    /// Creates a temporary table.
    public static let temporary = VirtualTableOptions(rawValue: 1 << 1)
}
