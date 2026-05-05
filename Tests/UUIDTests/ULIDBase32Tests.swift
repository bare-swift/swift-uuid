// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("ULIDBase32 codec")
struct ULIDBase32Tests {
    @Test("alphabet is 32 chars: 0123456789ABCDEFGHJKMNPQRSTVWXYZ")
    func alphabet() {
        let expected = Array("0123456789ABCDEFGHJKMNPQRSTVWXYZ".utf8)
        #expect(ULIDBase32.alphabet == expected)
        #expect(ULIDBase32.alphabet.count == 32)
    }

    @Test("encode all-zero 16 bytes → 26 chars of '0'")
    func encodeAllZeros() {
        let zeros = [UInt8](repeating: 0, count: 16)
        let encoded = ULIDBase32.encode(zeros)
        #expect(encoded == String(repeating: "0", count: 26))
    }

    @Test("encode all-0xFF 16 bytes → '7' followed by 25 'Z' chars")
    func encodeAllOnes() {
        // 128 bits of 1s = 130-bit base32 with 2 high bits = 0 forced.
        // First char encodes 3 of the top 5 bits = top 3 are 111 = 7.
        // Remaining 25 chars all 'Z'.
        let ones = [UInt8](repeating: 0xFF, count: 16)
        let encoded = ULIDBase32.encode(ones)
        #expect(encoded.count == 26)
        #expect(encoded.first == "7")
        #expect(encoded.dropFirst().allSatisfy { $0 == "Z" })
    }

    @Test("decode all-zero string → 16 zero bytes")
    func decodeAllZeros() throws {
        let zeros = String(repeating: "0", count: 26)
        let decoded = try ULIDBase32.decode(zeros)
        #expect(decoded == [UInt8](repeating: 0, count: 16))
    }

    @Test("encode → decode round trip on arbitrary bytes")
    func roundTrip() throws {
        let bytes: [UInt8] = [
            0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF,
            0xFE, 0xDC, 0xBA, 0x98, 0x76, 0x54, 0x32, 0x10,
        ]
        let encoded = ULIDBase32.encode(bytes)
        #expect(encoded.count == 26)
        let decoded = try ULIDBase32.decode(encoded)
        #expect(decoded == bytes)
    }

    @Test("decode accepts lowercase forms")
    func decodeLowercase() throws {
        let bytes: [UInt8] = (0..<16).map { UInt8($0) }
        let upper = ULIDBase32.encode(bytes)
        let lower = upper.lowercased()
        #expect(try ULIDBase32.decode(lower) == bytes)
    }

    @Test("decode rejects wrong length")
    func decodeWrongLength() {
        #expect(throws: ULIDError.invalidStringLength(25)) {
            try ULIDBase32.decode(String(repeating: "0", count: 25))
        }
        #expect(throws: ULIDError.invalidStringLength(0)) {
            try ULIDBase32.decode("")
        }
    }

    @Test("decode rejects out-of-range first character (ULID overflow)")
    func decodeFirstCharOverflow() {
        // First char must be in 0..7 (its top 2 bits encode the unused high bits).
        // '8' encodes value 8 (0b01000) — top 2 bits would be 0b01 = nonzero → overflow.
        let bad = "8" + String(repeating: "0", count: 25)
        #expect(throws: ULIDError.firstCharacterOverflow) {
            try ULIDBase32.decode(bad)
        }
    }

    @Test("decode rejects characters outside the alphabet")
    func decodeInvalidChar() {
        // 'I' is not in the Crockford alphabet (no 0/O/I/L confusion in strict mode).
        let bad = "0I" + String(repeating: "0", count: 24)
        #expect(throws: ULIDError.self) {
            try ULIDBase32.decode(bad)
        }
    }
}
