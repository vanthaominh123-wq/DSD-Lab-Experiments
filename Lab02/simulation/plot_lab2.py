"""Timing diagrams for the Lab 2 report from tb_lab2_waves.log"""
import sys, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(log, h, w):
    hdr, rows = None, []
    for line in open(log):
        p = line.strip().split(",")
        if p[0] == h: hdr = p[1:]
        elif p[0] == w: rows.append(p[2:])
    return hdr, rows

def plot(hdr, rows, out, title, buses=(), skip=(), xlabel="step"):
    keep = [k for k, n in enumerate(hdr) if n not in skip]
    names = [hdr[k] for k in keep]
    n = len(rows)
    fig, ax = plt.subplots(figsize=(max(8, n * 0.32), 0.6 * len(names) + 0.9))
    for idx, k in enumerate(keep):
        name = hdr[k]; y0 = (len(names) - 1 - idx) * 1.4
        vals = [r[k] for r in rows]
        if name in buses:
            t0 = 0
            for t in range(1, n + 1):
                if t == n or vals[t] != vals[t0]:
                    x0, x1 = t0, t
                    ax.plot([x0 + .1, x1 - .1], [y0 + .9, y0 + .9], color="#1f5fa8", lw=1.1)
                    ax.plot([x0 + .1, x1 - .1], [y0, y0], color="#1f5fa8", lw=1.1)
                    for xa, xb in ((x0, x0 + .1), (x1, x1 - .1)):
                        ax.plot([xa, xb], [y0 + .45, y0 + .9], color="#1f5fa8", lw=1.1)
                        ax.plot([xa, xb], [y0 + .45, y0], color="#1f5fa8", lw=1.1)
                    if x1 - x0 >= 1:
                        ax.text((x0 + x1) / 2, y0 + .45, vals[t0], ha="center", va="center",
                                fontsize=6.5 if len(vals[t0]) > 3 else 7.5)
                    t0 = t
        else:
            xs, ys = [], []
            for t, v in enumerate(vals):
                lv = y0 + (0.9 if v == "1" else 0); xs += [t, t + 1]; ys += [lv, lv]
            ax.plot(xs, ys, color="#127a3a", lw=1.5)
        ax.text(-0.4, y0 + .45, name, ha="right", va="center", fontsize=9, family="monospace")
    for t in range(n + 1): ax.axvline(t, color="#e6e6e6", lw=0.5, zorder=0)
    ax.set_xlim(-max(3, n * 0.12), n); ax.set_ylim(-0.4, len(names) * 1.4)
    ax.set_yticks([]); step = max(1, n // 20)
    ax.set_xticks(range(0, n + 1, step)); ax.tick_params(labelsize=7)
    ax.set_xlabel(xlabel, fontsize=8); ax.set_title(title, fontsize=10)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=160); plt.close(fig)

log = sys.argv[1] if len(sys.argv) > 1 else "tb_lab2_waves.log"
h, r = load(log, "H3", "W3")
plot(h, r, "wave_ex3.png", "Exp 3 - D latch vs D flip-flops (async / sync reset)")
h, r = load(log, "H4", "W4")
plot(h, r[:48], "wave_ex4.png", "Exp 4 - tick_gen (N = 4) driving the seconds counters (ones MAX 9, tens MAX 5)",
     buses=("s0", "s1"), skip=("clk",), xlabel="clock cycle")
h, r = load(log, "H5", "W5")
h = ["lfsr"] + [f"kr[{5-i}]" for i in range(6)]
r = [[row[0]] + list(row[1]) for row in r]
plot(h, r, "wave_ex5.png", "Exp 5 - LFSR from seed 01 and 6-bit Knight Rider (one step per clock)",
     buses=("lfsr", "kr"), xlabel="clock cycle")
print("ok")
