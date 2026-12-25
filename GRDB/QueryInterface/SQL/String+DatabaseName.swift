extension String {
    /// The spelling in SQL of a collation.
    init(_ collation: Database.CollationName) {
        self = collation.rawValue
    }

    /// The spelling in SQL of a column type.
    init(_ type: Database.ColumnType) {
        self = type.rawValue
    }

    /// The spelling in SQL of the action of a foreign key.
    init(_ action: Database.ForeignKeyAction) {
        self = action.rawValue
    }

    /// The spelling in SQL of a storage class.
    init(_ storageClass: Database.StorageClass) {
        self = storageClass.rawValue
    }

    /// The spelling in SQL of an equality operator.
    init(_ op: SQLExpression.EqualityOperator) {
        self = op.rawValue
    }
}
