import std;
import terminal_emulator from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for c_i in 0..2 {
        for m in 0..3 {
            for s_i in 0..4 {
                let cols = if c_i == 0 { 0 } else { 8 };
                let s: const u8[:] = if s_i == 0 { "hi" } else if s_i == 1 { "\x1b[31mA" } else if s_i == 2 { "\x1b[3" } else { "mB" };
                var st = terminal_emulator::EmuState { cols: cols, mode: m, .. };
                let exp = cols > 0;
                let r = terminal_emulator::feed_bytes(st, s);
                let post = if exp {
                    if m == 0 && s_i == 1 {
                        r.printed == 1 && st.mode == 0 && st.csi_done == 1
                    } else if m == 0 && s_i == 2 {
                        r.printed == 0 && st.mode == 2 && st.csi_done == 0
                    } else if m == 2 && s_i == 3 {
                        r.printed == 1 && st.mode == 0 && st.csi_done == 1
                    } else {
                        r.rc == 0 && st.mode >= 0 && st.mode <= 2
                    }
                } else {
                    r.rc == 1 && r.printed == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
