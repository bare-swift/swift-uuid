// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID formatting")
struct UUIDFormatTests {
    @Test("description is canonical lowercase")
    func descriptionLowercase() throws {
        let u = try UUID("550E8400-E29B-41D4-A716-446655440000")
        #expect(u.description == "550e8400-e29b-41d4-a716-446655440000")
    }

    @Test("uppercaseDescription is canonical uppercase")
    func uppercaseDescription() throws {
        let u = try UUID("550e8400-e29b-41d4-a716-446655440000")
        #expect(u.uppercaseDescription == "550E8400-E29B-41D4-A716-446655440000")
    }

    @Test("nilUUID prints 00000000-0000-0000-0000-000000000000")
    func nilFormat() {
        #expect(UUID.nilUUID.description == "00000000-0000-0000-0000-000000000000")
    }

    @Test("maxUUID prints ffffffff-ffff-ffff-ffff-ffffffffffff")
    func maxFormat() {
        #expect(UUID.maxUUID.description == "ffffffff-ffff-ffff-ffff-ffffffffffff")
    }

    @Test("description is round-trip stable")
    func roundTrip() throws {
        let original = "fedcba98-7654-3210-89ab-cdef01234567"
        let u = try UUID(original)
        #expect(u.description == original)
    }
}
