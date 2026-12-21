"""Block diagrams for the Lab 2 report (matplotlib)."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle

BLUE, FILL, VH = "#1f3a68", "#eaf0fa", "#fff4d6"

def new(w, h):
    fig, ax = plt.subplots(figsize=(w, h)); ax.set_xlim(0, w * 10); ax.set_ylim(0, h * 10)
    ax.axis("off"); return fig, ax

def box(ax, x, y, w, h, text, fill=FILL, fs=9, bold=False):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3,rounding_size=1.2",
                                fc=fill, ec=BLUE, lw=1.3))
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs,
            weight="bold" if bold else "normal")
    return (x, y, w, h)

def arrow(ax, pts, label=None, lpos=0, fs=8, off=(0, 1.2), head=True):
    xs, ys = zip(*pts)
    ax.plot(xs[:-1] + (xs[-1],), ys, color="black", lw=1.1)
    if head:
        ax.annotate("", xy=pts[-1], xytext=pts[-2], arrowprops=dict(arrowstyle="-|>", color="black", lw=1.1))
    if label:
        (x0, y0), (x1, y1) = pts[lpos], pts[lpos + 1]
        ax.text((x0 + x1) / 2 + off[0], (y0 + y1) / 2 + off[1], label, ha="center", va="bottom", fontsize=fs)

def txt(ax, x, y, s, fs=9, ha="center", **k): ax.text(x, y, s, ha=ha, va="center", fontsize=fs, **k)

def save(fig, name): fig.tight_layout(); fig.savefig(name, dpi=170); plt.close(fig)

# ---------------------------------------------------------------- Ex1
fig, ax = new(10, 5.2)
for i in range(4):
    y = 40 - i * 11
    txt(ax, 6, y + 3.5, f"SW[{4*i+3}:{4*i}]", ha="right")
    arrow(ax, [(7, y + 3.5), (17, y + 3.5)])
    box(ax, 17, y, 14, 7, "hex7seg")
    arrow(ax, [(31, y + 3.5), (41, y + 3.5)], f"s{i}")
    box(ax, 41, y, 12, 7, "blank\nmux", fill=VH, fs=8)
    arrow(ax, [(53, y + 3.5), (61, y + 3.5)]); txt(ax, 62, y + 3.5, f"HEX{i}", ha="left")
arrow(ax, [(47, 2), (47, 7)], head=True); txt(ax, 47, 0.8, "SW[17] (1 = blank)", fs=8)
for i in range(4):
    y = 40 - i * 11
    txt(ax, 76, y + 3.5, f"ID[{4*(3-i)+3}:{4*(3-i)}]", ha="right", fs=8)
    arrow(ax, [(77, y + 3.5), (82, y + 3.5)]); box(ax, 82, y, 10, 7, "hex7seg", fs=8)
    arrow(ax, [(92, y + 3.5), (95, y + 3.5)]); txt(ax, 95.5, y + 3.5, f"HEX{7-i}", ha="left", fs=8)
txt(ax, 85, 50, "STUDENT_ID (parameter)", fs=9, weight="bold")
txt(ax, 33, 50, "switch digits", fs=9, weight="bold")
save(fig, "blk_ex1.png")

# ---------------------------------------------------------------- Ex2
fig, ax = new(9, 4.2)
box(ax, 32, 10, 20, 24, "alu4\n\n8 operations\nflags Z C V N", bold=False, fs=10)
for (y, s) in ((29, "A = SW[3:0]"), (22, "B = SW[7:4]"), (15, "op = SW[10:8]")):
    txt(ax, 3, y, s, ha="left"); arrow(ax, [(18, y), (32, y)])
arrow(ax, [(52, 27), (64, 27)], "Y[3:0]"); box(ax, 64, 23, 12, 8, "hex7seg"); arrow(ax, [(76, 27), (82, 27)])
txt(ax, 83, 27, "HEX0", ha="left")
arrow(ax, [(52, 16), (82, 16)], "{N, V, C, Z}"); txt(ax, 83, 16, "LEDG[3:0]", ha="left")
txt(ax, 42, 4, "A -> HEX6,  B -> HEX4,  op -> HEX2  (three more hex7seg)", fs=9)
save(fig, "blk_ex2.png")

# ---------------------------------------------------------------- Ex3
fig, ax = new(10, 5)
rows = [("d_latch", "SW1 = g, SW0 = d", "LEDR0"), ("dff_async", "KEY0 = clk, KEY1 = rst_n, SW0 = d", "LEDR1"),
        ("dff_sync", "KEY0 = clk, KEY1 = rst_n, SW0 = d", "LEDR2"),
        ("reg_en #(8)", "KEY0 = clk, KEY1 = rst_n, SW2 = en, SW[17:10] = d", "LEDR[17:10], HEX1-0")]
for i, (m, inp, out) in enumerate(rows):
    y = 38 - i * 11
    txt(ax, 36, y + 3.5, inp, ha="right", fs=8.5); arrow(ax, [(37, y + 3.5), (44, y + 3.5)])
    box(ax, 44, y, 16, 7, m, fill=VH if i == 0 else FILL)
    arrow(ax, [(60, y + 3.5), (67, y + 3.5)]); txt(ax, 68, y + 3.5, out, ha="left", fs=8.5)
txt(ax, 50, 1.5, "clk = ~KEY[0] (manual clock, one press = one rising edge)    rst_n = KEY[1]", fs=8.5)
save(fig, "blk_ex3.png")

# ---------------------------------------------------------------- reg_en one bit
fig, ax = new(7, 3)
box(ax, 18, 8, 12, 14, "2:1\nMUX", fs=9)
box(ax, 42, 6, 14, 18, "D FF\n\nclk  rst_n", fs=9)
txt(ax, 4, 18, "d", ha="left"); arrow(ax, [(7, 18), (18, 18)]); txt(ax, 17, 18, "1", ha="right", fs=7)
arrow(ax, [(30, 15), (42, 15)])
arrow(ax, [(56, 15), (66, 15)]); txt(ax, 67, 15, "q", ha="left")
arrow(ax, [(61, 15), (61, 27), (12, 27), (12, 12), (18, 12)], head=True); txt(ax, 17, 12, "0", ha="right", fs=7)
txt(ax, 24, 2, "en (select)", fs=8); arrow(ax, [(24, 4), (24, 8)])
save(fig, "blk_regen.png")

# ---------------------------------------------------------------- stopwatch (Ex4 / Ex6)
def stopwatch(name, cnt):
    fig, ax = new(11, 4.8)
    box(ax, 2, 32, 15, 8, "tick_gen\nN = CLK_HZ", fs=8); box(ax, 2, 18, 15, 8, "tick_gen\nN = CLK_HZ/100", fs=8)
    box(ax, 22, 24, 7, 12, "MUX", fs=7, fill=VH); arrow(ax, [(17, 36), (22, 33)]); arrow(ax, [(17, 22), (22, 27)])
    txt(ax, 25.5, 41, "SW17", fs=7); arrow(ax, [(25.5, 39.5), (25.5, 36)])
    ax.add_patch(Circle((34, 30), 2.2, fc="white", ec="black")); txt(ax, 34, 30, "&", fs=8)
    arrow(ax, [(29, 30), (31.8, 30)]); txt(ax, 34, 37, "run = SW0", fs=7); arrow(ax, [(34, 35.5), (34, 32.2)])
    labels = [("s0", "MAX 9", "HEX0"), ("s1", "MAX 5", "HEX1"), ("m0", "MAX 9", "HEX2"), ("m1", "MAX 5", "HEX3")]
    x = 40
    arrow(ax, [(36.2, 30), (x, 30)], "en", off=(0, 0.8))
    for k, (q, mx, hx) in enumerate(labels):
        box(ax, x, 24, 13, 12, f"{cnt}\n{mx}", fs=7.5)
        arrow(ax, [(x + 6.5, 24), (x + 6.5, 14)], q, off=(2, -1)); box(ax, x + 1, 6, 11, 8, "hex7seg", fs=7.5)
        arrow(ax, [(x + 6.5, 6), (x + 6.5, 1.5)]); txt(ax, x + 8.5, 2.2, hx, fs=7.5, ha="left")
        if k < 3: arrow(ax, [(x + 13, 30), (x + 17, 30)], f"c{k}", off=(0, 0.6))
        x += 17
    txt(ax, 75, 45, f"{name}: every flip-flop is clocked by CLOCK_50; clr = ~KEY0, rst_n = KEY3", fs=8.5)
    save(fig, f"blk_{name}.png")
stopwatch("ex4", "bcd_counter")
stopwatch("ex6", "bcd_counter_vhd\n(VHDL)")

# ---------------------------------------------------------------- Ex5 LFSR
fig, ax = new(10, 3.6)
for i in range(8):
    x = 12 + (7 - i) * 9
    box(ax, x, 14, 7, 8, f"q{i}", fs=9)
    if i < 7: arrow(ax, [(x - 2, 18), (x, 18)]) if False else None
for i in range(7):   # shift left: q(i) -> q(i+1)  (drawn right-to-left)
    x = 12 + (7 - i) * 9
    arrow(ax, [(x, 18), (x - 2, 18)])
taps = [7, 5, 4, 3]
for t in taps:
    x = 12 + (7 - t) * 9 + 3.5
    ax.plot([x, x], [22, 28], color="black", lw=1)
ax.plot([12 + 3.5, 12 + 4 * 9 + 3.5], [28, 28], color="black", lw=1)
ax.add_patch(Circle((90, 28), 2.5, fc="white", ec="black")); txt(ax, 90, 28, "XOR", fs=6)
arrow(ax, [(12 + 4 * 9 + 3.5, 28), (87.5, 28)])
arrow(ax, [(92.5, 28), (96, 28), (96, 18), (12 + 7 * 9 + 7, 18)])
txt(ax, 50, 33, "fb = q7 ^ q5 ^ q4 ^ q3   (x^8 + x^6 + x^5 + x^4 + 1),   q <= {q[6:0], fb}", fs=9)
txt(ax, 50, 7, "reset: q = 01   load: q = seed (0 -> 01)   en = 5 Hz tick & SW2", fs=8.5)
save(fig, "blk_ex5.png")

# ---------------------------------------------------------------- bonus PWM
fig, ax = new(8, 3)
box(ax, 5, 10, 16, 10, "8-bit counter\n(every clock)", fs=8)
box(ax, 32, 10, 14, 10, "comparator\ncnt < duty", fs=8)
arrow(ax, [(21, 15), (32, 15)], "cnt")
txt(ax, 39, 27, "duty = SW[7:0]", fs=8); arrow(ax, [(39, 25.5), (39, 20)])
arrow(ax, [(46, 15), (60, 15)], "pwm"); txt(ax, 61, 15, "LEDR, LEDG", ha="left", fs=8.5)
save(fig, "blk_bonus.png")
print("ok")
