import std;
import identity_saml from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let docs = [
        "idp|sp|u1|100|200|1",
        "idp|sp|u1|100|200|0",
        "idp|bad|u1|100|200|1",
        "broken",
    ];
    let nows = [94, 95, 150, 204, 205];
    for di in 4 {
        for ni in 5 {
            var sub = str("x");
            let r = identity_saml::read_assertion(docs[di], "idp", "sp", nows[ni], 5, sub);
            let exp = di == 0 && nows[ni] >= 95 && nows[ni] < 205;
            let post = if exp {
                r.rc == 0 && sub[..] == "u1"
            } else {
                r.rc != 0 && sub[..] == "x"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
