namespace ffi_loader_core;

import std;

inline fn fnv_hash(s: const u8[:]) -> i64 {
    var h: i64 = 2166136261;
    for i in 0..s.len {
        let ch: i64 = s[i];
        h = ((h ^ ch) * 16777619) % 2147483647;
    }
    return h;
}
