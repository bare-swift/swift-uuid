# ``UUID``

Sendable, Foundation-free RFC 9562 UUIDs (v4, v7) and ULIDs for Swift 6.

## Overview

`UUID` translates two Rust crates into one Swift module:

- ``UUID/UUID-swift.struct``: a 16-byte UUID with parsing, formatting, version/variant inspection, and v4 + v7 generators (translated from `uuid`).
- ``ULID``: a separate 16-byte type with Crockford Base32 string encoding and a generator (translated from `ulid`).

All public API is `Sendable`. No Foundation types appear in the public surface.
Generators that need wall-clock time use `Date` internally; convenience overloads accept an explicit `unixTimeMillis: UInt64` for reproducible generation.

```swift
import UUID

let id = UUID.v7()
print(id.description)
```

## Topics

### UUID

- ``UUID/UUID-swift.struct``
- ``UUID/UUID-swift.struct/v4()``
- ``UUID/UUID-swift.struct/v7()``
- ``UUID/UUID-swift.struct/v7(unixTimeMillis:using:)``
- ``UUID/UUID-swift.struct/version``
- ``UUID/UUID-swift.struct/variant``
- ``UUID/Version``
- ``UUID/Variant``
- ``UUID/UUID-swift.struct/nilUUID``
- ``UUID/UUID-swift.struct/maxUUID``

### ULID

- ``ULID``
- ``ULID/generate()``
- ``ULID/generate(unixTimeMillis:using:)``
- ``ULID/MonotonicGenerator``
- ``ULID/incremented()``
- ``ULID/nilULID``
- ``ULID/maxULID``

### Errors

- ``UUIDError``
- ``ULIDError``
