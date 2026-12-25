struct SQLPrimaryKeyDescriptor {
    /// The name of the forward-declared table
    var tableName: String

    /// If nil, the primary key is the hidden rowID.
    var primaryKeyColumns: [SQLColumnDescriptor]?
}

extension SQLPrimaryKeyDescriptor {
    static func find(_ db: Database, table: String) throws -> Self {
        let columnInfos = try db.primaryKey(table).columnInfos
        return SQLPrimaryKeyDescriptor(
            tableName: table,
            primaryKeyColumns: columnInfos.map { columnInfos in
                columnInfos.map { SQLColumnDescriptor($0) }
            }
        )

    }
}
