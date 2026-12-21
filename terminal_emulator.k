namespace terminal_emulator;

import std;
import .internal.terminal_emulator_core;

// mode: 0=ground, 1=esc, 2=csi
struct EmuState {
    cols:     i64 = 80,
    col:      i64 = 0,
    row:      i64 = 0,
    mode:     i64 = 0,
    printed:  i64 = 0,
    csi_done: i64 = 0,
}

struct FeedResult {
    ok:      bool = false,
    rc:      i64  = 0,
    printed: i64  = 0,
    mode:    i64  = 0,
}

inline fn emulator_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_emulator_columns"; }
    return "unknown_error";
}

inline fn feed_bytes(st: EmuState&, data: const u8[:]) -> FeedResult {
    if st.cols <= 0 || st.mode < 0 || st.mode > 2 {
        return FeedResult { ok: false, rc: 1, .. };
    }
    var added: i64 = 0;
    for i in 0..data.len {
        let b = data[i];
        if st.mode == 0 {
            if b == 27 {
                st.mode = 1;
            } else if b == 10 {
                st.row += 1;
                st.col = 0;
            } else if b == 13 {
                st.col = 0;
            } else if b >= 32 && b <= 126 {
                st.printed += 1;
                added += 1;
                st.col += 1;
                if st.col >= st.cols {
                    st.col = 0;
                    st.row += 1;
                }
            }
        } else if st.mode == 1 {
            if b == 91 {
                st.mode = 2;
            } else {
                st.mode = 0;
            }
        } else if st.mode == 2 {
            if terminal_emulator_core::is_csi_final(b) {
                st.csi_done += 1;
                st.mode = 0;
            }
        }
    }
    return FeedResult { ok: true, rc: 0, printed: added, mode: st.mode };
}
