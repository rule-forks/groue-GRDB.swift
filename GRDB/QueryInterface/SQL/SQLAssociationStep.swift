struct SQLAssociationStep: Refinable {
    var key: SQLAssociationKey
    var condition: SQLAssociationCondition
    var relation: SQLRelation
    var cardinality: SQLAssociationCardinality
}

extension SQLAssociationStep {

    var keyName: String { key.name(singular: cardinality.isSingular) }
}
