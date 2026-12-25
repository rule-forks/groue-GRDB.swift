import Foundation

private struct DatabaseValueDecodingContainer: SingleValueDecodingContainer {
    let dbValue: DatabaseValue
    let codingPath: [any CodingKey]
}

private struct DatabaseValueDecoder: Decoder {
    let dbValue: DatabaseValue
    let codingPath: [any CodingKey]
}

extension DatabaseValueConvertible where Self: Decodable {
    public static func fromDatabaseValue(_ databaseValue: DatabaseValue) -> Self? {
        do {
            return try self.init(from: DatabaseValueDecoder(dbValue: databaseValue, codingPath: []))
        } catch is JSONRequiredError {
            guard let data = Data.fromDatabaseValue(databaseValue) else {
                return nil
            }
            return try? databaseJSONDecoder().decode(Self.self, from: data)
        } catch {
            return nil
        }
    }
}

extension DatabaseValueConvertible where Self: Decodable & RawRepresentable, Self.RawValue: DatabaseValueConvertible {
    public static func fromDatabaseValue(_ databaseValue: DatabaseValue) -> Self? {
        // Preserve custom database decoding
        return RawValue.fromDatabaseValue(databaseValue).flatMap { self.init(rawValue: $0) }
    }
}

extension DatabaseValueDecodingContainer {

    /// Decodes a null value.
    ///
    /// - returns: Whether the encountered value was null.
    func decodeNil() -> Bool { dbValue.isNull }

    /// Decodes a single value of the given type.
    ///
    /// - parameter type: The type to decode as.
    /// - returns: A value of the requested type.
    /// - throws: `DecodingError.typeMismatch` if the encountered encoded value
    ///   cannot be converted to the requested type.
    /// - throws: `DecodingError.valueNotFound` if the encountered encoded value is null.
    func decode(_ type: Bool.Type) throws -> Bool {
        guard let result = Bool.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Int.Type) throws -> Int {
        guard let result = Int.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Int8.Type) throws -> Int8 {
        guard let result = Int8.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Int16.Type) throws -> Int16 {
        guard let result = Int16.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Int32.Type) throws -> Int32 {
        guard let result = Int32.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Int64.Type) throws -> Int64 {
        guard let result = Int64.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: UInt.Type) throws -> UInt {
        guard let result = UInt.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: UInt8.Type) throws -> UInt8 {
        guard let result = UInt8.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: UInt16.Type) throws -> UInt16 {
        guard let result = UInt16.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: UInt32.Type) throws -> UInt32 {
        guard let result = UInt32.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: UInt64.Type) throws -> UInt64 {
        guard let result = UInt64.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Float.Type) throws -> Float {
        guard let result = Float.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: Double.Type) throws -> Double {
        guard let result = Double.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    func decode(_ type: String.Type) throws -> String {
        guard let result = String.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        return result
    }

    /// Decodes a single value of the given type.
    ///
    /// - parameter type: The type to decode as.
    /// - returns: A value of the requested type.
    /// - throws: `DecodingError.typeMismatch` if the encountered encoded value
    ///   cannot be converted to the requested type.
    /// - throws: `DecodingError.valueNotFound` if the encountered encoded value is null.
    func decode<T>(_ type: T.Type) throws -> T where T: Decodable {
        guard let type = T.self as? any DatabaseValueConvertible.Type else {
            return try T(from: DatabaseValueDecoder(dbValue: dbValue, codingPath: codingPath))
        }
        // Prefer DatabaseValueConvertible decoding over Decodable.
        // This allows custom database decoding, such as decoding Date from
        // String, for example.
        guard let result = type.fromDatabaseValue(dbValue) else {
            throw DecodingError.dataCorruptedError(in: self, debugDescription: "value mismatch")
        }
        guard let decoded = result as? T else { preconditionFailure("the type is the one asked for") }
        return decoded
    }
}

extension DatabaseValueDecoder {
    var userInfo: [CodingUserInfoKey: Any] { [:] }

    func container<Key>(keyedBy type: Key.Type) throws -> KeyedDecodingContainer<Key> {
        // We need to switch to JSON decoding
        throw JSONRequiredError()
    }

    func unkeyedContainer() throws -> any UnkeyedDecodingContainer {
        // We need to switch to JSON decoding
        throw JSONRequiredError()
    }

    func singleValueContainer() throws -> any SingleValueDecodingContainer {
        DatabaseValueDecodingContainer(dbValue: dbValue, codingPath: codingPath)
    }
}
