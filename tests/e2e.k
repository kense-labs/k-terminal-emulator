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
    assert(terminal_emulator::emulator_diagnostic(0) == "ok");
    assert(terminal_emulator::emulator_diagnostic(1) == "invalid_emulator_columns");
    assert(terminal_emulator::emulator_diagnostic(99) == "unknown_error");
    var cov_em = terminal_emulator::EmuState { cols: 4, .. };
    let cov_nl = terminal_emulator::feed_bytes(cov_em, "abcd\nef");
    assert(cov_nl.ok && cov_nl.printed == 6 && cov_em.row == 2 && cov_em.col == 2);
    print("E2E OK");
}
