import std;
import ffi_loader from "..";

fn main() {
    var lib = ffi_loader::DynLib { loaded: true, .. };
    assert(ffi_loader::bind_symbol(lib, "k_init", 4096));
    let s = ffi_loader::lookup_symbol(lib, "k_init");
    assert(s.ok && s.addr == 4096);

    let miss = ffi_loader::lookup_symbol(lib, "missing");
    assert(!miss.ok && miss.rc == 2);
    assert(ffi_loader::loader_diagnostic(miss.rc) == "symbol not found in loaded library");

    lib.loaded = false;
    let unloaded = ffi_loader::lookup_symbol(lib, "k_init");
    assert(!unloaded.ok && unloaded.rc == 1);
    print("E2E OK");
}
