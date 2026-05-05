// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("ULID struct + parse/format")
struct ULIDStructTests {
    @Test("init(bytes:) accepts exactly 16 bytes")
    func initBytesAccepts16() throws {
        let u = try ULID(bytes: Array(repeating: UInt8(0xCD), count: 16))
        #expect(u.bytes.count == 16)
    }

    @Test("init(bytes:) rejects wrong length")
    func initBytesRejectsWrongLength() {
        #expect(throws: ULIDError.invalidByteCount(15)) {
            try ULID(bytes: Array(repeating: UInt8(0), count: 15))
        }
    }

    @Test("description is 26 chars Crockford Base32")
    func descriptionIs26Chars() throws {
        let u = try ULID(bytes: Array(repeating: UInt8(0), count: 16))
        #expect(u.description.count == 26)
        #expect(u.description == String(repeating: "0", count: 26))
    }

    @Test("init(_:) parses 26-char Crockford Base32")
    func initParsesString() throws {
        let bytes: [UInt8] = (0..<16).map { UInt8($0) }
        let original = try ULID(bytes: bytes)
        let parsed = try ULID(original.description)
        #expect(parsed == original)
    }

    @Test("ULID is Sendable + Hashable + Equatable")
    func conformances() throws {
        let a = try ULID(bytes: Array(repeating: UInt8(0xAB), count: 16))
        let b = try ULID(bytes: Array(repeating: UInt8(0xAB), count: 16))
        #expect(a == b)
        #expect(a.hashValue == b.hashValue)
        let _: any Sendable = a
    }

    @Test("unixTimeMillis reads the high 48 bits")
    func unixTimeMillis() throws {
        // 1700000000000 ms = 0x018B57B6D000
        let bytes: [UInt8] = [
            0x01, 0x8B, 0x57, 0xB6, 0xD0, 0x00,  // timestamp 1700000000000
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        ]
        let u = try ULID(bytes: bytes)
        #expect(u.unixTimeMillis == 1_700_000_000_000)
    }
}
