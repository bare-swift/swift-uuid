// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Internal: Crockford Base32 codec for 16-byte ULID values.
///
/// 26 base32 chars × 5 bits = 130 bits total. ULID values are 128 bits, so
/// we conceptually prepend 2 leading zero bits before encoding. The first
/// output char encodes (0, 0, bit0, bit1, bit2) of the input, where bit0 is
/// the MSB of byte 0. Subsequent chars each encode 5 input bits in big-endian
/// order.
enum ULIDBase32 {
    /// ASCII bytes of the Crockford alphabet.
    static let alphabet: [UInt8] = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ".utf8)

    /// Encode 16 bytes (128 bits) into a 26-char Crockford Base32 string.
    static func encode(_ bytes: [UInt8]) -> String {
        precondition(bytes.count == 16, "ULIDBase32.encode requires 16 bytes")
        var ascii = [UInt8](repeating: 0, count: 26)
        // For each output char, gather 5 input bits at logical bit positions
        // (c*5 - 2)..(c*5 + 3) where input bit indices < 0 are the implicit
        // leading zeros and bit index i = bit (7 - i%8) of bytes[i/8].
        for c in 0..<26 {
            var value: UInt8 = 0
            for bit in 0..<5 {
                let inputBitIdx = c * 5 + bit - 2
                if inputBitIdx >= 0 && inputBitIdx < 128 {
                    let byteIdx = inputBitIdx / 8
                    let bitInByte = 7 - (inputBitIdx % 8)
                    if (bytes[byteIdx] >> bitInByte) & 1 != 0 {
                        value |= (1 << (4 - bit))
                    }
                }
            }
            ascii[c] = alphabet[Int(value)]
        }
        return String(decoding: ascii, as: UTF8.self)
    }

    /// Decode a 26-char Crockford Base32 string into 16 bytes. Accepts the
    /// canonical alphabet in upper or lower case (strict mode — does not
    /// substitute I/L→1 or O→0).
    static func decode(_ string: String) throws(ULIDError) -> [UInt8] {
        let utf8 = Array(string.utf8)
        if utf8.count != 26 {
            throw .invalidStringLength(utf8.count)
        }
        var values = [UInt8](repeating: 0, count: 26)
        for i in 0..<26 {
            guard let v = decodeChar(utf8[i]) else {
                throw .invalidCharacter(byte: utf8[i], atIndex: i)
            }
            values[i] = v
        }
        // First char's top 2 bits must be zero (it carries only 3 bits of value).
        if values[0] > 7 {
            throw .firstCharacterOverflow
        }
        // Reverse of encode: for each input bit (0..128), find which char and
        // which bit-within-char it came from, and reassemble.
        var out = [UInt8](repeating: 0, count: 16)
        for inputBitIdx in 0..<128 {
            let c = (inputBitIdx + 2) / 5
            let bitInChar = (inputBitIdx + 2) % 5
            let bit = (values[c] >> (4 - bitInChar)) & 1
            if bit != 0 {
                let byteIdx = inputBitIdx / 8
                let bitInByte = 7 - (inputBitIdx % 8)
                out[byteIdx] |= (1 << bitInByte)
            }
        }
        return out
    }

    /// Strict Crockford decode: accepts the canonical alphabet in upper or
    /// lower case, rejects everything else (no I/L/O/U substitution in v0.1).
    static func decodeChar(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x30...0x39: return byte &- 0x30                          // '0'-'9' → 0..9
        case 0x41:        return 10                                    // 'A'
        case 0x42:        return 11
        case 0x43:        return 12
        case 0x44:        return 13
        case 0x45:        return 14
        case 0x46:        return 15
        case 0x47:        return 16
        case 0x48:        return 17
        case 0x4A:        return 18                                    // 'J' (skipping 'I')
        case 0x4B:        return 19
        case 0x4D:        return 20                                    // 'M' (skipping 'L')
        case 0x4E:        return 21
        case 0x50:        return 22                                    // 'P' (skipping 'O')
        case 0x51:        return 23
        case 0x52:        return 24
        case 0x53:        return 25
        case 0x54:        return 26
        case 0x56:        return 27                                    // 'V' (skipping 'U')
        case 0x57:        return 28
        case 0x58:        return 29
        case 0x59:        return 30
        case 0x5A:        return 31
        // Lowercase forms:
        case 0x61:        return 10
        case 0x62:        return 11
        case 0x63:        return 12
        case 0x64:        return 13
        case 0x65:        return 14
        case 0x66:        return 15
        case 0x67:        return 16
        case 0x68:        return 17
        case 0x6A:        return 18
        case 0x6B:        return 19
        case 0x6D:        return 20
        case 0x6E:        return 21
        case 0x70:        return 22
        case 0x71:        return 23
        case 0x72:        return 24
        case 0x73:        return 25
        case 0x74:        return 26
        case 0x76:        return 27
        case 0x77:        return 28
        case 0x78:        return 29
        case 0x79:        return 30
        case 0x7A:        return 31
        default:          return nil
        }
    }
}
