// MARK: - TableAlias

/// A TableAlias identifies a table in a request.
///
/// See <https://github.com/groue/GRDB.swift/blob/master/Documentation/AssociationsBasics.md#table-aliases> for more information and examples.
///
/// - note: [**🔥 EXPERIMENTAL**](https://github.com/groue/GRDB.swift/blob/master/README.md#what-are-experimental-features)
///
/// ## Topics
///
/// ### Supporting Types
///
/// - ``TableAliasBase``
@dynamicMemberLookup
public final class TableAlias<RowDecoder>: TableAliasBase, @unchecked Sendable {
    init(tableName: String, userName: String? = nil)
    where RowDecoder == Void {
        super.init(tableName: tableName, userName: userName)
    }

    init(root: TableAliasBase) {
        super.init()
        becomeProxy(of: root)
    }

    /// Creates an anonymous TableAlias.
    ///
    /// When the alias is given a name, this name is guaranteed to be used as
    /// the table alias in the SQL query:
    ///
    /// ```swift
    /// // SELECT p.* FROM player p
    /// let alias = TableAlias(name: "p")
    /// let request = Player.all().aliased(alias)
    /// ```
    ///
    /// Anonymous aliases do not provide convenience access to table
    /// columns, unlike record aliases. See ``TableAlias`` for
    /// more information.
    public init(name: String? = nil)
    where RowDecoder == Void {
        super.init(name: name)
    }

    /// Creates a TableAlias for the specified record type.
    ///
    /// When the alias is given a name, this name is guaranteed to be used as
    /// the table alias in the SQL query:
    ///
    /// ```swift
    /// // SELECT p.* FROM player p
    /// let alias = TableAlias<Player>(name: "p")
    /// let request = Player.all().aliased(alias)
    /// ```
    public init(
        name: String? = nil,
        for record: RowDecoder.Type = RowDecoder.self
    ) {
        super.init(name: name)
    }
}

extension TableAlias {
    /// A boolean SQL expression indicating whether this alias refers to some
    /// rows, or not.
    ///
    /// In the example below, we only fetch books that are not associated with
    /// any author:
    ///
    /// ```swift
    /// struct Author: TableRecord, FetchableRecord { }
    /// struct Book: TableRecord, FetchableRecord {
    ///     static let author = belongsTo(Author.self)
    /// }
    ///
    /// try dbQueue.read { db in
    ///     let authorAlias = TableAlias<Author>()
    ///     let request = Book
    ///         .joining(optional: Book.author.aliased(authorAlias))
    ///         .filter(!authorAlias.exists)
    ///     let books = try request.fetchAll(db)
    /// }
    /// ```
    public var exists: SQLExpression {
        SQLExpression.qualifiedExists(self)
    }
}

extension TableAlias where RowDecoder: TableRecord {
    public typealias DatabaseComponents = RowDecoder.DatabaseComponents

    /// Returns a result column that refers to the aliased table.
    public subscript<T>(
        dynamicMember keyPath: KeyPath<DatabaseComponents, T>
    ) -> SQLSelection
    where T: SQLSelectable {
        self[RowDecoder.databaseComponents[keyPath: keyPath]]
    }

    /// Returns an SQL expression that refers to the aliased table.
    ///
    /// For example, let's sort books by author name first, and then by title:
    ///
    /// ```swift
    /// struct Author: TableRecord {
    ///     enum Columns {
    ///         static let name = Column("name")
    ///     }
    /// }
    ///
    /// struct Book: TableRecord {
    ///     static let author = belongsTo(Author.self)
    ///
    ///     enum Columns {
    ///         static let title = Column("title")
    ///     }
    /// }
    ///
    /// // SELECT book.*
    /// // FROM book
    /// // JOIN author ON author.id = book.authorId
    /// // ORDER BY author.name, book.title
    /// let authorAlias = TableAlias<Author>()
    /// let request = Book
    ///     .joining(required: Book.author.aliased(authorAlias))
    ///     .order { [authorAlias.name, $0.title] }
    /// ```
    public subscript<T>(
        dynamicMember keyPath: KeyPath<DatabaseComponents, T>
    ) -> SQLExpression
    where T: SQLSpecificExpressible & SQLSelectable & SQLOrderingTerm {
        self[RowDecoder.databaseComponents[keyPath: keyPath]]
    }

    public subscript<T>(
        dynamicMember keyPath: KeyPath<DatabaseComponents, T>
    ) -> AnySQLJSONExpressible
    where T: SQLJSONExpressible & SQLSpecificExpressible & SQLSelectable & SQLOrderingTerm {
        self[RowDecoder.databaseComponents[keyPath: keyPath]]
    }

    public subscript<T>(
        dynamicMember keyPath: KeyPath<DatabaseComponents, T>
    ) -> SQLOrdering
    where T: SQLOrderingTerm {
        self[RowDecoder.databaseComponents[keyPath: keyPath]]
    }
}
