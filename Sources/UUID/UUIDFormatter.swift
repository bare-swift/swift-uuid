// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: formats 16 bytes into the canonical 36-character UUID string.
enum UUIDFormatter {
    /// Hyphens at the standard 8-4-4-4-12 split (after byte indices 4, 6, 8, 10).
    static let hyphenAfterByteIndex: Set<Int> = [4, 6, 8, 10]

    static func format(_ bytes: [UInt8], uppercase: Bool) -> String {
        var ascii: [UInt8] = []
        ascii.reserveCapacity(36)
        for (i, byte) in bytes.enumerated() {
            if hyphenAfterByteIndex.contains(i) {
                ascii.append(0x2D)  // '-'
            }
            let hi = byte >> 4
            let lo = byte & 0x0F
            if uppercase {
                ascii.append(asciiUpper(hi))
                ascii.append(asciiUpper(lo))
            } else {
                ascii.append(asciiLower(hi))
                ascii.append(asciiLower(lo))
            }
        }
        return String(decoding: ascii, as: UTF8.self)
    }

    static func asciiLower(_ nibble: UInt8) -> UInt8 {
        nibble < 10 ? (0x30 &+ nibble) : (0x61 &+ nibble &- 10)
    }

    static func asciiUpper(_ nibble: UInt8) -> UInt8 {
        nibble < 10 ? (0x30 &+ nibble) : (0x41 &+ nibble &- 10)
    }
}
