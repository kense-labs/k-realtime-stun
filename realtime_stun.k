namespace realtime_stun;
import std;
import .internal.realtime_stun_core;

struct StunMapping {
    ok:   bool = false,
    rc:   i64  = 0,
    port: i64  = 0,
    ipv4: u64  = 0,
}

inline fn stun_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_stun_header"; }
    if rc == 2 { return "invalid_stun_magic_cookie"; }
    if rc == 3 { return "transaction_id_mismatch"; }
    if rc == 4 { return "missing_xor_mapped_address"; }
    return "unknown_stun_error";
}

inline fn read_mapping(pkt: const u8[:], want_txid: const u8[:]) -> StunMapping {
    if pkt.len < 20 || want_txid.len != 12 {
        return StunMapping { ok: false, rc: 1, .. };
    }
    let mtype = realtime_stun_core::u16_be(pkt, 0);
    let mlen = realtime_stun_core::u16_be(pkt, 2);
    if mtype != 0x0101 || (mlen & 3) != 0 || 20 + mlen != pkt.len {
        return StunMapping { ok: false, rc: 1, .. };
    }
    let magic = realtime_stun_core::u32_be(pkt, 4);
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
        let atype = realtime_stun_core::u16_be(pkt, pos);
        let alen = realtime_stun_core::u16_be(pkt, pos + 2);
        let padded = (alen + 3) & ~3;
        if pos + 4 + padded > pkt.len {
            return StunMapping { ok: false, rc: 1, .. };
        }
        if atype == 0x0020 && alen == 8 && realtime_stun_core::_k_at(pkt[..], pos + 5) == 1 {
            let xport = realtime_stun_core::u16_be(pkt, pos + 6) ^ 0x2112;
            let xip = realtime_stun_core::u32_be(pkt, pos + 8) ^ 0x2112a442;
            return StunMapping { ok: true, rc: 0, port: xport, ipv4: xip };
        }
        pos += 4 + padded;
    }
    return StunMapping { ok: false, rc: 4, .. };
}
