# swift-uuid

Sendable, Foundation-free RFC 9562 UUIDs (v4, v7) and ULIDs for Swift 6.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem.

## Install

Add to your `Package.swift`:

```swift
.package(url: "https://github.com/bare-swift/swift-uuid.git", from: "0.2.0")
```

Then depend on the `UUID` product:

```swift
.product(name: "UUID", package: "swift-uuid")
```

> If you also import Foundation, disambiguate with `UUID.UUID` vs `Foundation.UUID`.

## Usage

```swift
import UUID

// Generate
let id4 = UUID.v4()                                 // RFC 9562 v4 (random)
let id7 = UUID.v7()                                 // RFC 9562 v7 (time-sortable)

// Inspect
print(id4.description)                              // "550e8400-e29b-41d4-a716-446655440000"
print(id4.version)                                  // Optional(.v4)
print(id4.variant)                                  // .rfc9562

// Parse + round-trip
let parsed = try UUID("550e8400-e29b-41d4-a716-446655440000")
assert(parsed.description == "550e8400-e29b-41d4-a716-446655440000")

// Constants
print(UUID.nilUUID)                                 // "00000000-0000-0000-0000-000000000000"
print(UUID.maxUUID)                                 // "ffffffff-ffff-ffff-ffff-ffffffffffff"

// Deterministic generation (for testing)
var rng = SystemRandomNumberGenerator()
let deterministic = UUID.v7(unixTimeMillis: 1_700_000_000_000, using: &rng)

// ULID (separate type)
import UUID  // ULID lives in the same module
let u = ULID.generate()
print(u.description)                                // 26-char Crockford Base32

// Strictly increasing ULIDs, even within one millisecond
var gen = ULID.MonotonicGenerator()
let a = try gen.next()
let b = try gen.next()   // a < b
```

## Documentation

Full DocC documentation: <https://bare-swift.github.io/swift-uuid/>

## Source

Translated from the Rust crates [`uuid`](https://crates.io/crates/uuid) and [`ulid`](https://crates.io/crates/ulid).

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
