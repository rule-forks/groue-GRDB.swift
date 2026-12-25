struct SQLColumnDescriptor {

    var name: String
    var type: Database.ColumnType?
}

extension SQLColumnDescriptor {
    init(_ column: ColumnInfo) {
        self.init(
            name: column.name,
            type: column.columnType
        )
    }

    init(_ column: ColumnDefinition) {
        self.init(name: column.name, type: column.type)
    }
}

extension SQLColumnDescriptor {
    static let rowID = SQLColumnDescriptor(name: Column.rowID.name, type: .integer)
}
