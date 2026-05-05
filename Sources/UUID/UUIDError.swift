// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

/// Errors thrown by ``UUID-swift.struct`` initializers.
public enum UUIDError: Error, Equatable, Sendable {
    /// `init(bytes:)` was called with a byte sequence whose length wasn't 16.
    case invalidByteCount(Int)

    /// `init(_:)` was called with a string that didn't match the canonical
    /// 36-character "8-4-4-4-12" hex form.
    case invalidStringLength(Int)

    /// `init(_:)` found a non-hex character in the string.
    case invalidHexCharacter(byte: UInt8, atIndex: Int)

    /// `init(_:)` found a hyphen at an unexpected position (canonical form
    /// has hyphens at indices 8, 13, 18, 23 only).
    case missingHyphen(atIndex: Int)
}
