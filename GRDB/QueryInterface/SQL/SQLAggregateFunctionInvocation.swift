/// https://www.sqlite.org/syntax/aggregate-function-invocation.html
struct SQLAggregateFunctionInvocation {
    var name: String
    var arguments: [SQLExpression]
    var isDistinct = false
    var ordering: SQLOrdering?  // SQLite 3.44.0+
    var filter: SQLExpression?  // @available(iOS 14, macOS 10.16, tvOS 14, *) SQLite 3.30+

    /// A boolean value indicating if a function is known to return a
    /// JSON value.
    ///
    /// A false value does not provide any information.
    var isJSONValue: Bool
}

extension SQLAggregateFunctionInvocation {

    func qualified(with alias: TableAliasBase) -> Self {
        SQLAggregateFunctionInvocation(
            name: name,
            arguments: arguments.map { $0.qualified(with: alias) },
            isDistinct: isDistinct,
            ordering: ordering?.qualified(with: alias),
            filter: filter?.qualified(with: alias),
            isJSONValue: isJSONValue
        )
    }

    func sql(_ context: SQLGenerationContext, wrappedInParenthesis: Bool) throws -> String {
        var sql = name

        if isDistinct {
            sql += "(DISTINCT "
        } else {
            sql += "("
        }

        sql +=
            try arguments
            .map { try $0.sql(context) }
            .joined(separator: ", ")

        if let ordering {
            sql += try " ORDER BY \(ordering.sql(context))"
        }

        sql += ")"

        if let filter {
            sql += try " FILTER (WHERE \(filter.sql(context)))"
        }

        guard wrappedInParenthesis && filter != nil else {
            return sql
        }
        return "(\(sql))"
    }
}
