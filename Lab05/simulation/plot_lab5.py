"""Waveform figures for Lab 5 from the VCD files of the testbenches (sim/out/*.vcd).
usage: python plot_lab5.py <lab5 folder>      -> sim/waves/wave_<name>.png"""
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
    ticks = ax.get_xticks(); ax.set_xticks(ticks); ax.set_xticklabels([f"{x/1000:g}" for x in ticks], fontsize=7)
    ax.set_xlim(t0, t1)
    ax.set_xlabel("time (ns)" + ("   -   " + note if note else ""), fontsize=8)
    ax.set_title(title.replace("$", r"\$") + "   (Van Thao Minh, EEEEIU22097)", fontsize=9.5)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

if __name__ == "__main__":
    # the VCDs are made fresh in sim/waves/vcd by sim/make_waves.sh, each with the right processor version
    P = sys.argv[1]; V = os.path.join(P, "sim", "waves", "vcd"); W = os.path.join(P, "sim", "waves")
    plot(f"{V}/fetch.vcd", f"{W}/wave_fetch.png", "Exp 3 step A - tb_fetch: PC, PC + 4 and the instruction",
         [("clk", "clk"), ("reset", "reset"), ("pc", "pc"), ("dut.pcplus4", "pcplus4"), ("instr", "instr")])
    top = [("clk", "clk"), ("reset", "reset"), ("dut.mips.pc", "pc"), ("dut.mips.instr", "instr"), ("dut.mips.dp.srca", "srca"),
           ("dut.mips.dp.srcb", "srcb"), ("dut.mips.dp.aluout", "aluout"), ("dut.mips.dp.zero", "zero"), ("dut.mips.pcsrc", "pcsrc"),
           ("dut.mips.jump", "jump"), ("dut.mips.dp.regwrite", "regwrite"), ("dut.mips.dp.writereg", "writereg"),
           ("dut.mips.dp.result", "result"), ("memwrite", "memwrite"), ("writedata", "writedata"), ("dut.readdata", "readdata")]
    plot(f"{V}/memfile.vcd", f"{W}/wave_memfile.png", "Exp 4 - tb_top PROG = memfile: the complete processor", top, 0, 185000)
    plot(f"{V}/memfile.vcd", f"{W}/wave_beq.png", "Exp 4 - beq $4, $0, around at 0x20 (cycle 8, 100 - 110 ns): taken", top, 80000, 130000,
         "zero = 1 and branch = 1 -> pcsrc = 1, next pc = 0x24 + 1 x 4 = 0x28")
    plot(f"{V}/memfile.vcd", f"{W}/wave_lw.png", "Exp 4 - sw $7, 68($3) (cycle 12) and lw $2, 80($0) (cycle 13, 150 - 160 ns)", top, 130000, 175000,
         "lw: aluout = 0x50 is the address, readdata = 7, memtoreg = 1 -> result = 7 written to $2")
    ext = top[:9] + [("dut.mips.dp.zeroext", "zeroext"), ("dut.mips.dp.signimm", "signimm"), ("dut.mips.dp.regwrite", "regwrite"),
                     ("dut.mips.dp.writereg", "writereg"), ("dut.mips.dp.result", "result")]
    plot(f"{V}/test_ext.vcd", f"{W}/wave_test_ext.png", "Exp 6 - tb_top PROG = test_ext: ori (zero extension) and the bne loop", ext, 0, 150000,
         "cycle 0/1: zeroext = 1, signimm = 0x8001 / 0x00f0;  bne taken while zero = 0")
    bon = top[:9] + [("dut.mips.dp.jump", "jump"), ("dut.mips.dp.link", "link"), ("dut.mips.dp.jr", "jr"), ("dut.mips.dp.regwrite", "regwrite"),
                     ("dut.mips.dp.writereg", "writereg"), ("dut.mips.dp.result", "result")]
    plot(f"{V}/bonus.vcd", f"{W}/wave_bonus_jal.png", "Bonus - lui + ori, andi, slti, then jal sum at 0x24 (cycle 9, 110 - 120 ns)", bon, 20000, 170000,
         "lui/ori: result 12340000 -> 12345678;  jal: jump = link = 1, writereg = 31, result = PC + 4 = 0x28")
    plot(f"{V}/bonus.vcd", f"{W}/wave_bonus_jr.png", "Bonus - end of sum(5): beq taken to ret, jr $ra at 0x60 (cycle 32, 340 - 350 ns)", bon, 300000, 390000,
         "jr = 1, regwrite = 0, srca = R[31] = 0x28 -> next pc = 0x28 (the sw after the first jal)")
    print("ok")
