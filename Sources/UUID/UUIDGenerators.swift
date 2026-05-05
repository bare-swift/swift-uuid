// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

// Foundation is permitted internally per RFC-0001 (no Foundation in public API).
import Foundation

extension UUID {
    /// Generate a random RFC 9562 v4 UUID, using the given random number
    /// generator. 122 random bits + 4-bit version (4) + 2-bit variant (10).
    public static func v4(using rng: inout some RandomNumberGenerator) -> UUID {
        var bytes = [UInt8](repeating: 0, count: 16)
        for i in stride(from: 0, to: 16, by: 8) {
            var word = rng.next()
            for j in 0..<8 {
                bytes[i + j] = UInt8(word & 0xFF)
                word >>= 8
            }
        }
        // Set version 4 in high nibble of byte 6.
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        // Set variant 10 in high bits of byte 8.
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(_validBytes: bytes)
    }

    /// Generate a random RFC 9562 v4 UUID using `SystemRandomNumberGenerator`.
    public static func v4() -> UUID {
        var rng = SystemRandomNumberGenerator()
        return v4(using: &rng)
    }

    /// Generate an RFC 9562 v7 UUID with the given Unix-epoch millisecond
    /// timestamp and the given random number generator.
    ///
    /// Layout (big-endian): 48-bit timestamp | 4-bit version (7) | 12-bit
    /// random | 2-bit variant (10) | 62-bit random.
    public static func v7(unixTimeMillis: UInt64, using rng: inout some RandomNumberGenerator) -> UUID {
        var bytes = [UInt8](repeating: 0, count: 16)
        // Bytes 0..<6: 48-bit timestamp big-endian.
        for i in 0..<6 {
            bytes[i] = UInt8((unixTimeMillis >> (40 - 8 * i)) & 0xFF)
        }
        // Bytes 6..<14 from word1; bytes 14..<16 from word2 (we only use 16 bits of word2).
        var word1 = rng.next()
        for j in 0..<8 {
            bytes[6 + j] = UInt8(word1 & 0xFF)
            word1 >>= 8
        }
        let word2 = rng.next()
        bytes[14] = UInt8(word2 & 0xFF)
        bytes[15] = UInt8((word2 >> 8) & 0xFF)
        // Version 7 in high nibble of byte 6.
        bytes[6] = (bytes[6] & 0x0F) | 0x70
        // Variant 10 in high bits of byte 8.
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(_validBytes: bytes)
    }

    /// Generate an RFC 9562 v7 UUID using the current wall-clock time
    /// (`Date().timeIntervalSince1970`) and `SystemRandomNumberGenerator`.
    public static func v7() -> UUID {
        var rng = SystemRandomNumberGenerator()
        let nowMillis = UInt64(_currentUnixTimeMillis())
        return v7(unixTimeMillis: nowMillis, using: &rng)
    }
}

@inline(__always)
func _currentUnixTimeMillis() -> Int64 {
    Int64((Date().timeIntervalSince1970 * 1000).rounded(.down))
}
