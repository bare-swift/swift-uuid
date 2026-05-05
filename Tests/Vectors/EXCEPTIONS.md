# Test-parity exceptions

Per [RFC-0002](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0002-test-parity-policy.md), this file documents why some upstream test cases are not extracted as fixtures.

## Source: `uuid` (Rust crate)

The `uuid` crate's tests live as inline `#[test]` cases in `src/parser.rs`,
`src/fmt.rs`, etc. Many use `proptest` for randomized round-trip coverage.

The Swift translation:
- Parses + formats: hand-translated test vectors from RFC 9562 and `uuid/src/parser.rs`
  inline tests, in `Tests/UUIDTests/UUIDParseTests.swift` and `UUIDFormatTests.swift`.
- v4 generation: tests inject a deterministic `RandomNumberGenerator` and assert
  the version/variant bits are set correctly.
- v7 generation: tests inject explicit `unixTimeMillis` and a deterministic RNG;
  assert the time bits round-trip and the version field is 7.
- Round-trip property: `Tests/UUIDTests/*Tests.swift` files include round-trip
  assertions that mirror what `proptest` does in Rust.

## Source: `ulid` (Rust crate)

Same situation — `ulid-rs/src/base32.rs` has inline tests for the Crockford
Base32 encoder/decoder. Translated to `ULIDBase32Tests.swift`. The 26-char
ULID round-trip + length validation translated to `ULIDStructTests.swift`.

## Versions explicitly out of scope for v0.1

- UUID v1 (legacy, privacy concerns), v6 (rearrangement of v1), v3 (MD5),
  v5 (SHA-1), v8 (custom). Documented in CHANGELOG.

## Refresh

When upstream releases new versions, re-read inline tests and add Swift
equivalents for any new cases. Record source commits here when refreshing:

- `uuid`: tracked at upstream commit (record at next refresh)
- `ulid`: tracked at upstream commit (record at next refresh)
