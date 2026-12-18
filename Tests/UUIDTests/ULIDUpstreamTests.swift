// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import UUID

/// Vectors from the `ulid` crate (ulid-rs 1.1.4): `src/base32.rs`,
/// `src/lib.rs`, `src/generator.rs` and `src/uuid.rs` inline tests.
@Suite("ULID upstream vectors (ulid-rs)")
struct ULIDUpstreamTests {
    static func bytes(_ hex: String) -> [UInt8] {
        let utf8 = Array(hex.utf8)
        func nibble(_ c: UInt8) -> UInt8 {
            c <= 0x39 ? c - 0x30 : (c | 0x20) - 0x61 + 10
        }
        return stride(from: 0, to: utf8.count, by: 2).map {
            nibble(utf8[$0]) << 4 | nibble(utf8[$0 + 1])
        }
    }

    struct FixedRNG: RandomNumberGenerator {
        var value: UInt64
        mutating func next() -> UInt64 { value }
    }

    // base32.rs test_valid / lib.rs test_static
    @Test("test_valid")
    func valid() throws {
        let a = try ULID(bytes: Self.bytes("41414141414141414141414141414141"))
        #expect(a.description == "21850M2GA1850M2GA1850M2GA1")
        #expect(try ULID("21850M2GA1850M2GA1850M2GA1") == a)

        let b = try ULID(bytes: Self.bytes("4d4e385051444a59454234335a413756"))
        let enc = "2D9RW50MA499CMAGHM6DD42DTP"
        #expect(b.description == enc)
        #expect(try ULID(enc) == b)
        #expect(try ULID(enc.lowercased()) == b)
    }

