import std;
import config_secret from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var st = config_secret::SecretStore { .. };
    assert(config_secret::put_secret(st, "vault", "k1", "val1"));
    assert(config_secret::put_secret(st, "kms", "k2", "val2"));
    assert(config_secret::put_secret(st, "env", "k1", "leak"));

    var idx: i64 = 0;
    for ns_i in 4 {
        for key_i in 3 {
            for syntax_ok in 2 {
                let ns = if ns_i == 0 { "vault" } else if ns_i == 1 { "kms" } else if ns_i == 2 { "env" } else { "file" };
                let key = if key_i == 0 { "k1" } else if key_i == 1 { "k2" } else { "k3" };
                var expr = str(if syntax_ok == 1 { "${secret:" } else { "$secret:" });
                expr.append(ns);
                expr.append("/");
                expr.append(key);
                if syntax_ok == 1 {
                    expr.append("}");
                }
                let expected = syntax_ok == 1 && ((ns_i == 0 && key_i == 0) || (ns_i == 1 && key_i == 1));
                var out = config_secret::ResolvedSecret { .. };
                let rc = config_secret::resolve_secret(st, expr[..], out);
                let actual = rc == 0;
                let want = if ns_i == 0 { "val1" } else { "val2" };
                let post = if expected {
                    out.resolved && out.value[..] == want && config_secret::is_secret_ref(expr[..]) && config_secret::redact_secret(out) == "***"
                } else {
                    !out.resolved && out.value[..] == "" && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    let removed = config_secret::remove_secret(st, "env", "k1");
    law(idx, true, removed, !config_secret::has_secret(st, "env", "k1") && config_secret::has_secret(st, "vault", "k1"));
}
