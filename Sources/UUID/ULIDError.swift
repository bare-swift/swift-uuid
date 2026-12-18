// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``ULID`` initializers.
public enum ULIDError: Error, Equatable, Sendable {
    /// `init(bytes:)` got a sequence whose length wasn't 16.
    case invalidByteCount(Int)

    /// `init(_:)` got a string whose length wasn't 26.
    case invalidStringLength(Int)

    /// `init(_:)` got a character not in the Crockford Base32 alphabet
    /// `0123456789ABCDEFGHJKMNPQRSTVWXYZ` (case-insensitive).
    case invalidCharacter(byte: UInt8, atIndex: Int)

    /// `init(_:)` got a first character with a value > 7. The first ULID
    /// character can only encode 3 bits (the high 2 base32 bits must be 0
    /// because ULIDs are 128 bits but 26 base32 chars carry 130 bits).
    case firstCharacterOverflow

    /// ``ULID/MonotonicGenerator`` was asked for another ULID in a
    /// millisecond whose 80 random bits are already all ones, so the next
    /// value would spill into the timestamp. Wait for the clock to advance.
    case monotonicOverflow
}
