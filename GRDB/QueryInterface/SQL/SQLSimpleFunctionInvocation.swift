/// https://www.sqlite.org/syntax/simple-function-invocation.html
struct SQLSimpleFunctionInvocation {
    var name: String
    var arguments: [SQLExpression]

    /// A boolean value indicating if a function is known to be pure.
    ///
    /// A false value does not provide any information.
    var isPure: Bool

    /// A boolean value indicating if a function is known to return a
    /// JSON value.
    ///
    /// A false value does not provide any information.
    var isJSONValue: Bool
}

extension SQLSimpleFunctionInvocation {

    var isConstantInRequest: Bool {
        isPure && arguments.allSatisfy(\.isConstantInRequest)
    }

    func qualified(with alias: TableAliasBase) -> Self {
        SQLSimpleFunctionInvocation(
            name: name,
            arguments: arguments.map { $0.qualified(with: alias) },
            isPure: isPure,
            isJSONValue: isJSONValue
        )
    }

    func column(_ db: Database, for alias: TableAliasBase) throws -> String? {
        let name = name.uppercased()
        if ["HEX", "QUOTE"].contains(name) && arguments.count == 1 {
            return try arguments[0].column(db, for: alias, acceptsBijection: true)
        } else if name == "IFNULL" && arguments.count == 2 && arguments[1].isConstantInRequest {
            return try arguments[0].column(db, for: alias, acceptsBijection: true)
        } else {
            return nil
        }
    }

    func sql(_ context: SQLGenerationContext) throws -> String {
        var sql = name
        sql += "("
        sql +=
            try arguments
            .map { try $0.sql(context) }
            .joined(separator: ", ")
        sql += ")"
        return sql
    }
}
