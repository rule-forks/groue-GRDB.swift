struct IndexDefinition {
    let name: String
    let table: String
    let expressions: [SQLExpression]
    let options: IndexOptions
    let condition: SQLExpression?
}

extension Database {
    static func defaultIndexName(on table: String, columns: [String]) -> String {
        "index_\(table)_on_\(columns.joined(separator: "_"))"
    }
}
