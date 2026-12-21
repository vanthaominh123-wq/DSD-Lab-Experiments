"""Waveform figures for Lab 4 from the VCD files of the testbenches (sim/out/*.vcd).
usage: python plot_lab4.py <lab4 folder>      -> sim/waves/wave_<name>.png"""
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
    if w == 32 and n >= 2**31: n -= 2**32; return f"{n & 0xFFFFFFFF:08X}"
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
    ax.set_title(title + "   (Van Thao Minh, EEEEIU22097)", fontsize=9.5)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

if __name__ == "__main__":
    P = sys.argv[1]; O = os.path.join(P, "sim", "out"); W = os.path.join(P, "sim", "waves")
    os.makedirs(W, exist_ok=True)
    plot(f"{O}/flopenr.vcd", f"{W}/wave_flopenr.png", "Exp 1 - tb_flopenr: flopr and flopenr side by side",
         [("clk", "clk"), ("reset", "reset"), ("en", "en"), ("d", "d"), ("q", "q (flopr)"), ("qe", "qe (flopenr)")])
    plot(f"{O}/pc_inc.vcd", f"{W}/wave_pc_inc.png", "Exp 3 - tb_pc_inc: PC = PC + 4 with clock enable",
         [("clk", "clk"), ("reset", "reset"), ("en", "en"), ("pc", "pc"), ("pcplus4", "pcplus4"), ("exp_pc", "exp_pc (model)")],
         0, 160000, "pc holds at 0x18 while en = 0")
    plot(f"{O}/fetch.vcd", f"{W}/wave_fetch.png", "Exp 5 - tb_fetch: PC -> instruction memory -> instruction",
         [("clk", "clk"), ("reset", "reset"), ("en", "en"), ("pc", "pc"), ("instr", "instr"), ("dut.pcplus4", "pcplus4")])
    plot(f"{O}/dmem.vcd", f"{W}/wave_dmem.png", "Exp 9 - tb_dmem: synchronous write, combinational read",
         [("clk", "clk"), ("we", "we"), ("a", "a"), ("wd", "wd"), ("rd", "rd")], 0, 90000)
    plot(f"{O}/rtype_dp.vcd", f"{W}/wave_rtype_dp.png", "Exp 10 - tb_rtype_dp: register file + ALU execute R-type operations",
         [("clk", "clk"), ("we", "we"), ("load", "load"), ("alucontrol", "alucontrol"), ("rd", "rd"), ("rs", "rs"), ("rt", "rt"),
          ("srca", "srca"), ("srcb", "srcb"), ("aluout", "aluout"), ("rdval", "rdval"), ("zero", "zero")])
    print("ok")
