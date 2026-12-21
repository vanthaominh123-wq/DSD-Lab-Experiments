"""State diagrams and block diagrams for the Lab 3 report (matplotlib). Writes ../doc/*.png"""
import math, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, FancyArrowPatch

BLUE, FILL, VH, ORG = "#1f3a68", "#eaf0fa", "#fff4d6", "#d9480f"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "doc")
os.makedirs(OUT, exist_ok=True)

def new(w, h):
    fig, ax = plt.subplots(figsize=(w, h)); ax.set_xlim(0, w * 10); ax.set_ylim(0, h * 10)
    ax.set_aspect("equal"); ax.axis("off"); return fig, ax

def save(fig, name):
    fig.tight_layout(); fig.savefig(os.path.join(OUT, name), dpi=170); plt.close(fig)

# ------------------------------------------------------------------ state diagrams
R = 5.0
def state(ax, xy, name, sub="", fill=FILL, double=False):
    ax.add_patch(Circle(xy, R, fc=fill, ec=BLUE, lw=1.5))
    if double: ax.add_patch(Circle(xy, R - 0.8, fc="none", ec=BLUE, lw=1.0))
    ax.text(xy[0], xy[1] + (1.2 if sub else 0), name, ha="center", va="center", fontsize=10, weight="bold")
    if sub: ax.text(xy[0], xy[1] - 1.8, sub, ha="center", va="center", fontsize=7.5)

