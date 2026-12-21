"""Draw timing diagrams from the 'H,'/'V,' lines printed by the testbenches."""
import sys, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(log):
    hdr, rows = None, []
    for line in open(log):
        if line.startswith("H,"): hdr = line.strip().split(",")[1:]
        elif line.startswith("V,"): rows.append(line.strip().split(",")[2:])
    return hdr, rows

def plot(log, out, title, maxrows=None, buses=(), step=1):
    hdr, rows = load(log)
    rows = rows[::step]
    if maxrows: rows = rows[:maxrows]
    n = len(rows)
    fig, ax = plt.subplots(figsize=(max(7, n*0.55), 0.55*len(hdr)+0.8))
    for k, name in enumerate(hdr):
        y0 = (len(hdr)-1-k)*1.4
        vals = [r[k] for r in rows]
        if name in buses:
            for t, v in enumerate(vals):
                ax.plot([t+0.08, t+0.92], [y0+1, y0+1], color="#1f5fa8", lw=1.2)
                ax.plot([t+0.08, t+0.92], [y0, y0], color="#1f5fa8", lw=1.2)
                ax.plot([t, t+0.08], [y0+0.5, y0+1], color="#1f5fa8", lw=1.2)
                ax.plot([t, t+0.08], [y0+0.5, y0], color="#1f5fa8", lw=1.2)
                ax.plot([t+0.92, t+1], [y0+1, y0+0.5], color="#1f5fa8", lw=1.2)
                ax.plot([t+0.92, t+1], [y0, y0+0.5], color="#1f5fa8", lw=1.2)
                ax.text(t+0.5, y0+0.5, v, ha="center", va="center", fontsize=7)
        else:
            xs, ys = [], []
            for t, v in enumerate(vals):
                lvl = y0 + (0.9 if v == "1" else 0)
                xs += [t, t+1]; ys += [lvl, lvl]
            ax.plot(xs, ys, drawstyle="steps-post", color="#127a3a", lw=1.5)
        ax.text(-0.3, y0+0.45, name, ha="right", va="center", fontsize=9, family="monospace")
    for t in range(n+1): ax.axvline(t, color="#ddd", lw=0.5, zorder=0)
    ax.set_xlim(-2.2, n); ax.set_ylim(-0.4, len(hdr)*1.4)
    ax.set_yticks([]); ax.set_xticks(range(0, n+1, max(1, n//16)))
    ax.set_xticklabels([str(10*t) for t in range(0, n+1, max(1, n//16))], fontsize=7)
    ax.set_xlabel("time (ns)", fontsize=8); ax.set_title(title, fontsize=10)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=160); plt.close(fig)

if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else "."
    plot(f"{d}/tb_ex1_allgates.log", f"{d}/wave_ex1.png", "Exp 1 - all logic gates")
    plot(f"{d}/tb_ex2_half_adder.log", f"{d}/wave_ex2.png", "Exp 2 - half adder")
    plot(f"{d}/tb_ex3_full_adder.log", f"{d}/wave_ex3.png", "Exp 3 - full adder")
    plot(f"{d}/tb_ex4_ripple_adder.log", f"{d}/wave_ex4.png", "Exp 4 - 4-bit ripple carry adder (every 23rd of 512 vectors)", 23, buses=("A","B","Sum"), step=23)
    plot(f"{d}/tb_ex5_mux21.log", f"{d}/wave_ex5.png", "Exp 5 - 2:1 multiplexer")
    plot(f"{d}/tb_ex6_mux41.log", f"{d}/wave_ex6.png", "Exp 6 - 4:1 multiplexer (first 32 of 64 vectors)", 32)
    plot(f"{d}/tb_ex7_mux161.log", f"{d}/wave_ex7.png", "Exp 7 - 16:1 multiplexer, in = 0xA5C3, select sweep", buses=("in","s"))
