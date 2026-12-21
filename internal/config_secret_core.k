namespace config_secret_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_ref(expr: const u8[:]) -> i64, i64, i64, i64, bool {
    // Expect "${secret:ns/key}"
    if !starts_with(expr, "${secret:") || !ends_with(expr, "}") {
        return 0, 0, 0, 0, false;
    }
    let inner_start: i64 = 9;
    let inner_end = expr.len - 1;
    if inner_end <= inner_start {
        return 0, 0, 0, 0, false;
    }
    var slash: i64 = -1;
    for i in inner_start..inner_end {
        if expr[i] == 47 {
            slash = i;
            break;
        }
    }
    if slash <= inner_start || slash + 1 >= inner_end {
        return 0, 0, 0, 0, false;
    }
    return inner_start, slash, slash + 1, inner_end, true;
}

inline fn is_allowed_ns(ns: const u8[:]) -> bool {
    return ns == "vault" || ns == "kms";
}