    // base32.rs test_length
    @Test("test_length")
    func length() throws {
        for hex in ["ffffffffffffffffffffffffffffffff",
                    "0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f",
                    "00000000000000000000000000000000"] {
            #expect(try ULID(bytes: Self.bytes(hex)).description.utf8.count == 26)
        }
        #expect(throws: ULIDError.invalidStringLength(0)) { try ULID("") }
        #expect(throws: ULIDError.invalidStringLength(25)) {
            try ULID("2D9RW50MA499CMAGHM6DD42DT")
        }
        #expect(throws: ULIDError.invalidStringLength(27)) {
            try ULID("2D9RW50MA499CMAGHM6DD42DTPP")
        }
    }

    // base32.rs test_chars
    @Test("test_chars")
    func chars() throws {
        let alphabet = Set("0123456789ABCDEFGHJKMNPQRSTVWXYZ".utf8)
        for hex in ["ffffffffffffffffffffffffffffffff",
                    "0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f0f",
                    "00000000000000000000000000000000"] {
            let s = try ULID(bytes: Self.bytes(hex)).description
            #expect(s.utf8.allSatisfy { alphabet.contains($0) })
        }
        #expect(throws: ULIDError.invalidCharacter(byte: UInt8(ascii: "["), atIndex: 7)) {
            try ULID("2D9RW50[A499CMAGHM6DD42DTP")
        }
        #expect(throws: ULIDError.invalidCharacter(byte: UInt8(ascii: "L"), atIndex: 7)) {
            try ULID("2D9RW50LA499CMAGHM6DD42DTP")
        }
        #expect(throws: ULIDError.invalidCharacter(byte: UInt8(ascii: "I"), atIndex: 7)) {
            try ULID("2D9RW50IA499CMAGHM6DD42DTP")
        }
    }

    // lib.rs from_parts / from_string doc examples
    @Test("from_string round-trip")
    func fromString() throws {
        let text = "01D39ZY06FGSCTVN4T2V9PKHFZ"
        #expect(try ULID(text).description == text)
    }

    // lib.rs nil() doc example and default_is_nil
    @Test("nil ULID")
    func nilULID() {
        #expect(ULID.nilULID.description == "00000000000000000000000000")
        #expect(ULID.nilULID.isNil)
        #expect(ULID.nilULID.unixTimeMillis == 0)
        #expect(!ULID.maxULID.isNil)
    }

    // lib.rs from_bytes / to_bytes doc examples
    @Test("from_bytes 0xFF x16")
    func fromBytesMax() throws {
        let u = try ULID(bytes: Array(repeating: UInt8(0xFF), count: 16))
        #expect(u.description == "7ZZZZZZZZZZZZZZZZZZZZZZZZZ")
        #expect(u == ULID.maxULID)
        #expect(try ULID("7ZZZZZZZZZZZZZZZZZZZZZZZZZ").bytes == Array(repeating: 0xFF, count: 16))
    }

    // lib.rs random() doc example: increment adds one to the random part
    @Test("random part increments by one")
    func randomIncrement() throws {
        let u = try ULID("01D39ZY06FGSCTVN4T2V9PKHFZ")
        let next = try #require(u.incremented())
        #expect(next.unixTimeMillis == u.unixTimeMillis)
        // 0x...FF in the last byte carries into the byte before it.
        #expect(next.description == "01D39ZY06FGSCTVN4T2V9PKHG0")
    }

    // lib.rs test_increment
    @Test("test_increment")
    func increment() throws {
        var u = try #require(try ULID("01BX5ZZKBKAZZZZZZZZZZZZZZZ").incremented())
        #expect(u.description == "01BX5ZZKBKB000000000000000")

        u = try #require(try ULID("01BX5ZZKBKZZZZZZZZZZZZZZZX").incremented())
        #expect(u.description == "01BX5ZZKBKZZZZZZZZZZZZZZZY")
        u = try #require(u.incremented())
        #expect(u.description == "01BX5ZZKBKZZZZZZZZZZZZZZZZ")
        #expect(u.incremented() == nil)
    }

    // lib.rs test_increment_overflow
    @Test("test_increment_overflow")
    func incrementOverflow() {
        #expect(ULID.maxULID.incremented() == nil)
    }

    // lib.rs can_into_thing (byte round-trip)
    @Test("can_into_thing")
    func intoThing() throws {
        let u = try ULID("01FKMG6GAG0PJANMWFN84TNXCD")
        #expect(u.bytes == Self.bytes("017ce903415005a4aad38faa09aaf58d"))
        #expect(try ULID(bytes: u.bytes) == u)
        #expect(try ULID(u.description) == u)
    }

    // uuid.rs uuid_str_cycle
    @Test("uuid_str_cycle")
    func uuidCycle() throws {
        let uuid = try UUID("771a3bce-02e9-4428-a68e-b1e7e82b7f9f")
        let ulid = try ULID(bytes: uuid.bytes)
        #expect(ulid.description == "3Q38XWW0Q98GMAD3NHWZM2PZWZ")
        #expect(try UUID(bytes: ulid.bytes).description == "771a3bce-02e9-4428-a68e-b1e7e82b7f9f")
    }

    // Ordering matches the string form (lib.rs derives Ord on the u128).
    @Test("ordering matches string order")
    func ordering() throws {
        let a = try ULID("01BX5ZZKBKAZZZZZZZZZZZZZZZ")
        let b = try ULID("01BX5ZZKBKB000000000000000")
        #expect(a < b)
        #expect(ULID.nilULID < a)
        #expect(b < ULID.maxULID)
        #expect(!(a < a))
    }

    // generator.rs test_order_monotonic
    @Test("test_order_monotonic")
    func orderMonotonic() throws {
        let ts: UInt64 = 1_700_000_000_000
        var rng = FixedRNG(value: 123)
        var gen = ULID.MonotonicGenerator()
        let u1 = try gen.next(unixTimeMillis: ts, using: &rng)
        let u2 = try gen.next(unixTimeMillis: ts, using: &rng)
        let u3 = ULID.generate(unixTimeMillis: ts + 1, using: &rng)
        #expect(u1.incremented() == u2)
        #expect(u2 < u3)
        #expect(u2.unixTimeMillis < u3.unixTimeMillis)
    }

    // generator.rs test_order_monotonic_with_source
    @Test("test_order_monotonic_with_source")
    func orderMonotonicWithSource() throws {
        var rng = FixedRNG(value: 123)
        var gen = ULID.MonotonicGenerator()
        let u1 = try gen.next(unixTimeMillis: 5, using: &rng)
        let u2 = try gen.next(unixTimeMillis: 5, using: &rng)
        #expect(u1 < u2)
        #expect(gen.previous == u2)
    }

    // generator.rs: "maybe time went backward" branch.
    @Test("clock going backwards still increases")
    func clockBackwards() throws {
        var rng = FixedRNG(value: 7)
        var gen = ULID.MonotonicGenerator()
        let u1 = try gen.next(unixTimeMillis: 1_000, using: &rng)
        let u2 = try gen.next(unixTimeMillis: 999, using: &rng)
        #expect(u1 < u2)
        #expect(u2.unixTimeMillis == 1_000)
    }

    // generator.rs: MonotonicError::Overflow.
    @Test("overflow in one millisecond throws")
    func overflow() throws {
        var bytes = [UInt8](repeating: 0xFF, count: 16)
        bytes[0] = 0; bytes[1] = 0; bytes[2] = 0; bytes[3] = 0; bytes[4] = 0; bytes[5] = 9
        var gen = ULID.MonotonicGenerator(_previous: try ULID(bytes: bytes))
        var rng = FixedRNG(value: 0)
        #expect(throws: ULIDError.monotonicOverflow) {
            try gen.next(unixTimeMillis: 9, using: &rng)
        }
        let later = try gen.next(unixTimeMillis: 10, using: &rng)
        #expect(later.unixTimeMillis == 10)
    }

    @Test("wall-clock generator is monotonic")
    func wallClock() throws {
        var gen = ULID.MonotonicGenerator()
        var last = try gen.next()
        for _ in 0..<1_000 {
            let next = try gen.next()
            #expect(last < next)
            last = next
        }
    }
}
