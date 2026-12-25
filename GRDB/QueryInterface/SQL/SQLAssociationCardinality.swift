enum SQLAssociationCardinality {
    case toOne
    case toMany
}

extension SQLAssociationCardinality {

    var isSingular: Bool {
        switch self {
        case .toOne:
            return true

        case .toMany:
            return false
        }
    }
}
