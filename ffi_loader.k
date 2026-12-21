namespace ffi_loader;

import std;
import .internal.ffi_loader_core;

struct DynLib {
    loaded: bool   = false,
    count:  i64    = 0,
    hashes: i64[8] = [0; 8],
    addrs:  i64[8] = [0; 8],
}

struct SymbolRef {
    ok:   bool = false,
    rc:   i64  = 0,
    addr: i64  = 0,
}

inline fn loader_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "library not loaded or empty symbol name"; }
    return "symbol not found in loaded library";
}

inline fn bind_symbol(lib: DynLib&, name: const u8[:], addr: i64) -> bool {
    if !lib.loaded || name.len == 0 || addr <= 0 || lib.count >= 8 { return false; }
    lib.hashes[(lib.count) & 7] = ffi_loader_core::fnv_hash(name);
    lib.addrs[(lib.count) & 7] = addr;
    lib.count += 1;
    return true;
}

inline fn lookup_symbol(lib: const DynLib&, name: const u8[:]) -> SymbolRef {
    if !lib.loaded || name.len == 0 {
        return SymbolRef { ok: false, rc: 1, addr: 0 };
    }
    let h = ffi_loader_core::fnv_hash(name);
    for i in 0..lib.count {
        if lib.hashes[(i) & 7] == h {
            return SymbolRef { ok: true, rc: 0, addr: lib.addrs[(i) & 7] };
        }
    }
    return SymbolRef { ok: false, rc: 2, addr: 0 };
}