def trans(ax, a, b, label, rad=0.0, color="black", lpos=0.5, loff=(0, 0), fs=8):
    (x0, y0), (x1, y1) = a, b
    d = math.hypot(x1 - x0, y1 - y0); ux, uy = (x1 - x0) / d, (y1 - y0) / d
    p0 = (x0 + ux * R, y0 + uy * R); p1 = (x1 - ux * R, y1 - uy * R)
    ar = FancyArrowPatch(p0, p1, connectionstyle=f"arc3,rad={rad}", arrowstyle="-|>",
                         mutation_scale=11, lw=1.2, color=color)
    ax.add_patch(ar)
    # label at the arc's midpoint
    mx, my = (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2
    nx, ny = (p1[1] - p0[1]), -(p1[0] - p0[0])
    nd = math.hypot(nx, ny) or 1
    h = rad * math.hypot(p1[0] - p0[0], p1[1] - p0[1]) / 2
    lx, ly = mx + nx / nd * h + loff[0], my + ny / nd * h + loff[1]
    ax.text(lx, ly, label, ha="center", va="center", fontsize=fs, color=color,
            bbox=dict(fc="white", ec="none", pad=0.6))

def loop(ax, c, label, ang=90, color="black", fs=8):
    a = math.radians(ang)
    p0 = (c[0] + R * math.cos(a - 0.45), c[1] + R * math.sin(a - 0.45))
    p1 = (c[0] + R * math.cos(a + 0.45), c[1] + R * math.sin(a + 0.45))
    ax.add_patch(FancyArrowPatch(p0, p1, connectionstyle="arc3,rad=1.9", arrowstyle="-|>",
                                 mutation_scale=10, lw=1.2, color=color))
    ax.text(c[0] + (R + 6.0) * math.cos(a), c[1] + (R + 6.0) * math.sin(a), label,
            ha="center", va="center", fontsize=fs, color=color)

def reset_arrow(ax, c, txt="rst_n = 0"):
    ax.annotate("", xy=(c[0] - R, c[1]), xytext=(c[0] - R - 7, c[1]),
                arrowprops=dict(arrowstyle="-|>", lw=1.2))
    ax.text(c[0] - R - 7.5, c[1], txt, ha="right", va="center", fontsize=7.5)

# Moore 1011
fig, ax = new(10, 4.2)
P = {0: (16, 20), 1: (36, 20), 2: (56, 20), 3: (76, 20), 4: (90, 33)}
names = ["S0", "S1", "S2", "S3", "S4"]; subs = ["- / 0", '"1" / 0', '"10" / 0', '"101" / 0', '"1011" / 1']
for k in P: state(ax, P[k], names[k], subs[k], fill=VH if k == 4 else FILL, double=(k == 4))
reset_arrow(ax, P[0])
loop(ax, P[0], "0", ang=270); loop(ax, P[1], "1", ang=90)
trans(ax, P[0], P[1], "1"); trans(ax, P[1], P[2], "0"); trans(ax, P[2], P[3], "1")
trans(ax, P[3], P[4], "1", rad=0.15); trans(ax, P[2], P[0], "0", rad=0.45)
trans(ax, P[3], P[2], "0", rad=0.45)
trans(ax, P[4], P[1], "1", rad=0.25, loff=(0, 1.5)); trans(ax, P[4], P[2], "0", rad=0.12, loff=(2, -1))
ax.text(50, 40, "Moore '1011' detector (overlapping): state / z", ha="center", fontsize=10, weight="bold")
save(fig, "fsm_moore.png")

# Mealy 1011
fig, ax = new(10, 4.2)
P = {0: (16, 20), 1: (38, 20), 2: (60, 20), 3: (82, 20)}
for k in P: state(ax, P[k], f"S{k}", ['-', '"1"', '"10"', '"101"'][k])
reset_arrow(ax, P[0])
loop(ax, P[0], "0/0", ang=270); loop(ax, P[1], "1/0", ang=90)
trans(ax, P[0], P[1], "1/0"); trans(ax, P[1], P[2], "0/0"); trans(ax, P[2], P[3], "1/0")
trans(ax, P[2], P[0], "0/0", rad=0.45)
trans(ax, P[3], P[1], "1/1", rad=0.42, color=ORG, fs=9)
trans(ax, P[3], P[2], "0/0", rad=-0.45)
ax.text(50, 40, "Mealy '1011' detector (overlapping): x / z  (orange: z = 1)", ha="center", fontsize=10, weight="bold")
save(fig, "fsm_mealy.png")

# Traffic light
fig, ax = new(10, 5.0)
P = {0: (20, 36), 1: (50, 36), 2: (80, 36), 3: (80, 12), 4: (50, 12), 5: (20, 12)}
lab = ["NS_G", "NS_Y", "ALL_R1", "EW_G", "EW_Y", "ALL_R2"]
sub = ["NS G / EW R\n8 s", "NS Y / EW R\n2 s", "both R\n1 s", "NS R / EW G\n8 s", "NS R / EW Y\n2 s", "both R\n1 s"]
for k in P:
    st_fill = "#e3f6e3" if k in (0, 3) else ("#fff4d6" if k in (1, 4) else "#fde2e2")
    ax.add_patch(Circle(P[k], 6.2, fc=st_fill, ec=BLUE, lw=1.5))
    ax.text(P[k][0], P[k][1] + 2.2, f"{k}: {lab[k]}", ha="center", va="center", fontsize=8.5, weight="bold")
    ax.text(P[k][0], P[k][1] - 1.6, sub[k], ha="center", va="center", fontsize=7)
R_old = R; R = 6.2
for a, b in [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 0)]:
    trans(ax, P[a], P[b], "tick & last", fs=7.5)
R = R_old
ax.annotate("", xy=(13.8, 36), xytext=(6, 36), arrowprops=dict(arrowstyle="-|>", lw=1.2))
ax.text(5.5, 39, "rst_n = 0", ha="center", fontsize=7.5)
ax.text(50, 47, "Traffic-light controller tl_fsm (Moore, lamps from the state only)", ha="center", fontsize=10, weight="bold")
ax.text(50, 24.2, "in a green state: tick & req & t > T_SHORT  ->  load T_SHORT (state unchanged)",
        ha="center", fontsize=7.5, style="italic", color=ORG)
save(fig, "fsm_traffic.png")

# Recorder
fig, ax = new(10, 4.6)
P = {"REC": (22, 22), "WRITE": (55, 36), "PLAY": (80, 16)}
R_old = R; R = 6.0
for k, sub in [("REC", "LEDG0"), ("WRITE", "we = 1\n(1 clock)"), ("PLAY", "LEDG1")]:
    ax.add_patch(Circle(P[k], R, fc=VH if k == "WRITE" else FILL, ec=BLUE, lw=1.5))
    ax.text(P[k][0], P[k][1] + 1.6, k, ha="center", va="center", fontsize=9.5, weight="bold")
    ax.text(P[k][0], P[k][1] - 2.0, sub, ha="center", va="center", fontsize=7)
