// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// A 128-bit Universally Unique Identifier per RFC 9562.
///
/// Stored as 16 bytes in canonical big-endian order. `Sendable`, `Hashable`,
/// `Equatable`, `CustomStringConvertible`. No Foundation in the public API.
///
/// > Note: If you also `import Foundation`, disambiguate with `UUID.UUID`
/// > vs `Foundation.UUID`.
public struct UUID: Sendable, Hashable, Equatable, CustomStringConvertible {
    /// The 16 raw bytes in canonical order. Always exactly 16 elements.
    public let bytes: [UInt8]

    /// Internal init for known-valid 16-byte arrays. Doesn't throw.
    init(_validBytes bytes: [UInt8]) {
        self.bytes = bytes
    }

    /// Construct from 16 bytes in canonical big-endian order.
    /// - Throws: ``UUIDError/invalidByteCount(_:)`` if the sequence isn't
    ///   exactly 16 bytes.
    public init(bytes: some Sequence<UInt8>) throws(UUIDError) {
        let arr = Array(bytes)
        if arr.count != 16 {
            throw .invalidByteCount(arr.count)
        }
        self.bytes = arr
    }

    /// Parse the canonical 36-character "8-4-4-4-12" hex form, accepting
    /// upper, lower, or mixed case.
    public init(_ string: String) throws(UUIDError) {
        self.bytes = try UUIDParser.parse(string)
    }

    /// The Nil UUID (all zeros) — RFC 9562 §5.9.
    public static let nilUUID = UUID(_validBytes: Array(repeating: 0, count: 16))

    /// The Max UUID (all 0xFF) — RFC 9562 §5.10.
    public static let maxUUID = UUID(_validBytes: Array(repeating: 0xFF, count: 16))

    /// Canonical lowercase 36-character form (e.g.
    /// "550e8400-e29b-41d4-a716-446655440000").
    public var description: String {
        UUIDFormatter.format(bytes, uppercase: false)
    }

    /// Canonical uppercase 36-character form.
    public var uppercaseDescription: String {
        UUIDFormatter.format(bytes, uppercase: true)
    }

    /// RFC 9562 UUID version. Read from the high nibble of byte 6.
    public enum Version: Int, Sendable, Equatable, Hashable {
        case v1 = 1
        case v3 = 3
        case v4 = 4
        case v5 = 5
        case v6 = 6
        case v7 = 7
        case v8 = 8
    }

    /// RFC 9562 UUID variant. Read from the high bits of byte 8.
    public enum Variant: Sendable, Equatable, Hashable {
        /// Apollo NCS legacy variant (0b0xx...).
        case ncs
        /// RFC 4122 / 9562 variant (0b10x...). The dominant variant in modern use.
        case rfc9562
        /// Microsoft GUID legacy variant (0b110...).
        case microsoft
        /// Reserved for future use (0b111...).
        case future
    }

    /// The version field, or `nil` if the high nibble of byte 6 isn't a
    /// recognized RFC 9562 version (1, 3, 4, 5, 6, 7, or 8).
    public var version: Version? {
        let nibble = bytes[6] >> 4
        return Version(rawValue: Int(nibble))
    }

    /// The variant field, derived from the high bits of byte 8.
    public var variant: Variant {
        let byte = bytes[8]
        if byte & 0b1000_0000 == 0 { return .ncs }            // 0b0xx
        if byte & 0b0100_0000 == 0 { return .rfc9562 }        // 0b10x
        if byte & 0b0010_0000 == 0 { return .microsoft }      // 0b110
        return .future                                         // 0b111
    }
}
