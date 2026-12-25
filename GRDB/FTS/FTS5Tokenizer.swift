#if SQLITE_ENABLE_FTS5
    // Import C SQLite functions
    #if GRDBCIPHER  // CocoaPods (SQLCipher subspec)
        import SQLCipher
    #elseif GRDBFRAMEWORK  // GRDB.xcodeproj or CocoaPods (standard subspec)
        import SQLite3
    #elseif GRDBCUSTOMSQLITE  // GRDBCustom Framework
    #elseif SQLCipher
    #else  // Default SPM trait must be the default. It impossible to detect from Xcode.
        import GRDBSQLite
    #endif

    import Foundation

    /// A low-level SQLite function that lets FTS5Tokenizer notify tokens.
    ///
    /// See ``FTS5Tokenizer/tokenize(context:tokenization:pText:nText:tokenCallback:)``.
public typealias FTS5TokenCallback = @convention(c) (
    _ context: UnsafeMutableRawPointer?,
    _ flags: CInt,
    _ pToken: UnsafePointer<CChar>?,
    _ nToken: CInt,
    _ iStart: CInt,
    _ iEnd: CInt)
    -> CInt

    /// The reason why FTS5 is requesting tokenization.
    ///
    /// See the `FTS5_TOKENIZE_*` constants in <https://www.sqlite.org/fts5.html#custom_tokenizers>.
    public struct FTS5Tokenization: OptionSet, Sendable {
        public let rawValue: CInt

        public init(rawValue: CInt) {
            self.rawValue = rawValue
        }
    }

    /// A type that implements a tokenizer for the ``FTS5`` full-text engine.
    ///
    /// You can instantiate tokenizers, including
    /// [built-in tokenizers](https://www.sqlite.org/fts5.html#tokenizers),
    /// with the ``Database/makeTokenizer(_:)`` method:
    ///
    /// ```swift
    /// try dbQueue.read { db in
    ///     let unicode61 = try db.makeTokenizer(.unicode61()) // FTS5Tokenizer
    /// }
    /// ```
    ///
    /// See [FTS5 Tokenizers](https://github.com/groue/GRDB.swift/blob/master/Documentation/FTS5Tokenizers.md)
    /// for more information.
    ///
    /// ## Topics
    ///
    /// ### Tokenizing Text
    ///
    /// - ``tokenize(document:)``
    /// - ``tokenize(query:)``
    /// - ``tokenize(context:tokenization:pText:nText:tokenCallback:)``
    /// - ``FTS5TokenCallback``
    public protocol FTS5Tokenizer: AnyObject {
        /// Tokenizes the text described by `pText` and `nText`, and
        /// passes found tokens to the `tokenCallback` function.
        ///
        /// It matches the `xTokenize` function documented at <https://www.sqlite.org/fts5.html#custom_tokenizers>
        ///
        /// - parameters:
        ///     - context: An opaque pointer that is the first argument to
        ///       the `tokenCallback` function
        ///     - tokenization: The reason why FTS5 is requesting tokenization.
        ///     - pText: The tokenized text bytes. May or may not be
        ///       nul-terminated.
        ///     - nText: The number of bytes in the tokenized text.
        ///     - tokenCallback: The function to call for each found token.
        ///       It matches the `xToken` callback at <https://www.sqlite.org/fts5.html#custom_tokenizers>
        func tokenize(
            context: UnsafeMutableRawPointer?,
            tokenization: FTS5Tokenization,
            pText: UnsafePointer<CChar>?,
            nText: CInt,
            tokenCallback: @escaping FTS5TokenCallback
        )
            -> CInt
    }

    private class TokenizeContext {
        var tokens: [(String, FTS5TokenFlags)] = []
    }

    extension FTS5Tokenizer {

        /// Tokenizes the string argument as a document that would be inserted into
        /// an FTS5 table.
        ///
        /// For example:
        ///
        /// ```swift
        /// let tokenizer = try db.makeTokenizer(.ascii())
        /// try tokenizer.tokenize(document: "foo bar") // [("foo", flags), ("bar", flags)]
        /// ```
        ///
        /// See also `tokenize(query:)`.
        ///
        /// - parameter string: The string to tokenize.
        /// - returns: An array of tokens and flags.
        /// - throws: An error if tokenization fails.
        public func tokenize(document string: String) throws -> [(token: String, flags: FTS5TokenFlags)] {
            try tokenize(string, for: .document)
        }

        /// Tokenizes the string argument as an FTS5 query.
        ///
        /// For example:
        ///
        /// ```swift
        /// let tokenizer = try db.makeTokenizer(.ascii())
        /// try tokenizer.tokenize(query: "foo bar") // [("foo", flags), ("bar", flags)]
        /// ```
        ///
        /// See also `tokenize(document:)`.
        ///
        /// - parameter string: The string to tokenize.
        /// - returns: An array of tokens and flags.
        /// - throws: An error if tokenization fails.
        public func tokenize(query string: String) throws -> [(token: String, flags: FTS5TokenFlags)] {
            try tokenize(string, for: .query)
        }

        /// Tokenizes the string argument.
        ///
        ///     let tokenizer = try db.makeTokenizer(.ascii())
        ///     try tokenizer.tokenize("foo bar", for: .document) // [("foo", flags), ("bar", flags)]
        ///
        /// - parameter string: The string to tokenize
        /// - parameter tokenization: The reason why tokenization is requested:
        ///     - .document: Tokenize like a document being inserted into an FTS table.
        ///     - .query: Tokenize like the search pattern of the MATCH operator.
        private func tokenize(
            _ string: String,
            for tokenization: FTS5Tokenization
        )
            throws -> [(token: String, flags: FTS5TokenFlags)]
        {
            try ContiguousArray(string.utf8).withUnsafeBufferPointer { buffer -> [(String, FTS5TokenFlags)] in
                guard let addr = buffer.baseAddress else {
                    return []
                }
                let pText = unsafe UnsafeMutableRawPointer(mutating: addr).assumingMemoryBound(to: CChar.self)
                let nText = CInt(buffer.count)

                var context = TokenizeContext()
                try withUnsafeMutablePointer(to: &context) { contextPointer in
                    let code = unsafe tokenize(
                        context: UnsafeMutableRawPointer(contextPointer),
                        tokenization: tokenization,
                        pText: pText,
                        nText: nText,
                        tokenCallback: { contextPointer, flags, pToken, nToken, _, _ in  // The fifth argument is `iStart`.
                            guard let contextPointer = unsafe contextPointer else {
                                return SQLITE_ERROR
                            }

                            // Extract token
                            guard
                                let token = unsafe pToken.flatMap({
                                    unsafe String(
                                        data: Data(
                                            bytesNoCopy: UnsafeMutableRawPointer(mutating: $0),
                                            count: Int(nToken),
                                            deallocator: .none
                                        ),
                                        encoding: .utf8
                                    )
                                })
                            else {
                                return SQLITE_OK
                            }

                            let context = unsafe contextPointer.assumingMemoryBound(to: TokenizeContext.self).pointee
                            context.tokens.append((token, FTS5TokenFlags(rawValue: flags)))
                            return SQLITE_OK
                        }
                    )
                    if code != SQLITE_OK {
                        throw DatabaseError(resultCode: code)
                    }
                }
                return context.tokens
            }
        }
    }

    extension Database {

        // MARK: - FTS5

        /// Private type that makes a pre-registered FTS5 tokenizer available
        /// through the FTS5Tokenizer protocol.
        @safe private final class FTS5RegisteredTokenizer: FTS5Tokenizer {
            let xTokenizer: fts5_tokenizer
            let tokenizerPointer: OpaquePointer

            init(xTokenizer: fts5_tokenizer, contextPointer: UnsafeMutableRawPointer?, arguments: [String]) throws {
                guard let xCreate = unsafe xTokenizer.xCreate else {
                    throw DatabaseError(message: "nil fts5_tokenizer.xCreate")
                }

                self.xTokenizer = xTokenizer

                var tokenizerPointer: OpaquePointer?
                let code: CInt
                if arguments.isEmpty {
                    code = unsafe xCreate(contextPointer, nil, 0, &tokenizerPointer)
                } else {
                    func withArrayOfCStrings<Result>(
                        _ input: [String],
                        _ output: inout ContiguousArray<UnsafePointer<CChar>>,
                        _ accessor: (ContiguousArray<UnsafePointer<CChar>>) -> Result
                    )
                        -> Result
                    {
                        guard unsafe output.count == input.count else {
                            return unsafe input[output.count].withCString { cString -> Result in
                                unsafe output.append(cString)
                                return unsafe withArrayOfCStrings(input, &output, accessor)
                            }
                        }
                        return unsafe accessor(output)
                    }
                    var cStrings = unsafe ContiguousArray<UnsafePointer<CChar>>()
                    unsafe cStrings.reserveCapacity(arguments.count)
                    code = unsafe withArrayOfCStrings(arguments, &cStrings) { cStrings in
                        cStrings.withUnsafeBufferPointer { azArg in
                            guard let firstArgument = azArg.baseAddress else { preconditionFailure("the argument list has a buffer") }
                            return unsafe xCreate(
                                contextPointer,
                                UnsafeMutablePointer(OpaquePointer(firstArgument)),
                                CInt(cStrings.count),
                                &tokenizerPointer
                            )
                        }
                    }
                }

                guard code == SQLITE_OK else {
                    throw DatabaseError(resultCode: code, message: "failed fts5_tokenizer.xCreate")
                }

                guard let tokenizerPointer = unsafe tokenizerPointer else {
                    throw DatabaseError(resultCode: code, message: "nil tokenizer")
                }
                unsafe self.tokenizerPointer = unsafe tokenizerPointer
            }

            deinit {
                if let delete = unsafe xTokenizer.xDelete {
                    unsafe delete(tokenizerPointer)
                }
            }

            func tokenize(
                context: UnsafeMutableRawPointer?,
                tokenization: FTS5Tokenization,
                pText: UnsafePointer<CChar>?,
                nText: CInt,
                tokenCallback: @escaping FTS5TokenCallback
            )
                -> CInt
            {
                guard let xTokenize = unsafe xTokenizer.xTokenize else {
                    return SQLITE_ERROR
                }
                return unsafe xTokenize(tokenizerPointer, context, CInt(tokenization), pText, nText, tokenCallback)
            }
        }

        /// Creates an FTS5 tokenizer, given its descriptor.
        ///
        /// For example:
        ///
        /// ```swift
        /// let unicode61 = try db.makeTokenizer(.unicode61())
        /// ```
        ///
        /// You can use this method when you implement a custom wrapper tokenizer
        /// with ``FTS5WrapperTokenizer``:
        ///
        /// ```swift
        /// final class MyTokenizer : FTS5WrapperTokenizer {
        ///     var wrappedTokenizer: FTS5Tokenizer
        ///
        ///     init(db: Database, arguments: [String]) throws {
        ///         wrappedTokenizer = try db.makeTokenizer(.unicode61())
        ///     }
        /// }
        /// ```
        ///
        /// It is a programmer error to use the tokenizer outside of a protected
        /// database queue, or after the database has been closed.
        public func makeTokenizer(_ descriptor: FTS5TokenizerDescriptor) throws -> any FTS5Tokenizer {
            let api = unsafe FTS5.api(self)

            let xTokenizerPointer: UnsafeMutablePointer<fts5_tokenizer> = .allocate(capacity: 1)
            defer { unsafe xTokenizerPointer.deallocate() }

            let contextHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?> = .allocate(capacity: 1)
            defer { unsafe contextHandle.deallocate() }

            guard let xFindTokenizer = unsafe api.pointee.xFindTokenizer else { preconditionFailure("FTS5 has xFindTokenizer") }
            let code = unsafe xFindTokenizer(
                UnsafeMutablePointer(mutating: api),
                descriptor.name,
                contextHandle,
                xTokenizerPointer
            )

            guard code == SQLITE_OK else {
                throw DatabaseError(resultCode: code)
            }

            let contextPointer = unsafe contextHandle.pointee
            return try unsafe FTS5RegisteredTokenizer(
                xTokenizer: xTokenizerPointer.pointee,
                contextPointer: contextPointer,
                arguments: descriptor.arguments
            )
        }
    }

    extension FTS5Tokenization {

        /// `FTS5_TOKENIZE_QUERY`
        public static let query = FTS5Tokenization(rawValue: FTS5_TOKENIZE_QUERY)

        /// `FTS5_TOKENIZE_PREFIX`
        public static let prefix = FTS5Tokenization(rawValue: FTS5_TOKENIZE_PREFIX)

        /// `FTS5_TOKENIZE_DOCUMENT`
        public static let document = FTS5Tokenization(rawValue: FTS5_TOKENIZE_DOCUMENT)

        /// `FTS5_TOKENIZE_AUX`
        public static let aux = FTS5Tokenization(rawValue: FTS5_TOKENIZE_AUX)
    }

    extension CInt {
        /// The `FTS5_TOKENIZE_…` flags of the tokenization.
        fileprivate init(_ tokenization: FTS5Tokenization) {
            self = tokenization.rawValue
        }
    }
#endif
