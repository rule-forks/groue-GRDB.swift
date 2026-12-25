public protocol _ValueReducerFetcher: Sendable {
    /// The type of fetched database values
    associatedtype Value

    func fetch(_ db: Database) throws -> Value
}
