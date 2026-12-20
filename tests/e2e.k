import std;
import realtime_stun from "..";

fn main() {
    // 01: decode STUN Binding Response with XOR-MAPPED-ADDRESS (192.0.2.1:32853)
    var pkt: u8[>..] = [];
    pkt.append("\x01\x01\0\x0c\x21\x12\xa4\x42");
    pkt.append("TXID12345678");
    // attr 0x0020 len 8: 0x00, fam=1, xport=(5000^0x2112)=0x329a, xip=(0xc0000201^0x2112a442)=0xe112a643
    pkt.append("\0\x20\0\x08\0\x01\x32\x9a\xe1\x12\xa6\x43");
    let r = realtime_stun::read_mapping(pkt[..], "TXID12345678");
    assert(r.ok && r.port == 5000 && r.ipv4 == 0xc0000201);

    // 02: diagnostics for bad magic cookie, txid mismatch, missing attr
    var bad_m = str(pkt[..]);
    bad_m[4] = 0x22;
    let e1 = realtime_stun::read_mapping(bad_m[..], "TXID12345678");
    assert(!e1.ok && e1.rc == 2 && realtime_stun::stun_diagnostic(e1.rc) == "invalid_stun_magic_cookie");
    let e2 = realtime_stun::read_mapping(pkt[..], "TXID99999999");
    assert(!e2.ok && e2.rc == 3 && realtime_stun::stun_diagnostic(e2.rc) == "transaction_id_mismatch");
    let no_attr = "\x01\x01\0\0\x21\x12\xa4\x42TXID12345678";
    let e3 = realtime_stun::read_mapping(no_attr, "TXID12345678");
    assert(!e3.ok && e3.rc == 4 && realtime_stun::stun_diagnostic(e3.rc) == "missing_xor_mapped_address");

    // 03: isolated replay
    let r2 = realtime_stun::read_mapping(pkt[..], "TXID12345678");
    assert(r2.ok && r2.port == 5000);
    // diagnostic coverage
    assert(realtime_stun::stun_diagnostic(0) == "ok");
    assert(realtime_stun::stun_diagnostic(1) == "malformed_stun_header");
    assert(realtime_stun::stun_diagnostic(2) == "invalid_stun_magic_cookie");
    assert(realtime_stun::stun_diagnostic(3) == "transaction_id_mismatch");
    assert(realtime_stun::stun_diagnostic(4) == "missing_xor_mapped_address");
    assert(realtime_stun::stun_diagnostic(99) == "unknown_stun_error");
    assert(realtime_stun::stun_diagnostic(-1) == "unknown_stun_error");
    // edge coverage
    let e4 = realtime_stun::read_mapping("short", "TXID12345678");
    assert(!e4.ok && e4.rc == 1);
    let e5 = realtime_stun::read_mapping("\x00\x01\0\0\x21\x12\xa4\x42TXID12345678", "TXID12345678");
    assert(!e5.ok && e5.rc == 1);
    let e6 = realtime_stun::read_mapping("\x01\x01\0\x04\x21\x12\xa4\x42TXID12345678\0\x20\0\x08", "TXID12345678");
    assert(!e6.ok && e6.rc == 1);
    let e7 = realtime_stun::read_mapping("\x01\x01\0\x04\x21\x12\xa4\x42TXID12345678\x80\x22\0\0", "TXID12345678");
    assert(!e7.ok && e7.rc == 4);
    print("E2E OK");
}
