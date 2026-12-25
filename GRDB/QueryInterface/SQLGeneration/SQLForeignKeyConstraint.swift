struct SQLForeignKeyConstraint {
    var columns: [String]
    var destinationTable: String
    var destinationColumns: [String]?
    var deleteAction: Database.ForeignKeyAction?
    var updateAction: Database.ForeignKeyAction?
    var isDeferred: Bool
}
