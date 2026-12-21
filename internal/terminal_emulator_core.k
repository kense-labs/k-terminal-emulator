namespace terminal_emulator_core;

inline fn is_csi_final(b: u8) -> bool {
    return b >= 64 && b <= 126;
}
