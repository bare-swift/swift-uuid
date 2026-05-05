// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID.version and UUID.variant")
struct UUIDVersionVariantTests {
    // RFC 9562 example v4 UUID: byte 6 high nibble is 4
    @Test("v4 example: version is .v4, variant is .rfc9562")
    func v4Example() throws {
        let u = try UUID("550e8400-e29b-41d4-a716-446655440000")
        #expect(u.version == .v4)
        #expect(u.variant == .rfc9562)
    }

    // RFC 9562 example v7 UUID: byte 6 high nibble is 7
    @Test("v7 example: version is .v7, variant is .rfc9562")
    func v7Example() throws {
        let u = try UUID("017f22e2-79b0-7cc3-98c4-dc0c0c07398f")
        #expect(u.version == .v7)
        #expect(u.variant == .rfc9562)
    }

    @Test("nilUUID has nil version and .ncs variant")
    func nilUUIDVersion() {
        #expect(UUID.nilUUID.version == nil)
        // The Nil UUID's variant bits are 0b00... → NCS variant per RFC 9562 §4.1
        #expect(UUID.nilUUID.variant == .ncs)
    }

    @Test("maxUUID has nil version and .future variant")
    func maxUUIDVersion() {
        #expect(UUID.maxUUID.version == nil)
        // 0xFF top bits 111... → reserved/future
        #expect(UUID.maxUUID.variant == .future)
    }

    @Test("Version raw values match RFC")
    func versionRawValues() {
        #expect(UUID.Version.v1.rawValue == 1)
        #expect(UUID.Version.v3.rawValue == 3)
        #expect(UUID.Version.v4.rawValue == 4)
        #expect(UUID.Version.v5.rawValue == 5)
        #expect(UUID.Version.v6.rawValue == 6)
        #expect(UUID.Version.v7.rawValue == 7)
        #expect(UUID.Version.v8.rawValue == 8)
    }
}
