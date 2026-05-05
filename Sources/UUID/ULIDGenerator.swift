// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension ULID {
    /// Generate a ULID with the given Unix-epoch millisecond timestamp and
    /// random number generator.
    public static func generate(unixTimeMillis: UInt64, using rng: inout some RandomNumberGenerator) -> ULID {
        var bytes = [UInt8](repeating: 0, count: 16)
        // Bytes 0..<6: 48-bit timestamp big-endian.
        for i in 0..<6 {
            bytes[i] = UInt8((unixTimeMillis >> (40 - 8 * i)) & 0xFF)
        }
        // Bytes 6..<14 from word1; bytes 14..<16 from word2.
        var word1 = rng.next()
        for j in 0..<8 {
            bytes[6 + j] = UInt8(word1 & 0xFF)
            word1 >>= 8
        }
        let word2 = rng.next()
        bytes[14] = UInt8(word2 & 0xFF)
        bytes[15] = UInt8((word2 >> 8) & 0xFF)
        return ULID(_validBytes: bytes)
    }

    /// Generate a ULID using the current wall-clock time and
    /// `SystemRandomNumberGenerator`.
    public static func generate() -> ULID {
        var rng = SystemRandomNumberGenerator()
        let nowMillis = UInt64(_currentUnixTimeMillis())
        return generate(unixTimeMillis: nowMillis, using: &rng)
    }
}