trans(ax, P["REC"], P["WRITE"], "!mode & store\n& len != 16", rad=-0.25, fs=7.5, loff=(-3, 2))
trans(ax, P["WRITE"], P["REC"], "addr+1, len+1", rad=-0.25, fs=7.5, loff=(5, -3))
trans(ax, P["REC"], P["PLAY"], "mode & len != 0  /  addr = 0", rad=0.2, fs=7.5)
trans(ax, P["PLAY"], P["REC"], "!mode  /  addr = len", rad=0.3, fs=7.5, loff=(6, 2))
loop(ax, P["PLAY"], "tick: addr+1 (wrap at len-1)", ang=60, fs=7.5)
loop(ax, P["REC"], "otherwise", ang=200, fs=7.5)
R = R_old
ax.annotate("", xy=(16, 22), xytext=(6, 22), arrowprops=dict(arrowstyle="-|>", lw=1.2))
ax.text(5, 25.5, "rst_n = 0\nor clear", ha="center", fontsize=7.5)
ax.text(50, 44, "Recorder controller (clear has priority: -> REC, addr = 0, len = 0)", ha="center", fontsize=10, weight="bold")
save(fig, "fsm_recorder.png")

# ------------------------------------------------------------------ block diagrams
def box(ax, x, y, w, h, text, fill=FILL, fs=8.5, bold=False):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3,rounding_size=1.0", fc=fill, ec=BLUE, lw=1.3))
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs, weight="bold" if bold else "normal")

def arrow(ax, pts, label=None, lpos=0, fs=7.5, off=(0, 1.2), color="black"):
    xs, ys = zip(*pts)
    ax.plot(xs, ys, color=color, lw=1.1)
    ax.annotate("", xy=pts[-1], xytext=pts[-2], arrowprops=dict(arrowstyle="-|>", color=color, lw=1.1))
    if label:
        (x0, y0), (x1, y1) = pts[lpos], pts[lpos + 1]
        ax.text((x0 + x1) / 2 + off[0], (y0 + y1) / 2 + off[1], label, ha="center", va="bottom", fontsize=fs, color=color)

def ff(ax, x, y, name):
    box(ax, x, y, 8, 9, name, fs=8.5, bold=True)
    ax.plot([x + 0.5, x + 2, x + 0.5], [y + 1, y + 2.5, y + 4], color=BLUE, lw=1)

# key_pulse
fig, ax = new(10, 3.0)
ax.set_aspect("auto")
ax.text(3, 17, "KEY[1]\n(async,\nactive low)", ha="center", va="center", fontsize=7.5)
ff(ax, 14, 12, "s1"); ff(ax, 32, 12, "s2"); ff(ax, 50, 12, "s3")
arrow(ax, [(8, 16.5), (14, 16.5)], "key_n")
arrow(ax, [(22, 16.5), (32, 16.5)]); arrow(ax, [(40, 16.5), (50, 16.5)])
ax.text(27, 25, "2-FF synchronizer", ha="center", fontsize=8, weight="bold", color=BLUE)
ax.text(54, 25, "previous value", ha="center", fontsize=8, weight="bold", color=BLUE)
box(ax, 70, 13, 10, 7, "AND", fill=VH)
arrow(ax, [(58, 16.5), (70, 18)], "s3", off=(0, 0.4))
arrow(ax, [(44, 16.5), (44, 6), (66, 6), (66, 14.5), (70, 14.5)])
ax.text(56, 4.5, "~s2", ha="center", fontsize=7.5)
arrow(ax, [(80, 16.5), (90, 16.5)]); ax.text(91, 16.5, "pulse\n(1 clock)", va="center", fontsize=7.5)
arrow(ax, [(44, 6), (44, 1.5), (88, 1.5)]); ax.text(89, 1.5, "pressed = ~s2", va="center", fontsize=7.5)
ax.text(27, 8.5, "CLOCK_50 to all flip-flops, reset value 1 (released)", fontsize=7, color="#555", ha="center")
save(fig, "blk_keypulse.png")

