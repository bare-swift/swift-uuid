// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// A 128-bit ULID — 48-bit Unix-millisecond timestamp + 80 random bits,
/// represented in canonical 26-char Crockford Base32.
///
/// Sendable, Hashable, Comparable, CustomStringConvertible. Ordering is
/// byte-wise, which matches the order of the canonical string form.
public struct ULID: Sendable, Hashable, Comparable, CustomStringConvertible {
    /// Raw 16 bytes: bytes[0..6] are the big-endian timestamp;
    /// bytes[6..16] are random.
    public let bytes: [UInt8]

    init(_validBytes bytes: [UInt8]) {
        self.bytes = bytes
    }

    /// Construct from 16 raw bytes.
    /// - Throws: ``ULIDError/invalidByteCount(_:)`` if not 16 bytes.
    public init(bytes: some Sequence<UInt8>) throws(ULIDError) {
        let arr = Array(bytes)
        if arr.count != 16 {
            throw .invalidByteCount(arr.count)
        }
        self.bytes = arr
    }

    /// Parse a 26-char Crockford Base32 string.
    public init(_ string: String) throws(ULIDError) {
        self.bytes = try ULIDBase32.decode(string)
    }

    /// Canonical 26-char Crockford Base32 (uppercase) representation.
    public var description: String {
        ULIDBase32.encode(bytes)
    }

    /// Read the 48-bit Unix-millisecond timestamp (the high 6 bytes).
    public var unixTimeMillis: UInt64 {
        var ts: UInt64 = 0
        for i in 0..<6 {
            ts = (ts << 8) | UInt64(bytes[i])
        }
        return ts
    }

    /// The nil ULID, with all 128 bits zero (`00000000000000000000000000`).
    public static let nilULID = ULID(_validBytes: Array(repeating: 0, count: 16))

    /// The largest ULID, with all 128 bits set (`7ZZZZZZZZZZZZZZZZZZZZZZZZZ`).
    public static let maxULID = ULID(_validBytes: Array(repeating: 0xFF, count: 16))

    /// Whether every bit of this ULID is zero.
    public var isNil: Bool {
        bytes.allSatisfy { $0 == 0 }
    }

    /// The 80 random bits (the low 10 bytes).
    public var randomBytes: ArraySlice<UInt8> {
        bytes[6..<16]
    }

    /// This ULID with its 80-bit random part increased by one and the
    /// timestamp unchanged, or `nil` if the random part is already all ones.
    public func incremented() -> ULID? {
        var out = bytes
        var i = 15
        while i >= 6 {
            if out[i] == 0xFF {
                out[i] = 0
                i -= 1
            } else {
                out[i] += 1
                return ULID(_validBytes: out)
            }
        }
        return nil
    }

    public static func < (lhs: ULID, rhs: ULID) -> Bool {
        lhs.bytes.lexicographicallyPrecedes(rhs.bytes)
    }
}
