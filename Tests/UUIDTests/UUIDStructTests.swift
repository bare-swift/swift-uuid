// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID struct + UUIDError")
struct UUIDStructTests {
    @Test("UUID is Sendable, Hashable, Equatable")
    func conformances() throws {
        let bytes: [UInt8] = Array(0..<16)
        let a = try UUID(bytes: bytes)
        let b = try UUID(bytes: bytes)
        let c = try UUID(bytes: Array(repeating: 0, count: 16))
        #expect(a == b)
        #expect(a != c)
        #expect(a.hashValue == b.hashValue)
        let _: any Sendable = a
    }

    @Test("init(bytes:) accepts exactly 16 bytes")
    func initBytesAccepts16() throws {
        let u = try UUID(bytes: Array(repeating: UInt8(0xAB), count: 16))
        #expect(u.bytes.count == 16)
        #expect(u.bytes.allSatisfy { $0 == 0xAB })
    }

    @Test("init(bytes:) rejects wrong length")
    func initBytesRejectsWrongLength() {
        #expect(throws: UUIDError.invalidByteCount(15)) {
            try UUID(bytes: Array(repeating: UInt8(0), count: 15))
        }
        #expect(throws: UUIDError.invalidByteCount(17)) {
            try UUID(bytes: Array(repeating: UInt8(0), count: 17))
        }
        #expect(throws: UUIDError.invalidByteCount(0)) {
            try UUID(bytes: [])
        }
    }

    @Test("init(bytes:) accepts any Sequence<UInt8>")
    func initBytesSequence() throws {
        let arr = ContiguousArray<UInt8>(repeating: UInt8(0xCD), count: 16)
        let u = try UUID(bytes: arr)
        #expect(u.bytes.allSatisfy { $0 == 0xCD })
    }

    @Test("nilUUID is all zeros")
    func nilUUID() {
        #expect(UUID.nilUUID.bytes == Array(repeating: UInt8(0), count: 16))
    }

    @Test("maxUUID is all 0xFF")
    func maxUUID() {
        #expect(UUID.maxUUID.bytes == Array(repeating: UInt8(0xFF), count: 16))
    }

    @Test("UUIDError is Sendable + Equatable + Error")
    func errorConformances() {
        let a: UUIDError = .invalidByteCount(15)
        let b: UUIDError = .invalidByteCount(15)
        #expect(a == b)
        let _: any Error = a
        let _: any Sendable = a
    }
}
