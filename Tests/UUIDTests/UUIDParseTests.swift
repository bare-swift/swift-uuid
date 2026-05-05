// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID parsing")
struct UUIDParseTests {
    @Test("parses the canonical lowercase form")
    func canonicalLowercase() throws {
        let u = try UUID("550e8400-e29b-41d4-a716-446655440000")
        let expected: [UInt8] = [
            0x55, 0x0e, 0x84, 0x00,
            0xe2, 0x9b,
            0x41, 0xd4,
            0xa7, 0x16,
            0x44, 0x66, 0x55, 0x44, 0x00, 0x00,
        ]
        #expect(u.bytes == expected)
    }

    @Test("parses the canonical uppercase form")
    func canonicalUppercase() throws {
        let u = try UUID("550E8400-E29B-41D4-A716-446655440000")
        let lower = try UUID("550e8400-e29b-41d4-a716-446655440000")
        #expect(u.bytes == lower.bytes)
    }

    @Test("parses mixed case")
    func mixedCase() throws {
        let u = try UUID("550e8400-E29B-41d4-A716-446655440000")
        let lower = try UUID("550e8400-e29b-41d4-a716-446655440000")
        #expect(u.bytes == lower.bytes)
    }

    @Test("parses the nil UUID")
    func nilUUID() throws {
        let u = try UUID("00000000-0000-0000-0000-000000000000")
        #expect(u == UUID.nilUUID)
    }

    @Test("parses the max UUID")
    func maxUUID() throws {
        let u = try UUID("ffffffff-ffff-ffff-ffff-ffffffffffff")
        #expect(u == UUID.maxUUID)
    }

    @Test("rejects wrong length")
    func wrongLength() {
        #expect(throws: UUIDError.invalidStringLength(35)) {
            try UUID("550e8400-e29b-41d4-a716-44665544000")  // 35 chars
        }
        #expect(throws: UUIDError.invalidStringLength(0)) {
            try UUID("")
        }
    }

    @Test("rejects missing hyphen at canonical position")
    func missingHyphen() {
        #expect(throws: UUIDError.missingHyphen(atIndex: 8)) {
            try UUID("550e8400e29b-41d4-a716-446655440000_")  // hyphen missing at idx 8
        }
    }

    @Test("rejects non-hex character")
    func nonHexCharacter() {
        // 'g' at index 0
        #expect(throws: UUIDError.invalidHexCharacter(byte: 0x67, atIndex: 0)) {
            try UUID("g50e8400-e29b-41d4-a716-446655440000")
        }
    }
}
