"""Waveform figures for Lab 6 from the VCD files of the testbenches (timescale: 1 unit = 1 ns).
usage: python plot_lab6.py <lab6 folder>      -> sim/waves/wave_<name>.png"""
import sys, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def parse(path):
    scope, vals, t, names = [], {}, 0, {}
    defs = True
    for line in open(path):
        w = line.split()
        if not w: continue
        if defs:
            if w[0] == "$scope": scope.append(w[2])
            elif w[0] == "$upscope": scope.pop()
            elif w[0] == "$var":
                names.setdefault(".".join(scope[1:] + [w[4]]), (w[3], int(w[2])))
            elif w[0] == "$enddefinitions": defs = False
            continue
        c = line.strip()
        if c[0] == "#": t = int(c[1:]); continue
        if c[0] in "01xzXZ": code, v = c[1:], c[0]
        elif c[0] in "bB": v, code = c[1:].split()
        else: continue
        vals.setdefault(code, []).append((t, v.lower()))
    return names, vals, t

def fmt(v, w):
    if "x" in v or "z" in v: return "x"
    n = int(v, 2)
    if w == 32 and n >= 0x10000: return f"{n:08X}"
    return f"{n:X}" if w >= 8 else str(n)

def plot(vcd, out, title, sigs, t0=0, t1=None, note=""):
    names, vals, tend = parse(vcd)
    t1 = t1 or tend
    fig, ax = plt.subplots(figsize=(11.5, 0.5 * len(sigs) + 1.1))
    for i, (sig, label) in enumerate(sigs):
        code, w = names[sig]
        y0 = (len(sigs) - 1 - i) * 1.3
        ch = vals.get(code, [(0, "x")])
        last = [c for c in ch if c[0] <= t0]
        seg = ([(t0, last[-1][1])] if last else []) + [c for c in ch if t0 < c[0] < t1]
        seg.append((t1, seg[-1][1] if seg else "x"))
        col = "#1f5fa8" if i % 2 else "#127a3a"
        prev = None
        for (ta, va), (tb, _) in zip(seg[:-1], seg[1:]):
            if tb <= ta: continue
            if w == 1:
                if va in "xz":
                    ax.fill_between([ta, tb], y0, y0 + .8, color="#d33", alpha=.3, lw=0)
                else:
                    lv = y0 + (.8 if va == "1" else 0)
                    ax.plot([ta, tb], [lv, lv], color=col, lw=1.3)
                    if prev in ("0", "1") and prev != va: ax.plot([ta, ta], [y0, y0 + .8], color=col, lw=1.3)
                prev = va
            else:
                xcol = "#d33" if "x" in va else col
                ax.plot([ta, tb], [y0 + .8, y0 + .8], color=xcol, lw=.9)
                ax.plot([ta, tb], [y0, y0], color=xcol, lw=.9)
                ax.plot([ta, ta], [y0, y0 + .8], color=xcol, lw=.9)
                if tb - ta > (t1 - t0) / 70:
                    ax.text((ta + tb) / 2, y0 + .4, fmt(va, w), ha="center", va="center", fontsize=6.3)
        ax.text(t0 - (t1 - t0) * .01, y0 + .4, label + (f"[{w-1}:0]" if w > 1 else ""),
                ha="right", va="center", fontsize=8, family="monospace", color=col)
    ax.set_xlim(t0, t1); ax.set_ylim(-.3, len(sigs) * 1.3); ax.set_yticks([])
    ticks = ax.get_xticks(); ax.set_xticks(ticks); ax.set_xticklabels([f"{x:g}" for x in ticks], fontsize=7)
    ax.set_xlim(t0, t1)
    ax.set_xlabel("time (ns)" + ("   -   " + note if note else ""), fontsize=8)
    ax.set_title(title.replace("$", r"\$") + "   (Van Thao Minh, EEEEIU22097)", fontsize=9.5)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

