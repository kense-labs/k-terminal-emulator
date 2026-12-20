import std;
import terminal_emulator from "..";

fn main() {
    var e = terminal_emulator::EmuState { cols: 10, .. };
    let r1 = terminal_emulator::feed_bytes(e, "ab\x1b[31");
    assert(r1.ok && r1.printed == 2 && e.mode == 2 && e.csi_done == 0);

    // Complete truncated CSI sequence and print next char cleanly
    let r2 = terminal_emulator::feed_bytes(e, "mXY");
    assert(r2.ok && r2.printed == 2 && e.mode == 0 && e.csi_done == 1 && e.printed == 4);

    var bad = terminal_emulator::EmuState { cols: 0, .. };
    let er = terminal_emulator::feed_bytes(bad, "x");
    assert(!er.ok && er.rc == 1);
    assert(terminal_emulator::emulator_diagnostic(er.rc) == "invalid_emulator_columns");
    print("E2E OK");
}
