namespace realtime_stun;
import std;
import .internal.core;

struct StunMapping {
    ok:   bool = false,
    rc:   i64  = 0,
    port: i64  = 0,
    ipv4: u64  = 0,
}

fn stun_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_stun_header"; }
    if rc == 2 { return "invalid_stun_magic_cookie"; }
    if rc == 3 { return "transaction_id_mismatch"; }
    if rc == 4 { return "missing_xor_mapped_address"; }
    return "unknown_stun_error";
}

fn read_mapping(pkt: const u8[:], want_txid: const u8[:]) -> StunMapping {
    if pkt.len < 20 || want_txid.len != 12 {
        return StunMapping { ok: false, rc: 1, .. };
    }
    let mtype = core::u16_be(pkt, 0);
    let mlen = core::u16_be(pkt, 2);
    if mtype != 0x0101 || (mlen % 4) != 0 || 20 + mlen != pkt.len {
        return StunMapping { ok: false, rc: 1, .. };
    }
    let magic = core::u32_be(pkt, 4);
    if magic != 0x2112a442 {
        return StunMapping { ok: false, rc: 2, .. };
    }
    for i in 12 {
        if pkt[8 + i] != want_txid[i] {
            return StunMapping { ok: false, rc: 3, .. };
        }
    }
    var pos: i64 = 20;
    while pos + 4 <= pkt.len {
        let atype = core::u16_be(pkt, pos);
        let alen = core::u16_be(pkt, pos + 2);
        let padded = (alen + 3) & ~3;
        if pos + 4 + padded > pkt.len {
            return StunMapping { ok: false, rc: 1, .. };
        }
        if atype == 0x0020 && alen == 8 && pkt[pos + 5] == 1 {
            let xport = core::u16_be(pkt, pos + 6) ^ 0x2112;
            let xip = core::u32_be(pkt, pos + 8) ^ 0x2112a442;
            return StunMapping { ok: true, rc: 0, port: xport, ipv4: xip };
        }
        pos += 4 + padded;
    }
    return StunMapping { ok: false, rc: 4, .. };
}
