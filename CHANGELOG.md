# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.2.0] - 2026-12-18

### Added
- `ULID` is now `Comparable` (byte order, which matches string order).
- `ULID.nilULID`, `ULID.maxULID`, `isNil`, `randomBytes`, and `incremented()`.
- `ULID.MonotonicGenerator`: strictly increasing ULIDs within one millisecond and across clock steps backwards, translated from `ulid::Generator`.
- `ULIDError.monotonicOverflow`. Exhaustive switches over `ULIDError` need a new case, so the next release is 0.2.0.
- Upstream ulid-rs 1.1.4 vectors from `base32.rs`, `lib.rs`, `generator.rs` and `uuid.rs` in `ULIDUpstreamTests.swift`.

### Changed
- The module no longer imports Foundation. Wall-clock time for `UUID.v7()` and `ULID.generate()` now comes from `clock_gettime(CLOCK_REALTIME)`.

## [0.1.0] - 2026-05-05

### Added
- `UUID` struct — 16-byte storage, parse/format canonical "8-4-4-4-12" hex form, `version`/`variant` inspection.
- `UUID.v4()` and `UUID.v4(using:)` — random RFC 9562 v4 generator (with injectable RNG).
- `UUID.v7()` and `UUID.v7(unixTimeMillis:using:)` — time-sortable RFC 9562 v7 generator (with injectable timestamp + RNG).
- `UUID.nilUUID` and `UUID.maxUUID` constants.
- `UUID.Version` (.v1, .v3, .v4, .v5, .v6, .v7, .v8) and `UUID.Variant` (.ncs, .rfc9562, .microsoft, .future) enums.
- `UUIDError` typed error enum (invalidByteCount, invalidStringLength, invalidHexCharacter, missingHyphen).
- `ULID` struct — 16-byte storage, parse/format 26-char Crockford Base32, `unixTimeMillis` inspection.
- `ULID.generate()` and `ULID.generate(unixTimeMillis:using:)`.
- `ULIDError` typed error enum.
- DocC documentation, full README example, NOTICE crediting upstream `uuid` and `ulid` Rust crates.

### Limitations (out of scope for v0.1)
- UUID v1 (legacy, MAC leak), v6 (rearrangement of v1), v3 (MD5), v5 (SHA-1), v8 (custom). v7 covers the modern time-sortable use case; v4 covers random.
- ULID strict-mode decoder only (no I/L→1, O→0 substitutions). Add later if demand warrants.
- ULID monotonic generator (multiple ULIDs in the same millisecond with strictly increasing values). Defer.