if __name__ == "__main__":
    P = sys.argv[1]; S = os.path.join(P, "sim"); V = os.path.join(S, "waves", "vcd"); W = os.path.join(S, "waves")
    plot(f"{S}/flopenr.vcd", f"{W}/wave_flopenr.png", "Lab Ex. 2 - tb_flopenr: load, HOLD with en = 0, asynchronous reset",
         [("clk", "clk"), ("reset", "reset"), ("en", "en"), ("d", "d"), ("q", "q")], 0, 55,
         "q loads 4 at 15 ns, holds at 25/35 ns (en = 0), loads 8 at 45 ns, resets at once at 52 ns")
    plot(f"{S}/dp_fetch.vcd", f"{W}/wave_fetch.png", "Lab Ex. 6 - dp_fetch: FETCH / HOLD cycles",
         [("clk", "clk"), ("reset", "reset"), ("pcen", "pcen"), ("irwrite", "irwrite"), ("pc", "pc"),
          ("readdata", "readdata"), ("dut.aluresult", "aluresult"), ("instr", "instr (IR)")], 0, 90,
         "IR and PC change together at the end of each FETCH cycle and hold in the next one")
    rt = [("clk", "clk"), ("cw", "control word"), ("dut.pc", "pc"), ("dut.instr", "instr"), ("dut.srca", "srca"),
          ("dut.srcb", "srcb"), ("dut.aluresult", "aluresult"), ("dut.aluout", "aluout"), ("dut.regwrite", "regwrite"),
          ("dut.writereg", "writereg")]
    plot(f"{S}/dp_rtype.vcd", f"{W}/wave_rtype.png", "Lab Ex. 7 - dp_rtype: or, and, add, slt (S0 S1 S6 S7 each)", rt, 116, 276,
         "regwrite pulses in S7; writereg = rd in S7")
    mm = [("clk", "clk"), ("cw", "control word"), ("dut.pc", "pc"), ("dut.instr", "instr"), ("dut.iord", "iord"),
          ("dut.adr", "adr"), ("dut.aluout", "aluout"), ("dut.writedata", "writedata"), ("cw", "cw"), ("dut.readdata", "readdata"),
          ("dut.data", "data"), ("dut.memtoreg", "memtoreg"), ("dut.regwrite", "regwrite"), ("dut.wd3", "wd3")]
    mm = [m for i, m in enumerate(mm) if i != 8]
    plot(f"{S}/dp_mem.vcd", f"{W}/wave_mem.png", "Lab Ex. 8a - dp_mem: sw $3, 80($0); sw $2, 76($3); lw $4, 80($0)", mm, 86, 216,
         "iord = 1 in S5 / S3 puts ALUOut on the address; Data takes the memory word at the end of S3; WD3 = Data in S4")
    fb = [("clk", "clk"), ("cw", "control word"), ("dut.pc", "pc"), ("dut.instr", "instr"), ("dut.srca", "srca"), ("dut.srcb", "srcb"),
          ("dut.aluresult", "aluresult"), ("dut.aluout", "aluout"), ("zero", "zero"), ("pcen", "pcen"), ("dut.pcsrc", "pcsrc"), ("dut.pcnext", "pcnext")]
    plot(f"{S}/dp_full.vcd", f"{W}/wave_beq.png", "Lab Ex. 8b - datapath: beq $5, $7 (not taken) and beq $4, $0 (taken)", fb, 236, 346,
         "S8 with zero = 0: pcen = 0;  S8 with zero = 1: pcen = 1, pcsrc = 01, PC <- ALUOut = 0x28")
    md = [("clk", "clk"), ("reset", "reset"), ("op", "op"), ("state", "state"), ("pcwrite", "pcwrite"), ("irwrite", "irwrite"),
          ("alusrca", "alusrca"), ("alusrcb", "alusrcb"), ("iord", "iord"), ("memtoreg", "memtoreg"), ("regwrite", "regwrite")]
    plot(f"{S}/maindec.vcd", f"{W}/wave_maindec.png", "Lab Ex. 9 - maindec with op = lw: S0 S1 S2 S3 S4 S0", md, 0, 75,
         "IorD = 1 only in S3; RegWrite and MemtoReg in S4")
    tp = [("clk", "clk"), ("dut.mips.c.md.state", "state"), ("dut.mips.dp.pc", "pc"), ("dut.mips.dp.instr", "instr"),
          ("dut.mips.dp.srca", "srca"), ("dut.mips.dp.srcb", "srcb"), ("dut.mips.dp.aluresult", "aluresult"), ("dut.mips.dp.aluout", "aluout"),
          ("dut.mips.regwrite", "regwrite"), ("dut.mips.dp.writereg", "writereg"), ("dut.mips.dp.wd3", "wd3"),
          ("memwrite", "memwrite"), ("adr", "adr"), ("writedata", "writedata")]
    plot(f"{S}/top.vcd", f"{W}/wave_top_start.png", "Lab Ex. 10 - tb_top_manual: the first three addi (S0 S1 S9 S10)", tp, 0, 142,
         "RegWrite in S10 writes $2 = 5, $3 = 12, $7 = 3")
    plot(f"{S}/top.vcd", f"{W}/wave_top_end.png", "Lab Ex. 10 - end of the program: lw (5 cycles), j (3), sw 7 -> address 84", tp, 512, 645,
         "MemWrite in S5 of the last sw: adr = 0x54, writedata = 7")
    cb = [("clk", "clk"), ("btn_step", "btn_step"), ("dut.step", "step (debounced)"), ("dut.cpu_clk", "cpu_clk"), ("state", "state"),
          ("dut.pc", "pc"), ("dut.instr", "instr"), ("dut.cycles", "cycles")]
    plot(f"{S}/cpu_board.vcd", f"{W}/wave_cpu_board.png", "Lab Ex. 11 - cpu_board in step mode: one press = one CPU clock", cb, 380, 1240,
         "S0 -> S1 -> S9 -> S10 -> S0 (first addi), DIV = 2, DB = 2 in simulation")
    oi = [("clk", "clk"), ("dut.mips.c.md.state", "state"), ("dut.mips.dp.pc", "pc"), ("dut.mips.dp.instr", "instr"),
          ("dut.mips.c.alusrcb", "alusrcb"), ("dut.mips.c.alucontrol", "alucontrol"), ("dut.mips.dp.srca", "srca"),
          ("dut.mips.dp.zeroimm", "zeroimm"), ("dut.mips.dp.srcb", "srcb"), ("dut.mips.dp.aluresult", "aluresult"),
          ("dut.mips.regwrite", "regwrite"), ("dut.mips.dp.writereg", "writereg"), ("dut.mips.dp.wd3", "wd3")]
    plot(f"{V}/ori.vcd", f"{W}/wave_ori.png", "Lab Ex. 12 - ori processor: ori $3, $0, 0xFFFF and ori $4, $2, 0 (S12 ORIEX, S13 ORIWB)", oi, 52, 142,
         "S12: alusrcb = 100 (ZeroImm = 0000FFFF), alucontrol = 001 (or); S13: regwrite, writereg = rt")
    plot(f"{V}/ori.vcd", f"{W}/wave_ori2.png", "Lab Ex. 12 - ori $6, $6, 0x0A and ori $9, $6, 0x0F: OR, not ADD (0x5F, not 0x69)", oi, 222, 312,
         "this pair of instructions is the only one in the test that kills mutant M2 (ALUOp = add)")
    bg = [("clk", "clk"), ("dut.mips.c.md.state", "state"), ("dut.mips.c.irwrite", "irwrite"), ("dut.mips.dp.pc", "pc"),
          ("dut.mips.dp.instr", "instr"), ("dut.mips.regwrite", "regwrite"), ("dut.mips.dp.writereg", "writereg"), ("dut.mips.dp.wd3", "wd3")]
    plot(f"{V}/bug2.vcd", f"{W}/wave_bug2.png", "Lab Ex. 10 B4 - bug 2 (IR without enable): IR changes in S1 although IRWrite = 0", bg, 0, 100,
         "the IR loads Mem[PC + 4] at the end of S1 -> S10 writes the wrong register ($3 instead of $2)")
    print("ok")
