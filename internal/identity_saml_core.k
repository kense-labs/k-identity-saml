namespace identity_saml_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_i64(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 2000000000 { return -1; }
    }
    return v;
}

// Parse "issuer|audience|subject|nbf|noa|sig(0|1)"
inline fn parse_assertion(
    raw:    const u8[:],
    p1:     i64&,
    p2:     i64&,
    p3:     i64&,
    nbf:    i64&,
    noa:    i64&,
    sig_ok: bool&,
) -> bool {
    var ps: i64[5] = [0; 5];
    var pc: i64    = 0;
    for i in raw.len {
        if raw[i] == 124 {
            if pc >= 5 { return false; }
            ps[pc] = i;
            pc += 1;
        }
    }
    if pc != 5 { return false; }
    if ps[0] == 0 || ps[1] <= ps[0] + 1 || ps[2] <= ps[1] + 1 { return false; }
    let a = parse_i64(_k_sub(raw, ps[2] + 1, ps[3]));
    let b = parse_i64(_k_sub(raw, ps[3] + 1, ps[4]));
    let sg = parse_i64(_k_sub(raw, ps[4] + 1, raw.len));
    if a < 0 || b <= a || (sg != 0 && sg != 1) { return false; }
    p1 = ps[0]; p2 = ps[1]; p3 = ps[2];
    nbf = a; noa = b; sig_ok = sg == 1;
    return true;
}
