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

    /// Stub — replaced in Task 7.
    public var description: String {
        "00000000-0000-0000-0000-000000000000"
    }
}
