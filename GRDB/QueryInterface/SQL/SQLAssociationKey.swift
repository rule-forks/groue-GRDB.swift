// MARK: - SQLAssociationKey

/// Associations are meant to be consumed, most often into Decodable records.
///
/// Those records have singular or plural property names, and we want
/// associations to be able to fill those singular or plural names
/// automatically, so that the user does not have to perform explicit
/// decoding configuration.
///
/// Those plural or singular names are not decided when the association is
/// defined. For example, the Author.books association, which looks plural, may
/// actually generate "book" or "books" depending on the context:
///
///     struct Author: TableRecord {
///         static let books = hasMany(Book.self)
///     }
///     struct Book: TableRecord {
///     }
///
///     // "books"
///     struct AuthorInfo: FetchableRecord, Decodable {
///         var author: Author
///         var books: [Book]
///     }
///     let request = Author.including(all: Author.books)
///     let authorInfos = try AuthorInfo.fetchAll(db, request)
///
///     // "book"
///     struct AuthorInfo: FetchableRecord, Decodable {
///         var author: Author
///         var book: Book
///     }
///     let request = Author.including(required: Author.books)
///     let authorInfos = try AuthorInfo.fetchAll(db, request)
///
///     // "bookCount"
///     struct AuthorInfo: FetchableRecord, Decodable {
///         var author: Author
///         var bookCount: Int
///     }
///     let request = Author.annotated(with: Author.books.count)
///     let authorInfos = try AuthorInfo.fetchAll(db, request)
///
/// The SQLAssociationKey type aims at providing the necessary support for
/// those various inflections.
enum SQLAssociationKey: Refinable {
    /// A key that is inflected in singular and plural contexts.
    ///
    /// For example:
    ///
    ///     struct Author: TableRecord {
    ///         static let databaseTableName = "authors"
    ///     }
    ///     struct Book: TableRecord {
    ///         static let author = belongsTo(Author.self)
    ///     }
    ///
    ///     let request = Book.including(required: Book.author)
    ///     let row = try Row.fetchOne(db, request)!
    ///     row.scopes["author"]  // singularized "authors" table name
    case inflected(String)

    /// A key that is inflected in plural contexts, but strictly honors
    /// the user-provided name in singular contexts.
    ///
    /// For example:
    ///
    ///     struct Country: TableRecord {
    ///         static let demographics = hasOne(Demographics.self, key: "demographics")
    ///     }
    ///
    ///     let request = Country.including(required: Country.demographics)
    ///     let row = try Row.fetchOne(db, request)!
    ///     row.scopes["demographics"]  // not singularized
    case fixedSingular(String)

    /// A key that is inflected in singular contexts, but strictly honors
    /// the user-provided name in plural contexts.
    /// See .inflected and .fixedSingular for some context.
    case fixedPlural(String)

    /// A key that is never inflected.
    case fixed(String)
}

extension SQLAssociationKey {

    var baseName: String {
        get {
            switch self {
            case .inflected(let name),
                .fixedSingular(let name),
                .fixedPlural(let name),
                .fixed(let name):
                return name
            }
        }
        set {
            switch self {
            case .inflected:
                self = .inflected(newValue)

            case .fixedSingular:
                self = .fixedSingular(newValue)

            case .fixedPlural:
                self = .fixedPlural(newValue)

            case .fixed:
                self = .fixed(newValue)
            }
        }
    }

    func name(singular: Bool) -> String {
        guard singular else {
            return pluralizedName
        }
        return singularizedName
    }

    var pluralizedName: String {
        switch self {
        case .inflected(let name):
            return name.pluralized

        case .fixedSingular(let name):
            return name.pluralized

        case .fixedPlural(let name):
            return name

        case .fixed(let name):
            return name
        }
    }

    var singularizedName: String {
        switch self {
        case .inflected(let name):
            return name.singularized

        case .fixedSingular(let name):
            return name

        case .fixedPlural(let name):
            return name.singularized

        case .fixed(let name):
            return name
        }
    }
}
