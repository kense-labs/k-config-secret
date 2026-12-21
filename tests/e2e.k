import std;
import config_secret from "..";

fn main() {
    var st = config_secret::SecretStore { .. };
    assert(config_secret::put_secret(st, "vault", "db_pass", "s3cr3t"));
    assert(config_secret::put_secret(st, "kms", "api_key", "k-999"));
    assert(config_secret::has_secret(st, "vault", "db_pass") && !config_secret::has_secret(st, "vault", "nope"));
    assert(config_secret::is_secret_ref("${secret:vault/db_pass}") && !config_secret::is_secret_ref("plain"));

    var res = config_secret::ResolvedSecret { .. };
    assert(config_secret::resolve_secret(st, "${secret:vault/db_pass}", res) == 0);
    assert(res.resolved && res.value[..] == "s3cr3t" && config_secret::redact_secret(res) == "***");

    // Untrusted namespace rejected and output cleared
    let rc_ns = config_secret::resolve_secret(st, "${secret:raw/db_pass}", res);
    assert(rc_ns == 2 && config_secret::secret_diagnostic(rc_ns) == "untrusted_namespace");
    assert(!res.resolved && res.value[..] == "" && config_secret::redact_secret(res) == "");

    // Missing key rejected
    let rc_miss = config_secret::resolve_secret(st, "${secret:vault/unknown}", res);
    assert(rc_miss == 3 && !res.resolved);

    // Remove secret
    assert(config_secret::remove_secret(st, "kms", "api_key") && !config_secret::has_secret(st, "kms", "api_key"));
    assert(!config_secret::remove_secret(st, "kms", "api_key"));

    // Invalid references, oversized value, and diagnostics
    assert(!config_secret::put_secret(st, "vault", "k", "01234567890123456789012345678901234567890123456789012345678901234"));
    assert(config_secret::resolve_secret(st, "plain", res) == 1);
    assert(config_secret::resolve_secret(st, "${secret:}", res) == 1);
    assert(config_secret::resolve_secret(st, "${secret:noslash}", res) == 1);
    assert(config_secret::secret_diagnostic(0) == "ok");
    assert(config_secret::secret_diagnostic(1) == "invalid_reference");
    assert(config_secret::secret_diagnostic(3) == "secret_not_found");
    print("E2E OK");
}