# traffic light controller + datapath
fig, ax = new(10, 4.2)
ax.set_aspect("auto")
box(ax, 8, 8, 30, 26, "tl_fsm\n(controller)\n6-state Moore FSM\nT_G, T_Y, T_R, T_SHORT", fs=8.5, bold=False)
box(ax, 62, 8, 26, 26, "tl_timer\n(datapath)\n4-bit down counter\nlast = (t == 1)", fs=8.5)
arrow(ax, [(38, 29), (62, 29)], "load, load_val[3:0]")
arrow(ax, [(38, 22), (62, 22)], "dec")
arrow(ax, [(62, 16), (38, 16)], "t[3:0]")
arrow(ax, [(62, 11), (38, 11)], "last")
arrow(ax, [(1, 30), (8, 30)], "tick"); arrow(ax, [(1, 22), (8, 22)], "ped")
ax.text(0.5, 26, "", fontsize=7)
arrow(ax, [(23, 8), (23, 2)]); ax.text(23, 0.5, "ns[2:0], ew[2:0] -> LEDs,  state -> HEX4,  req -> LEDG4", ha="center", fontsize=7.5)
arrow(ax, [(88, 20), (96, 20)]); ax.text(96.5, 20, "HEX0", va="center", fontsize=7.5)
ax.text(50, 39, "control signals (FSM -> timer)  /  status signals (timer -> FSM)", ha="center", fontsize=8, color=BLUE, weight="bold")
save(fig, "blk_traffic.png")

# scroller
fig, ax = new(10, 3.4)
ax.set_aspect("auto")
box(ax, 4, 10, 16, 12, "address\ncounter\n0 .. LEN-1", fs=8)
box(ax, 30, 10, 16, 12, "msg_rom\n32 x 7\nsync read", fill=VH, fs=8)
box(ax, 56, 10, 34, 12, "56-bit shift register\nHEX7 HEX6 ... HEX1 HEX0", fs=8)
arrow(ax, [(20, 16), (30, 16)], "addr[4:0]")
arrow(ax, [(46, 16), (56, 16)], "ch[6:0]")
arrow(ax, [(73, 22), (73, 28)]); ax.text(73, 29.5, "HEX7 .. HEX0 (shift left by 7 bits)", ha="center", fontsize=7.5)
arrow(ax, [(12, 2), (12, 10)]); arrow(ax, [(12, 2), (73, 2), (73, 10)])
ax.text(40, 3.2, "step = tick & ~SW[2]  (1, 2, 4 or 8 per second)", ha="center", fontsize=7.5)
arrow(ax, [(12, 22), (12, 28), (2, 28)]); ax.text(1.5, 30, "LEDR[4:0]", fontsize=7.5)
save(fig, "blk_scroller.png")

# recorder system
fig, ax = new(10, 4.0)
ax.set_aspect("auto")
box(ax, 6, 10, 30, 22, "recorder (controller)\nFSM REC / WRITE / PLAY\naddr register [3:0]\nlen register [4:0]", fs=8)
box(ax, 60, 12, 24, 18, "ram16x8\n16 x 8 single port\nsync write / sync read\n(M9K)", fill=VH, fs=8)
arrow(ax, [(36, 26), (60, 26)], "we"); arrow(ax, [(36, 18), (60, 18)], "addr[3:0]")
arrow(ax, [(72, 38), (72, 30)]); ax.text(72, 39, "din = SW[7:0]", ha="center", fontsize=7.5)
arrow(ax, [(84, 21), (95, 21)]); ax.text(95.5, 21, "q -> HEX1-0,\nLEDR (play)", va="center", fontsize=7.5)
for i, (s, y) in enumerate([("mode = SW17", 30), ("store (KEY1)", 24), ("clear (KEY0)", 18), ("tick (2/s)", 12)]):
    arrow(ax, [(-4 + 1, y), (6, y)]); ax.text(-3.5, y + 1.2, s, fontsize=7)
arrow(ax, [(21, 10), (21, 3)]); ax.text(21, 1.5, "len -> HEX7-6, addr -> HEX4, state -> LEDG", ha="center", fontsize=7.5)
save(fig, "blk_recorder.png")
print("diagrams written to", os.path.abspath(OUT))
