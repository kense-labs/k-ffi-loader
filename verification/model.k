import std;
import ffi_loader from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for loaded in 0..2 {
        for qi in 0..4 {
            var lib = ffi_loader::DynLib { loaded: true, .. };
            let _ = ffi_loader::bind_symbol(lib, "alpha", 100);
            let _ = ffi_loader::bind_symbol(lib, "beta", 200);
            lib.loaded = loaded == 1;
            let q = if qi == 0 { "" } else if qi == 1 { "alpha" } else if qi == 2 { "beta" } else { "gamma" };
            let want_addr = if qi == 1 { 100 } else if qi == 2 { 200 } else { 0 };
            let exp = loaded == 1 && (qi == 1 || qi == 2);
            let r = ffi_loader::lookup_symbol(lib, q);
            let post = if exp { r.rc == 0 && r.addr == want_addr } else { r.rc > 0 && r.addr == 0 };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
    for extra in 0..8 {
        var lib = ffi_loader::DynLib { loaded: extra % 2 == 0, .. };
        let _ = ffi_loader::bind_symbol(lib, "sym", 512);
        let exp = extra % 2 == 0;
        let r = ffi_loader::lookup_symbol(lib, "sym");
        law(idx, exp, r.ok, if exp { r.addr == 512 } else { r.rc == 1 });
        idx += 1;
    }
}
