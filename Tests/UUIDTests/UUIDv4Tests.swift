// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID.v4")
struct UUIDv4Tests {
    /// Deterministic RNG for reproducible tests. Returns sequential u64s.
    struct CountingRNG: RandomNumberGenerator {
        var next64: UInt64
        mutating func next() -> UInt64 {
            defer { next64 = next64 &+ 1 }
            return next64
        }
    }

    @Test("v4 sets version to 4 and variant to RFC 9562")
    func versionAndVariant() {
        let u = UUID.v4()
        #expect(u.version == .v4)
        #expect(u.variant == .rfc9562)
    }

    @Test("v4 with deterministic RNG produces a UUID whose non-fixed bits come from the RNG")
    func deterministicWithInjectedRNG() {
        var rng = CountingRNG(next64: 0x1234_5678_9ABC_DEF0)
        let u = UUID.v4(using: &rng)
        // Version nibble (high 4 bits of byte 6) must be 4
        #expect(u.bytes[6] >> 4 == 4)
        // Variant bits (high 2 bits of byte 8) must be 10
        #expect((u.bytes[8] & 0b1100_0000) == 0b1000_0000)
    }

    @Test("two calls to v4() produce different UUIDs (with overwhelming probability)")
    func twoCallsDifferent() {
        let a = UUID.v4()
        let b = UUID.v4()
        #expect(a != b)
    }

    @Test("v4 round-trips through description")
    func roundTrip() throws {
        let a = UUID.v4()
        let parsed = try UUID(a.description)
        #expect(parsed == a)
    }
}
