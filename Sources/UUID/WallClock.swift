// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Current wall-clock time as whole milliseconds since the Unix epoch, read
/// with `clock_gettime(CLOCK_REALTIME)` so the module needs no Foundation.
@inline(__always)
func _currentUnixTimeMillis() -> Int64 {
    var ts = timespec()
    _ = clock_gettime(CLOCK_REALTIME, &ts)
    return Int64(ts.tv_sec) &* 1000 &+ Int64(ts.tv_nsec) / 1_000_000
}
