// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// A 128-bit ULID — 48-bit Unix-millisecond timestamp + 80 random bits,
/// represented in canonical 26-char Crockford Base32.
///
/// Sendable, Hashable, Equatable, CustomStringConvertible.
public struct ULID: Sendable, Hashable, Equatable, CustomStringConvertible {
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
}
