public import Foundation

// Import C SQLite functions
#if GRDBCIPHER  // CocoaPods (SQLCipher subspec)
    public import SQLCipher
#elseif GRDBFRAMEWORK  // GRDB.xcodeproj or CocoaPods (standard subspec)
    public import SQLite3
#elseif GRDBCUSTOMSQLITE  // GRDBCustom Framework
#elseif SQLCipher
    public import SQLCipher
#else  // Default SPM trait must be the default. It impossible to detect from Xcode.
    public import GRDBSQLite
#endif

/// NSUUID adopts DatabaseValueConvertible
extension NSUUID: DatabaseValueConvertible {
    /// Returns a BLOB database value containing the uuid bytes.
    public var databaseValue: DatabaseValue {
        var uuidBytes = ContiguousArray(repeating: UInt8(0), count: 16)
        return uuidBytes.withUnsafeMutableBufferPointer { buffer in
            guard let baseAddress = buffer.baseAddress else { preconditionFailure("the buffer holds 16 bytes") }
            unsafe getBytes(baseAddress)
            return unsafe Data(bytes: baseAddress, count: 16).databaseValue
        }
    }

    /// Returns an `NSUUID` from the specified database value.
    ///
    /// If the database value contains a string, parses this string as a uuid.
    ///
    /// If the database value contains a data blob that contains 16 bytes,
    /// returns a uuid from those bytes.
    ///
    /// Otherwise, returns nil.
    public static func fromDatabaseValue(_ dbValue: DatabaseValue) -> Self? {
        switch dbValue.storage {
        case .blob(let data) where data.count == 16:
            return unsafe data.withUnsafeBytes {
                #if canImport(Darwin)
                    unsafe self.init(uuidBytes: $0.bindMemory(to: UInt8.self).baseAddress)
                #else
                    guard let uuidBytes = unsafe $0.bindMemory(to: UInt8.self).baseAddress else {
                        return nil as Self?
                    }
                    return unsafe NSUUID(uuidBytes: uuidBytes) as? Self
                #endif
            }

        case .string(let string):
            return NSUUID(uuidString: string) as? Self

        default:
            return nil
        }
    }
}

/// UUID adopts DatabaseValueConvertible
extension UUID: DatabaseValueConvertible {
    /// Returns a BLOB database value containing the uuid bytes.
    public var databaseValue: DatabaseValue {
        withUnsafeBytes(of: uuid) {
            guard let baseAddress = $0.baseAddress else { preconditionFailure("a UUID has bytes") }
            return unsafe Data(bytes: baseAddress, count: $0.count).databaseValue
        }
    }

    /// Returns a `UUID` from the specified database value.
    ///
    /// If the database value contains a string, parses this string as a uuid.
    ///
    /// If the database value contains a data blob that contains 16 bytes,
    /// returns a uuid from those bytes.
    ///
    /// Otherwise, returns nil.
    public static func fromDatabaseValue(_ dbValue: DatabaseValue) -> UUID? {
        switch dbValue.storage {
        case .blob(let data) where data.count == 16:
            return unsafe data.withUnsafeBytes {
                guard let uuid = unsafe $0.bindMemory(to: uuid_t.self).first else {
                    preconditionFailure("the blob holds 16 bytes")
                }
                return UUID(uuid: uuid)
            }

        case .string(let string):
            return UUID(uuidString: string)

        default:
            return nil
        }
    }
}

extension UUID: StatementColumnConvertible {
    @inline(__always)
    @inlinable
    public init?(sqliteStatement: SQLiteStatement, index: CInt) {
        switch unsafe sqlite3_column_type(sqliteStatement, index) {
        case SQLITE_TEXT:
            let string = unsafe String(sqliteStatement: sqliteStatement, index: index)
            guard let uuid = UUID(uuidString: string) else {
                return nil
            }
            self.init(uuid: uuid.uuid)

        case SQLITE_BLOB:
            guard unsafe sqlite3_column_bytes(sqliteStatement, index) == 16,
                let blob = unsafe sqlite3_column_blob(sqliteStatement, index)
            else {
                return nil
            }
            unsafe self.init(uuid: blob.assumingMemoryBound(to: uuid_t.self).pointee)

        default:
            return nil
        }
    }
}
