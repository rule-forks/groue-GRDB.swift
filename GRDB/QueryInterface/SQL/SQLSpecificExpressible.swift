/// A database-specific type that can be used as an SQL expression.
///
/// `SQLSpecificExpressible` is the protocol for all database-specific types
/// that can be turned into an SQL expression. Types whose existence is not purely
/// dedicated to the database should adopt the ``SQLExpressible``
/// protocol instead.
///
/// For example, ``Column`` is a type that only exists to help you build
/// requests, and it adopts `SQLSpecificExpressible`.
///
/// On the other hand, `Int` adopts ``SQLExpressible``.
///
/// ## Topics
///
/// ### Applying a Collation
///
/// - ``collating(_:)-2mr78``
/// - ``collating(_:)-10dk1``
///
/// ### SQL Functions & Operators
///
/// See also JSON functions in <doc:JSON>.
///
/// - ``abs(_:)-5l6xp``
/// - ``average(_:)``
/// - ``average(_:filter:)``
/// - ``capitalized``
/// - ``cast(_:as:)-1dmu3``
/// - ``coalesce(_:)``
/// - ``count(_:)``
/// - ``count(distinct:)``
/// - ``dateTime(_:_:)``
/// - ``julianDay(_:_:)``
/// - ``length(_:)-41me0``
/// - ``like(_:escape:)``
/// - ``localizedCapitalized``
/// - ``localizedLowercased``
/// - ``localizedUppercased``
/// - ``lowercased``
/// - ``min(_:_:_:)``
/// - ``min(_:)``
/// - ``min(_:filter:)``
/// - ``max(_:_:_:)``
/// - ``max(_:)``
/// - ``max(_:filter:)``
/// - ``sum(_:)``
/// - ``sum(_:filter:)``
/// - ``total(_:)``
/// - ``total(_:filter:)``
/// - ``uppercased``
/// - ``SQLDateModifier``
///
/// ### Interpreting an expression as JSON
///
/// - ``asJSON``
///
/// ### Creating Ordering Terms
///
/// - ``asc``
/// - ``ascNullsLast``
/// - ``desc``
/// - ``descNullsFirst``
///
/// ### Creating Result Columns
///
/// - ``forKey(_:)-3xk0``
/// - ``forKey(_:)-3egx6``
public protocol SQLSpecificExpressible: SQLExpressible, SQLSelectable, SQLOrderingTerm {
    // SQLExpressible can be adopted by Swift standard types, and user
    // types, through the DatabaseValueConvertible protocol which inherits
    // from SQLExpressible.
    //
    // For example, Int adopts SQLExpressible through
    // DatabaseValueConvertible.
    //
    // SQLSpecificExpressible, on the other side, is not adopted by any
    // Swift standard type or any user type. It is only adopted by GRDB types,
    // such as Column and SQLExpression.
    //
    // This separation lets us define functions and operators that do not
    // spill out. The three declarations below have no chance overloading a
    // Swift-defined operator, or a user-defined operator:
    //
    // - ==(some SQLExpressible, some SQLSpecificExpressible)
    // - ==(some SQLSpecificExpressible, some SQLExpressible)
    // - ==(some SQLSpecificExpressible, some SQLSpecificExpressible)
}

extension SQLSpecificExpressible {
    public var sqlSelection: SQLSelection {
        .expression(sqlExpression)
    }

    public var sqlOrdering: SQLOrdering {
        .expression(sqlExpression)
    }
}

// MARK: - SQL Ordering Support

extension SQLSpecificExpressible {

    /// An ordering term for ascending order (nulls first).
    public var asc: SQLOrdering {
        .asc(sqlExpression)
    }

    /// An ordering term for descending order (nulls last).
    public var desc: SQLOrdering {
        .desc(sqlExpression)
    }

    #if GRDBCUSTOMSQLITE || SQLITE_HAS_CODEC
        /// An ordering term for ascending order (nulls last).
        public var ascNullsLast: SQLOrdering {
            .ascNullsLast(sqlExpression)
        }

        /// An ordering term for descending order (nulls first).
        public var descNullsFirst: SQLOrdering {
            .descNullsFirst(sqlExpression)
        }
    #else
        /// An ordering term for ascending order (nulls last).
        @available(iOS 14, macOS 10.16, tvOS 14, *)  // SQLite 3.30+
        public var ascNullsLast: SQLOrdering {
            .ascNullsLast(sqlExpression)
        }

        /// An ordering term for descending order (nulls first).
        @available(iOS 14, macOS 10.16, tvOS 14, *)  // SQLite 3.30+
        public var descNullsFirst: SQLOrdering {
            .descNullsFirst(sqlExpression)
        }
    #endif
}

// MARK: - SQL Selection Support

extension SQLSpecificExpressible {
    /// Returns an aliased result column.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: TableRecord {
    ///     enum Columns {
    ///         static let score = Column("score")
    ///         static let bonus = Column("bonus")
    ///     }
    /// }
    ///
    /// // SELECT (score + bonus) AS totalScore FROM player
    /// let request = Player.select {
    ///     ($0.score + $0.bonus).forKey("totalScore")
    /// }
    /// ```
    ///
    /// If you need to refer to the aliased column in another part of a request,
    /// use ``ColumnExpression/detached``. For example:
    ///
    /// ```swift
    /// // SELECT (score + bonus) AS totalScore
    /// // FROM player
    /// // ORDER BY totalScore
    /// let request = Player
    ///     .select {
    ///         ($0.score + $0.bonus).forKey("totalScore")
    ///     }
    ///     .order(Column("totalScore").detached)
    /// ```
    public func forKey(_ key: String) -> SQLSelection {
        .aliasedExpression(sqlExpression, key)
    }

    /// Returns an aliased column with the same name as the coding key.
    ///
    /// See <doc:SQLSpecificExpressible/forKey(_:)-3xk0>.
    public func forKey(_ key: some CodingKey) -> SQLSelection {
        forKey(key.stringValue)
    }
}

// MARK: - SQL Collations Support

extension SQLSpecificExpressible {

    /// Returns a collated expression.
    ///
    /// For example:
    ///
    /// ```swift
    /// struct Player: TableRecord {
    ///     enum Columns {
    ///         static let email = Column("email")
    ///     }
    /// }
    ///
    /// // SELECT * FROM player
    /// // WHERE email = 'contact@example.com' COLLATE NOCASE
    /// Player.filter {
    ///     $0.email.collating(.nocase) == "contact@example.com"
    /// }
    /// ```
    public func collating(_ collation: Database.CollationName) -> SQLExpression {
        .collated(sqlExpression, collation)
    }

    /// Returns a collated expression.
    ///
    /// For example:
    ///
    /// ```swift
    /// Player.order(Column("name").collating(.localizedStandardCompare))
    /// ```
    public func collating(_ collation: DatabaseCollation) -> SQLExpression {
        .collated(sqlExpression, Database.CollationName(rawValue: collation.name))
    }
}
