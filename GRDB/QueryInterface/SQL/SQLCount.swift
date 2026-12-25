enum SQLCount {
    /// Represents `COUNT(*)`
    case all

    /// Represents `COUNT(DISTINCT expression)`
    case distinct(SQLExpression)
}
