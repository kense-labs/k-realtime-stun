namespace realtime_stun_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn u16_be(b: const u8[:], off: i64) -> i64 {
    return ((_k_at(b[..], off) as i64) << 8) | (_k_at(b[..], off + 1) as i64);
}

inline fn u32_be(b: const u8[:], off: i64) -> u64 {
    return ((_k_at(b[..], off) as u64) << 24) | ((_k_at(b[..], off + 1) as u64) << 16) | ((_k_at(b[..], off + 2) as u64) << 8) | (_k_at(b[..], off + 3) as u64);
}
