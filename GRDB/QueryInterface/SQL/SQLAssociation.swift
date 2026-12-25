// MARK: - _SQLAssociation

/// An SQL association is a non-empty chain of steps which starts at the
/// "pivot" and ends on the "destination":
///
///     // SELECT origin.*, destination.*
///     // FROM origin
///     // JOIN pivot ON ...
///     // JOIN ...
///     // JOIN ...
///     // JOIN destination ON ...
///     Origin.including(required: association)
///
/// For direct associations such as BelongsTo or HasMany, the chain contains a
/// single element, the "destination", without intermediate step:
///
///     // "Origin" belongsTo "destination":
///     // SELECT origin.*, destination.*
///     // FROM origin
///     // JOIN destination ON destination.originId = origin.id
///     let association = Origin.belongsTo(Destination.self)
///     Origin.including(required: association)
///
/// Indirect associations such as HasManyThrough have one or several
/// intermediate steps:
///
///     // "Origin" has many "destination" through "pivot":
///     // SELECT origin.*, destination.*
///     // FROM origin
///     // JOIN pivot ON pivot.originId = origin.id
///     // JOIN destination ON destination.id = pivot.destinationId
///     let association = Origin.hasMany(
///         Destination.self,
///         through: Origin.hasMany(Pivot.self),
///         via: Pivot.belongsTo(Destination.self))
///     Origin.including(required: association)
///
///     // "Origin" has many "destination" through "pivot1" and "pivot2":
///     // SELECT origin.*, destination.*
///     // FROM origin
///     // JOIN pivot1 ON pivot1.originId = origin.id
///     // JOIN pivot2 ON pivot2.pivot1Id = pivot1.id
///     // JOIN destination ON destination.id = pivot2.destinationId
///     let association = Origin.hasMany(
///         Destination.self,
///         through: Origin.hasMany(Pivot1.self),
///         via: Pivot1.hasMany(
///             Destination.self,
///             through: Pivot1.hasMany(Pivot2.self),
///             via: Pivot2.belongsTo(Destination.self)))
///     Origin.including(required: association)
public struct _SQLAssociation: Sendable {
    // All steps, from pivot to destination. Never empty.
    private(set) var steps: [SQLAssociationStep]

    init(steps: [SQLAssociationStep]) {
        assert(!steps.isEmpty)
        self.steps = steps
    }

    init(
        key: SQLAssociationKey,
        condition: SQLAssociationCondition,
        relation: SQLRelation,
        cardinality: SQLAssociationCardinality
    ) {
        let step = SQLAssociationStep(
            key: key,
            condition: condition,
            relation: relation,
            cardinality: cardinality
        )
        self.init(steps: [step])
    }
}

extension _SQLAssociation: Refinable {}

extension _SQLAssociation {
    var keyPath: [String] { steps.map(\.keyName) }

    var destination: SQLAssociationStep {
        get { steps[steps.count - 1] }
        set { steps[steps.count - 1] = newValue }
    }

    var pivot: SQLAssociationStep {
        get { steps[0] }
        set { steps[0] = newValue }
    }

    /// Changes the destination key
    func forDestinationKey(_ key: SQLAssociationKey) -> Self {
        with {
            $0.destination.key = key
        }
    }

    /// Returns a new association
    func through(_ other: _SQLAssociation) -> Self {
        _SQLAssociation(steps: other.steps + steps)
    }

    /// Returns the destination of the association, reversing the association
    /// up to the pivot.
    ///
    /// This method feeds `TableRecord.request(for:)`, and allows
    /// `including(all:)` to prefetch associated records.
    func destinationRelation() -> SQLRelation {
        if steps.count == 1 {
            return destination.relation
        }

        // This is an indirect join from origin to destination, through
        // some intermediate steps:
        //
        // SELECT destination.*
        // FROM destination
        // JOIN pivot ON (pivot.destinationId = destination.id) AND (pivot.originId = 1)
        //
        // let association = Origin.hasMany(
        //     Destination.self,
        //     through: Origin.hasMany(Pivot.self),
        //     via: Pivot.belongsTo(Destination.self))
        // Origin(id: 1).request(for: association)
        let reversedSteps = zip(steps, steps.dropFirst())
            .map { step, nextStep in
                // Intermediate steps are not selected, and including(all:)
                // children can't impact the destination relation:
                let relation = step.relation
                    .selectOnly([])
                    .removingPrefetchedAssociations()

                // Don't interfere with user-defined keys that could be added later
                let key = step.key.with {
                    $0.baseName = "grdb_\($0.baseName)"
                }

                return SQLAssociationStep(
                    key: key,
                    condition: nextStep.condition.reversed(to: step.relation.source.tableName),
                    relation: relation,
                    cardinality: .toOne
                )
            }
            .reversed()
        let reversedAssociation = _SQLAssociation(steps: Array(reversedSteps))
        return destination.relation.appendingChild(for: reversedAssociation, kind: .oneRequired)
    }
}
