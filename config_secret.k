namespace config_secret;

import std;
import .internal.config_secret_core;

struct SecretEntry {
    ns:    u8[..15] = "",
    key:   u8[..31] = "",
    value: u8[..63] = "",
}

struct SecretStore {
    items: SecretEntry[16] = [SecretEntry { .. }; 16],
    count: i64             = 0,
}

struct ResolvedSecret {
    value:    u8[..63] = "",
    redacted: u8[..15] = "***",
    resolved: bool     = false,
}

inline fn secret_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_reference";
    }
    if rc == 2 {
        return "untrusted_namespace";
    }
    return "secret_not_found";
}

inline fn is_secret_ref(expr: const u8[:]) -> bool {
    let _, _, _, _, ok = config_secret_core::parse_ref(expr);
    return ok;
}

inline fn has_secret(store: SecretStore&, ns: const u8[:], key: const u8[:]) -> bool {
    for i in store.count {
        if store.items[(i) & 15].ns[..] == ns && store.items[(i) & 15].key[..] == key {
            return true;
        }
    }
    return false;
}

inline fn redact_secret(out: ResolvedSecret&) -> const u8[:] {
    if !out.resolved {
        return "";
    }
    return out.redacted[..];
}

inline fn put_secret(store: SecretStore&, ns: const u8[:], key: const u8[:], value: const u8[:]) -> bool {
    if store.count >= 16 || ns.len > 15 || key.len > 31 || value.len > 63 {
        return false;
    }
    store.items[(store.count) & 15] = SecretEntry { ns: ns, key: key, value: value };
    store.count += 1;
    return true;
}

fn remove_secret(store: SecretStore&, ns: const u8[:], key: const u8[:]) -> bool {
    for i in store.count {
        if store.items[(i) & 15].ns[..] == ns && store.items[(i) & 15].key[..] == key {
            let last = store.count - 1;
            if i != last {
                store.items[(i) & 15] = store.items[(last) & 15];
            }
            store.count = last;
            return true;
        }
    }
    return false;
}

inline fn resolve_secret(store: SecretStore&, expr: const u8[:], out: ResolvedSecret&) -> i64 {
    out.value = "";
    out.redacted = "***";
    out.resolved = false;
    let ns_s, ns_e, k_s, k_e, ok = config_secret_core::parse_ref(expr);
    if !ok {
        return 1;
    }
    let ns = config_secret_core::_k_sub(expr[..], ns_s, ns_e);
    let key = config_secret_core::_k_sub(expr[..], k_s, k_e);
    let allow_ns = config_secret_core::is_allowed_ns(ns);
    if !allow_ns {
        return 2;
    }
    for i in store.count {
        if store.items[(i) & 15].ns[..] == ns && store.items[(i) & 15].key[..] == key {
            out.value = store.items[(i) & 15].value[..];
            out.redacted = "***";
            out.resolved = true;
            return 0;
        }
    }
    return 3;
}
