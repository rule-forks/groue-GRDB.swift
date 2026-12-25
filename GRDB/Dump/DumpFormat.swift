/// A type that prints database rows.
///
/// Types that conform to `DumpFormat` feed the printing methods such as
/// ``DatabaseReader/dumpContent(format:to:)`` and
/// ``Database/dumpSQL(_:format:to:)``.
///
/// Most built-in formats are inspired by the
/// [output formats of the SQLite command line tool](https://sqlite.org/cli.html#changing_output_formats).
///
/// ## Topics
///
/// ### Built-in Formats
///
/// - ``debug(header:separator:nullValue:)``
/// - ``json(encoder:)``
/// - ``line(nullValue:)``
/// - ``list(header:separator:nullValue:)``
/// - ``quote(header:separator:)``
///
/// ### Supporting Types
///
/// - ``DebugDumpFormat``
/// - ``JSONDumpFormat``
/// - ``LineDumpFormat``
/// - ``ListDumpFormat``
/// - ``QuoteDumpFormat``
/// - ``DumpStream``
///
/// ### Implementing a custom format
///
/// [**🔥 EXPERIMENTAL**](https://github.com/groue/GRDB.swift/blob/master/README.md#what-are-experimental-features)
///
/// - ``writeRow(_:statement:to:)``
/// - ``finalize(_:statement:to:)``
public protocol DumpFormat {
    /// Writes a row from the given statement.
    ///
    /// - Parameters:
    ///   - db: A connection to the database
    ///   - statement: The iterated statement
    ///   - stream: A stream for text output.
    mutating func writeRow(
        _ db: Database,
        statement: Statement,
        to stream: inout DumpStream
    ) throws

    /// All rows from the statement have been printed.
    ///
    /// - Parameters:
    ///   - db: A connection to the database
    ///   - statement: The statement that was iterated.
    ///   - stream: A stream for text output.
    mutating func finalize(
        _ db: Database,
        statement: Statement,
        to stream: inout DumpStream
    )
}

extension TextOutputStream {
    mutating func writeln(_ string: String) {
        write(string)
        write("\n")
    }
}

extension String {
    func leftPadding(toLength newLength: Int, withPad padString: String) -> String {
        precondition(padString.count == 1)
        guard count >= newLength else {
            return String(repeating: padString, count: newLength - count) + self
        }
        let startIndex = index(startIndex, offsetBy: count - newLength)
        return String(self[startIndex...])
    }
}
