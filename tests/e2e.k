import std;
import identity_saml from "..";

fn main() {
    // 01: valid assertion within clock skew
    let a = "idp.kense|sp.app|alice@k.io|100|200|1";
    var sub: u8[>..] = [];
    let r1 = identity_saml::read_assertion(a, "idp.kense", "sp.app", 150, 5, sub);
    assert(r1.ok && sub[..] == "alice@k.io");

    // 02: diagnostics for bad signature, audience mismatch, expired
    var keep = str("keep");
    let e1 = identity_saml::read_assertion("idp.kense|sp.app|alice|100|200|0", "idp.kense", "sp.app", 150, 0, keep);
    assert(!e1.ok && e1.rc == 2 && identity_saml::saml_diagnostic(e1.rc) == "invalid_assertion_signature" && keep[..] == "keep");
    let e2 = identity_saml::read_assertion(a, "idp.kense", "sp.other", 150, 0, keep);
    assert(!e2.ok && e2.rc == 3 && identity_saml::saml_diagnostic(e2.rc) == "issuer_or_audience_mismatch");
    let e3 = identity_saml::read_assertion(a, "idp.kense", "sp.app", 205, 5, keep);
    assert(!e3.ok && e3.rc == 4 && identity_saml::saml_diagnostic(e3.rc) == "assertion_outside_validity_window");

    // 03: skew edge accepted at nbf-5
    let r2 = identity_saml::read_assertion(a, "idp.kense", "sp.app", 95, 5, sub);
    assert(r2.ok && sub[..] == "alice@k.io");
    // diagnostic coverage
    assert(identity_saml::saml_diagnostic(0) == "ok");
    assert(identity_saml::saml_diagnostic(1) == "malformed_saml_assertion");
    assert(identity_saml::saml_diagnostic(2) == "invalid_assertion_signature");
    assert(identity_saml::saml_diagnostic(3) == "issuer_or_audience_mismatch");
    assert(identity_saml::saml_diagnostic(4) == "assertion_outside_validity_window");
    assert(identity_saml::saml_diagnostic(99) == "unknown_saml_error");
    assert(identity_saml::saml_diagnostic(-1) == "unknown_saml_error");
    // edge coverage
    let e0 = identity_saml::read_assertion("malformed", "idp.kense", "sp.app", 150, 0, keep);
    assert(!e0.ok && e0.rc == 1 && identity_saml::saml_diagnostic(e0.rc) == "malformed_saml_assertion");
    print("E2E OK");
}
