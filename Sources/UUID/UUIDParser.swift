// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: parses the canonical 36-character "8-4-4-4-12" UUID form.
enum UUIDParser {
    static let canonicalLength = 36
    static let hyphenIndices: Set<Int> = [8, 13, 18, 23]

    static func parse(_ string: String) throws(UUIDError) -> [UInt8] {
        let utf8 = Array(string.utf8)
        if utf8.count != canonicalLength {
            throw .invalidStringLength(utf8.count)
        }
        var output: [UInt8] = []
        output.reserveCapacity(16)
        var i = 0
        while i < canonicalLength {
            if hyphenIndices.contains(i) {
                if utf8[i] != 0x2D {  // '-'
                    throw .missingHyphen(atIndex: i)
                }
                i += 1
                continue
            }
            // Two hex digits → one byte.
            let hi = try nibble(utf8[i], at: i)
            let lo = try nibble(utf8[i + 1], at: i + 1)
            output.append((hi << 4) | lo)
            i += 2
        }
        return output
    }

    static func nibble(_ byte: UInt8, at idx: Int) throws(UUIDError) -> UInt8 {
        switch byte {
        case 0x30...0x39: return byte &- 0x30                  // '0'-'9'
        case 0x41...0x46: return byte &- 0x41 &+ 10            // 'A'-'F'
        case 0x61...0x66: return byte &- 0x61 &+ 10            // 'a'-'f'
        default: throw .invalidHexCharacter(byte: byte, atIndex: idx)
        }
    }
}
