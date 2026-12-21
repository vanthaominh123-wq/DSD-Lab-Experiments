"""Waveform figures for the Lab 3 homework from the VCD files written by the testbenches.
Signal order: inputs (testbench regs) - internal nets of the dut - outputs (testbench wires).
usage: python plot_vcd.py <sim folder> <output folder> [ids...]"""
import sys, os, re, glob, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def parse(path):
    sigs, scope, vals, t = {}, [], {}, 0
    order = []
    with open(path) as f:
        defs = True
        for line in f:
            w = line.split()
            if not w: continue
            if defs:
                if w[0] == "$scope": scope.append(w[2])
                elif w[0] == "$upscope": scope.pop()
                elif w[0] == "$var":
                    typ, width, code, name = w[1], int(w[2]), w[3], w[4]
                    rng = w[5] if len(w) > 5 and w[5].startswith("[") else ""
                    key = (tuple(scope), name)
                    sigs.setdefault(code, []).append(key)
                    order.append((key, typ, width, code))
                elif w[0] == "$enddefinitions": defs = False
                continue
            c = line.strip()
            if c.startswith("#"): t = int(c[1:]); continue
            if c[0] in "01xzXZ": code, v = c[1:], c[0]
            elif c[0] in "bB": v, code = c[1:].split();
            else: continue
            vals.setdefault(code, []).append((t, v.lower()))
    return order, vals, t

def fmt(v, width):
    if width == 1: return v
    if "x" in v or "z" in v: return v if len(set(v)) == 1 else "x"
    n = int(v, 2)
    return f"{n:X}" if width > 4 else str(n)

def plot(path, out, title, max_internal=10):
    order, vals, tend = parse(path)
    tb = order[0][0][0][0]
    ins, outs, internal = [], [], []
    ports = set()
    for key, typ, width, code in order:
        sc, name = key
        if typ == "integer" or name in ("i", "errors", "k", "n", "j"): continue
        if len(sc) == 1:
            (ins if typ == "reg" else outs).append((name, width, code))
            ports.add(name)
    seen = set()
    for key, typ, width, code in order:
        sc, name = key
        if len(sc) == 2 and sc[1] == "dut" and name not in ports and code not in seen and typ != "integer":
            internal.append((name, width, code)); seen.add(code)
    internal = internal[:max_internal]
    rows = [(n, w, c, "in") for n, w, c in ins] + [(n, w, c, "int") for n, w, c in internal] + \
           [(n, w, c, "out") for n, w, c in outs]
    tmax = max(tend, 1)
    colors = {"in": "#127a3a", "int": "#8a5a00", "out": "#1f5fa8"}
    fig, ax = plt.subplots(figsize=(11, 0.42 * len(rows) + 1.0))
    for idx, (name, width, code, kind) in enumerate(rows):
        y0 = (len(rows) - 1 - idx) * 1.3
        ch = vals.get(code, [(0, "x")])
        ch = ch + [(tmax, ch[-1][1])]
        col = colors[kind]
        for (ta, va), (tb_, _) in zip(ch[:-1], ch[1:]):
            if tb_ <= ta: continue
            if width == 1:
                if va in "xz":
                    ax.fill_between([ta, tb_], y0, y0 + .8, color="#d33" if va == "x" else "#999", alpha=.35, lw=0)
                    ax.plot([ta, tb_], [y0 + .4, y0 + .4], color="#d33" if va == "x" else "#777", lw=1)
                else:
                    lv = y0 + (0.8 if va == "1" else 0)
                    ax.plot([ta, tb_], [lv, lv], color=col, lw=1.3)
            else:
                ax.plot([ta, tb_], [y0 + .8, y0 + .8], color=col, lw=.9)
                ax.plot([ta, tb_], [y0, y0], color=col, lw=.9)
                ax.plot([ta, ta], [y0, y0 + .8], color=col, lw=.9)
                if (tb_ - ta) > tmax / 90:
                    ax.text((ta + tb_) / 2, y0 + .4, fmt(va, width), ha="center", va="center", fontsize=6)
        # vertical edges for 1-bit signals
        if width == 1:
            for (ta, va), (tb_, vb) in zip(ch[:-1], ch[1:]):
                pass
            prev = None
            for ta, va in ch[:-1]:
                if prev is not None and prev in "01" and va in "01" and prev != va:
                    ax.plot([ta, ta], [y0, y0 + .8], color=col, lw=1.3)
                prev = va
        label = name + (f"[{width-1}:0]" if width > 1 else "")
        ax.text(-tmax * 0.01, y0 + .4, label, ha="right", va="center", fontsize=7.5, family="monospace", color=col)
    ax.set_xlim(0, tmax); ax.set_ylim(-0.3, len(rows) * 1.3)
    ax.set_yticks([]); ax.tick_params(labelsize=7)
    ax.set_xlabel("time (ps)  -  green: inputs, brown: internal nets, blue: outputs", fontsize=7.5)
    ax.set_title(title, fontsize=9.5)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    os.makedirs(dst, exist_ok=True)
    ids = sys.argv[3:] or sorted(os.path.basename(p)[3:-4] for p in glob.glob(os.path.join(src, "tb_*.vcd")))
    for i in ids:
        p = os.path.join(src, f"tb_{i}.vcd")
        if os.path.exists(p):
            plot(p, os.path.join(dst, f"wave_{i}.png"), f"Exercise {i} - tb_{i}.v  (Van Thao Minh, EEEEIU22097)")
    print("plotted", len(ids))
