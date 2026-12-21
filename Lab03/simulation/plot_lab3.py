"""Timing diagrams for the Lab 3 report from tb_lab3.log (W1, W3, W5 traces)"""
import sys, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(log, h, w):
    hdr, rows = None, []
    for line in open(log):
        p = line.strip().split(",")
        if p[0] == h: hdr = p[1:]
        elif p[0] == w: rows.append(p[1:])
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


log = sys.argv[1] if len(sys.argv) > 1 else "tb_lab3.log"
h, r = load(log, "H1", "W1")
plot(h, r, "wave_ex1.png", "Exp 1 - key_pulse: KEY1 pressed for 6 clocks -> one pulse of exactly one clock",
     buses=("presses",), xlabel="clock cycle")
# Ex2: one column per entered bit, from the 'bit n' lines
import re
rows = []
for line in open(log):
    m = re.match(r"\s+bit\s+(\d+)\s+x=(\d) \| Mealy z before=(\d) \| Moore st=(\d) z=(\d) \| Mealy st=(\d)", line)
    if m: rows.append([m.group(2), m.group(3), m.group(4), m.group(5), m.group(6)])
plot(["x (SW0)", "Mealy z (before)", "Moore st", "Moore z", "Mealy st"], rows, "wave_ex2.png",
     "Exp 2 - input 1 0 1 1 0 1 1 1 0 1 1: Mealy z = 1 BEFORE the press, Moore z = 1 AFTER it",
     buses=("Moore st", "Mealy st"), xlabel="bit number (one KEY1 press per bit)")
h, r = load(log, "H3", "W3")
r = [[row[0], row[1], row[2], row[3], row[4]] for row in r]
plot(["state", "t (HEX0)", "req", "ns RYG", "ew RYG"], r, "wave_ex3.png",
     "Exp 3 - one full cycle (8-2-1-8-2-1 s), then a pedestrian request at t = 7 shortens NS green to 2 s",
     buses=("state", "t (HEX0)", "ns RYG", "ew RYG"), xlabel="second (one tick per column)")
h, r = load(log, "H5", "W5")
r = [row[:6] for row in r]
plot(["st", "store", "we", "addr", "len", "q"], r[:71], "wave_ex5.png",
     "Exp 5 - recording 3C, A5, 81 (one-clock WRITE state, we = 1), then playback",
     buses=("st", "addr", "len", "q"), xlabel="clock cycle")
