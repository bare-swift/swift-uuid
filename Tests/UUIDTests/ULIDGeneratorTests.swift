// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

@Suite("ULID.generate")
struct ULIDGeneratorTests {
    struct CountingRNG: RandomNumberGenerator {
        var next64: UInt64
        mutating func next() -> UInt64 {
            defer { next64 = next64 &+ 1 }
            return next64
        }
    }

    @Test("generate produces a 26-char string")
    func generateShape() {
        let u = ULID.generate()
        #expect(u.description.count == 26)
    }

    @Test("generate(unixTimeMillis:using:) embeds the timestamp")
    func explicitTimestamp() {
        let ts: UInt64 = 1_700_000_000_000
        var rng = CountingRNG(next64: 0x1234_5678_9ABC_DEF0)
        let u = ULID.generate(unixTimeMillis: ts, using: &rng)
        #expect(u.unixTimeMillis == ts)
    }

    @Test("two generates at the same timestamp differ in random bits")
    func differentRandomTails() {
        let ts: UInt64 = 1_700_000_000_000
        var rng1 = CountingRNG(next64: 1)
        var rng2 = CountingRNG(next64: 100)
        let a = ULID.generate(unixTimeMillis: ts, using: &rng1)
        let b = ULID.generate(unixTimeMillis: ts, using: &rng2)
        #expect(Array(a.bytes[0..<6]) == Array(b.bytes[0..<6]))
        #expect(a != b)
    }

    @Test("two generates 1ms apart sort lexicographically by description")
    func sortableByTime() {
        var rng1 = CountingRNG(next64: 0xFFFFFFFFFFFFFFFF)
        var rng2 = CountingRNG(next64: 0)
        let earlier = ULID.generate(unixTimeMillis: 1_000_000_000_000, using: &rng1)
        let later   = ULID.generate(unixTimeMillis: 1_000_000_000_001, using: &rng2)
        #expect(earlier.description < later.description)
    }

    @Test("generate round-trips through description")
    func roundTrip() throws {
        let u = ULID.generate()
        let parsed = try ULID(u.description)
        #expect(parsed == u)
    }
}
