namespace identity_saml;
import std;
import .internal.identity_saml_core;

struct SamlResult {
    ok:              bool = false,
    rc:              i64  = 0,
    not_before:      i64  = 0,
    not_on_or_after: i64  = 0,
}

fn saml_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_saml_assertion"; }
    if rc == 2 { return "invalid_assertion_signature"; }
    if rc == 3 { return "issuer_or_audience_mismatch"; }
    if rc == 4 { return "assertion_outside_validity_window"; }
    return "unknown_saml_error";
}

fn read_assertion(
    raw:           const u8[:],
    want_issuer:   const u8[:],
    want_audience: const u8[:],
    now_sec:       i64,
    skew:          i64,
    subject_out:   u8[>..]&,
) -> SamlResult {
    var p1:  i64 = 0; var p2: i64 = 0; var p3: i64 = 0;
    var nbf: i64 = 0; var noa: i64 = 0; var sig_ok = false;
    if skew < 0 || !identity_saml_core::parse_assertion(raw, p1, p2, p3, nbf, noa, sig_ok) {
        return SamlResult { ok: false, rc: 1, .. };
    }
    if !sig_ok {
        return SamlResult { ok: false, rc: 2, .. };
    }
    let iss = identity_saml_core::_k_sub(raw[..], 0, p1);
    let aud = identity_saml_core::_k_sub(raw[..], p1 + 1, p2);
    let sub = identity_saml_core::_k_sub(raw[..], p2 + 1, p3);
    if iss != want_issuer || aud != want_audience {
        return SamlResult { ok: false, rc: 3, .. };
    }
    if now_sec < nbf - skew || now_sec >= noa + skew {
        return SamlResult { ok: false, rc: 4, not_before: nbf, not_on_or_after: noa };
    }
    subject_out.clear();
    subject_out.append(sub);
    return SamlResult { ok: true, rc: 0, not_before: nbf, not_on_or_after: noa };
}
