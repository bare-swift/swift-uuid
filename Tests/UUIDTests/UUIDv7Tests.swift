// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("UUID.v7")
struct UUIDv7Tests {
    struct CountingRNG: RandomNumberGenerator {
        var next64: UInt64
        mutating func next() -> UInt64 {
            defer { next64 = next64 &+ 1 }
            return next64
        }
    }

    @Test("v7 sets version to 7 and variant to RFC 9562")
    func versionAndVariant() {
        let u = UUID.v7()
        #expect(u.version == .v7)
        #expect(u.variant == .rfc9562)
    }

    @Test("v7 timestamp round-trips through the high 48 bits")
    func timestampRoundTrip() {
        // 2026-05-05 00:00:00 UTC = 1778025600000 ms
        let ts: UInt64 = 1_778_025_600_000
        var rng = CountingRNG(next64: 0xDEAD_BEEF_CAFE_BABE)
        let u = UUID.v7(unixTimeMillis: ts, using: &rng)

        // First 6 bytes encode the timestamp in big-endian.
        var recovered: UInt64 = 0
        for i in 0..<6 {
            recovered = (recovered << 8) | UInt64(u.bytes[i])
        }
        #expect(recovered == ts)
    }

    @Test("two v7 generated at the same timestamp differ in random bits")
    func sameTimestampDifferentRandom() {
        let ts: UInt64 = 1_700_000_000_000
        var rng1 = CountingRNG(next64: 1)
        var rng2 = CountingRNG(next64: 100)
        let a = UUID.v7(unixTimeMillis: ts, using: &rng1)
        let b = UUID.v7(unixTimeMillis: ts, using: &rng2)
        // Same timestamp prefix:
        #expect(Array(a.bytes[0..<6]) == Array(b.bytes[0..<6]))
        // Different random suffix:
        #expect(a != b)
    }

    @Test("two v7 generated 1ms apart are byte-comparable in time order")
    func sortableByTime() {
        let ts1: UInt64 = 1_000_000_000_000
        let ts2: UInt64 = 1_000_000_000_001
        var rng1 = CountingRNG(next64: 0xFFFFFFFFFFFFFFFF)  // last byte all-1s
        var rng2 = CountingRNG(next64: 0)                    // last byte all-0s
        let earlier = UUID.v7(unixTimeMillis: ts1, using: &rng1)
        let later = UUID.v7(unixTimeMillis: ts2, using: &rng2)
        // Lex compare bytes: earlier < later despite earlier having maxed-out random tail
        #expect(earlier.bytes.lexicographicallyPrecedes(later.bytes))
    }

    @Test("v7 round-trips through description")
    func roundTrip() throws {
        let u = UUID.v7()
        let parsed = try UUID(u.description)
        #expect(parsed == u)
    }
}
