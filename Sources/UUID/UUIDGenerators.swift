// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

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
}
