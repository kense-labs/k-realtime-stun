import std;
import realtime_stun from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for magic_ok in 2 {
        for tx_ok in 2 {
            for attr_ok in 2 {
                var p: u8[>..] = [];
                p.append("\x01\x01\0\x0c");
                if magic_ok == 1 { p.append("\x21\x12\xa4\x42"); } else { p.append("\x00\x12\xa4\x42"); }
                if tx_ok == 1 { p.append("ABCDEFGHIJKL"); } else { p.append("XXXXXXXXXXXX"); }
                if attr_ok == 1 { p.append("\0\x20\0\x08\0\x01\x32\x9a\xe1\x12\xa6\x43"); }
                else { p.append("\0\x01\0\x08\0\x01\x32\x9a\xe1\x12\xa6\x43"); }
                let r = realtime_stun::read_mapping(p[..], "ABCDEFGHIJKL");
                let exp = magic_ok == 1 && tx_ok == 1 && attr_ok == 1;
                let post = if exp { r.rc == 0 && r.port == 5000 && r.ipv4 == 0xc0000201 } else { r.rc != 0 && r.port == 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
