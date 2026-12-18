// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

extension ULID {
    /// Generates strictly increasing ULIDs, even within one millisecond or
    /// when the clock goes backwards.
    ///
    /// When the requested timestamp is not later than the previous ULID's,
    /// the generator returns the previous ULID with its random part
    /// incremented instead of drawing new random bits. Translated from
    /// `ulid::Generator`.
    ///
    /// The generator is a value type: keep one per producer, or protect a
    /// shared one with your own lock.
    public struct MonotonicGenerator: Sendable {
        /// The last ULID this generator returned (``ULID/nilULID`` at first).
        public private(set) var previous: ULID

        /// Create a generator with no history.
        public init() {
            self.previous = .nilULID
        }

        init(_previous previous: ULID) {
            self.previous = previous
        }

        /// The next ULID for the given Unix-epoch millisecond timestamp.
        ///
        /// - Throws: ``ULIDError/monotonicOverflow`` if the timestamp is not
        ///   later than the previous one and the previous random part is
        ///   already all ones.
        public mutating func next(
            unixTimeMillis: UInt64,
            using rng: inout some RandomNumberGenerator
        ) throws(ULIDError) -> ULID {
            if unixTimeMillis <= previous.unixTimeMillis {
                guard let next = previous.incremented() else {
                    throw .monotonicOverflow
                }
                previous = next
                return next
            }
            let next = ULID.generate(unixTimeMillis: unixTimeMillis, using: &rng)
            previous = next
            return next
        }

        /// The next ULID for the current wall-clock time, using
        /// `SystemRandomNumberGenerator`.
        ///
        /// - Throws: ``ULIDError/monotonicOverflow``, as for
        ///   ``next(unixTimeMillis:using:)``.
        public mutating func next() throws(ULIDError) -> ULID {
            // Draw from `ULID.generate()` rather than calling
            // `generate(unixTimeMillis:using:)` with a local
            // `SystemRandomNumberGenerator`: that call crashed under Linux
            // ThreadSanitizer builds (Swift 6.4.4). The result is the same.
            let fresh = ULID.generate()
            if fresh.unixTimeMillis > previous.unixTimeMillis {
                previous = fresh
                return fresh
            }
            guard let next = previous.incremented() else { throw .monotonicOverflow }
            previous = next
            return next
        }
    }
}
