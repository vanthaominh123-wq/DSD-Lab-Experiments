"""Block diagrams for the Lab 4 report (matplotlib): E3 pc_inc, E5 fetch, E10 rtype_dp, and the
board connection of each experiment. Writes ../doc/*.png  -  Van Thao Minh, EEEEIU22097"""
import os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Polygon

BLUE, FILL, MEM, MUX, ALU = "#1f3a68", "#eaf0fa", "#fff4d6", "#e8f5e9", "#fde8e8"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "doc")
os.makedirs(OUT, exist_ok=True)

def new(w, h):
    fig, ax = plt.subplots(figsize=(w, h)); ax.set_xlim(0, w * 10); ax.set_ylim(0, h * 10)
    ax.set_aspect("equal"); ax.axis("off"); return fig, ax
def save(fig, name):
    fig.tight_layout(); fig.savefig(os.path.join(OUT, name), dpi=170); plt.close(fig)
def box(ax, x, y, w, h, text, fill=FILL, fs=8.5, bold=True):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.3", fc=fill, ec=BLUE, lw=1.4))
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs, weight="bold" if bold else "normal")
def port(ax, x, y, t, ha="left", fs=7):
    ax.text(x, y, t, ha=ha, va="center", fontsize=fs, color="#333")
def wire(ax, pts, label=None, at=0, off=(0, 1.3), fs=7.5, color="black", arrow=True):
    xs, ys = zip(*pts)
    ax.plot(xs[:-1] + (xs[-1],), ys, color=color, lw=1.2)
    if arrow:
        ax.annotate("", xy=pts[-1], xytext=pts[-2], arrowprops=dict(arrowstyle="-|>", lw=1.2, color=color))
    if label:
        (x0, y0), (x1, y1) = pts[at], pts[at + 1]
        ax.text((x0 + x1) / 2 + off[0], (y0 + y1) / 2 + off[1], label, ha="center", va="bottom", fontsize=fs, color=color)
def mux(ax, x, y, h=14, w=5, labels=("0", "1"), name="mux"):
    ax.add_patch(Polygon([(x, y), (x + w, y + 2.5), (x + w, y + h - 2.5), (x, y + h)], closed=True, fc=MUX, ec=BLUE, lw=1.4))
    ax.text(x + 1.2, y + h * .75, labels[0], fontsize=7, va="center"); ax.text(x + 1.2, y + h * .25, labels[1], fontsize=7, va="center")
    ax.text(x + w / 2, y + h + 1.5, name, ha="center", fontsize=7, style="italic")
def alu(ax, x, y, w=12, h=22):
    ax.add_patch(Polygon([(x, y), (x + w, y + h * .3), (x + w, y + h * .7), (x, y + h), (x, y + h * .58),
                          (x + w * .3, y + h / 2), (x, y + h * .42)], closed=True, fc=ALU, ec=BLUE, lw=1.4))
    ax.text(x + w * .62, y + h / 2, "ALU", ha="center", va="center", fontsize=9, weight="bold")

# ---------------- E3: pc_inc
fig, ax = new(9, 3.6)
box(ax, 22, 10, 14, 16, "flopenr\n#(32)\npcreg", fs=8.5)
port(ax, 22.6, 22, "d"); port(ax, 35.4, 18, "q", "right"); port(ax, 22.6, 13, "en")
box(ax, 50, 12, 12, 12, "adder\npcadd1", MEM)
port(ax, 50.6, 21, "a"); port(ax, 50.6, 15, "b"); port(ax, 61.4, 18, "y", "right")
ax.plot([36, 43], [18, 18], color="k", lw=1.2); wire(ax, [(43, 18), (43, 21), (50, 21)])
wire(ax, [(43, 18), (43, 4), (82, 4)], "pc[31:0]", 1, (0, 1.0))
ax.text(44, 15, "32'd4", fontsize=7.5); wire(ax, [(44.5, 14.5), (50, 15)], arrow=True)
wire(ax, [(62, 18), (70, 18), (70, 32), (16, 32), (16, 22), (22, 22)], "pcplus4[31:0]", 2, (0, 1.0))
wire(ax, [(70, 18), (82, 18)])
ax.text(83, 18, "pcplus4", fontsize=8, va="center"); ax.text(83, 4, "pc", fontsize=8, va="center")
wire(ax, [(4, 13), (22, 13)], "en", 0, (0, .6)); wire(ax, [(4, 8), (24, 8), (24, 10)], "reset", 0, (-6, .6))
wire(ax, [(4, 18), (22, 18)], "clk", 0, (0, .6))
ax.text(45, 1, "pc_inc: loop through a register = counter (+4 per enabled clock)", ha="center", fontsize=8, style="italic", color=BLUE)
save(fig, "blk_e3_pc_inc.png")

# ---------------- E5: fetch
fig, ax = new(10, 3.6)
box(ax, 6, 8, 30, 22, "", fill="#f7f9fc"); ax.text(21, 27.6, "pc_inc  pcu  (Experiment 3)", ha="center", fontsize=8, weight="bold")
box(ax, 9, 11, 9, 11, "flopenr\npcreg", fs=7.5); box(ax, 24, 12, 9, 9, "adder\n+4", MEM, fs=7.5)
wire(ax, [(18, 16.5), (24, 16.5)]); wire(ax, [(33, 16.5), (34.5, 16.5), (34.5, 25), (7.5, 25), (7.5, 19), (9, 19)], arrow=True)
ax.text(28, 25.6, "pcplus4", fontsize=6.5, ha="center")
wire(ax, [(20.5, 16.5), (20.5, 5), (46, 5), (46, 18), (52, 18)], "pc[31:0]", 1, (0, .6))
ax.text(47, 19.2, "pc[7:2]", fontsize=7.5)
box(ax, 52, 10, 18, 18, "imem\n64 x 32\n(lab4_prog.dat)", MEM, fs=8)
port(ax, 52.6, 18, "a"); port(ax, 69.4, 18, "rd", "right")
wire(ax, [(70, 18), (90, 18)], "instr[31:0]", 0, (0, .6))
wire(ax, [(46, 5), (90, 5)]); ax.text(91, 5, "pc", fontsize=8, va="center"); ax.text(91, 18, "instr", fontsize=8, va="center")
ax.text(50, 33, "fetch: every enabled clock the PC adds 4 and the next instruction word appears at instr", ha="center", fontsize=8, style="italic", color=BLUE)
save(fig, "blk_e5_fetch.png")

# ---------------- E10: rtype_dp
fig, ax = new(10, 4.4)
box(ax, 26, 8, 22, 30, "", fill=MEM); ax.text(37, 34.5, "regfile  rf", ha="center", fontsize=9, weight="bold")
for y, t in ((30, "ra1"), (25, "ra2"), (20, "wa3"), (15, "wd3"), (10, "ra3")): port(ax, 26.6, y, t)
for y, t in ((28, "rd1"), (20, "rd2"), (10, "rd3")): port(ax, 47.4, y, t, "right")
port(ax, 30, 9.5, "we3", "center", 6.5)
wire(ax, [(4, 30), (26, 30)], "rs", 0, (-8, .4)); wire(ax, [(4, 25), (26, 25)], "rt", 0, (-8, .4))
wire(ax, [(4, 20), (26, 20)], "rd", 0, (-8, .4)); wire(ax, [(14, 20), (14, 10), (26, 10)])
wire(ax, [(30, 1), (30, 8)]); ax.text(30, -0.5, "we", ha="center", fontsize=7.5)
alu(ax, 58, 14)
wire(ax, [(48, 28), (58, 28)], "srca", 0, (0, .4)); wire(ax, [(48, 20), (58, 20)], "srcb", 0, (0, .4))
ax.text(64, 39, "alucontrol[2:0]", ha="center", fontsize=7.5); wire(ax, [(64, 38.5), (64, 33)])
wire(ax, [(70, 25), (80, 25)], "aluout", 0, (0, .4))
mux(ax, 80, 18, name="wdmux"); wire(ax, [(76, 25), (76, 28.5), (80, 28.5)], arrow=True)
ax.text(76.5, 13.2, "imm", fontsize=7.5, ha="center"); wire(ax, [(76.5, 15), (78, 15), (78, 21.5), (80, 21.5)], arrow=True)
ax.text(82.5, 16, "load", fontsize=7, ha="center"); 
wire(ax, [(85, 25), (90, 25), (90, 43), (18, 43), (18, 15), (26, 15)], "wd", 1, (0, .5))
wire(ax, [(70, 21), (73, 21), (73, 5), (95, 5)], arrow=True); ax.text(96, 5, "zero", fontsize=7.5, va="center")
wire(ax, [(48, 10), (95, 10)], "rdval = R[rd]", 0, (0, .4)); 
ax.text(50, 47, "rtype_dp: R[rd] <= R[rs] op R[rt]  (load = 1: R[rd] <= imm)", ha="center", fontsize=8, style="italic", color=BLUE)
ax.set_ylim(-1, 49)
save(fig, "blk_e10_rtype_dp.png")
print("ok")

# ---------------- one bit of flopenr: 2:1 mux + D flip-flop with asynchronous reset
fig, ax = new(7, 2.8)
mux(ax, 20, 8, h=14, name="2:1 mux")
ax.text(18, 18.5, "q", ha="right", fontsize=8); ax.text(18, 11.5, "d", ha="right", fontsize=8)
wire(ax, [(8, 11.5), (20, 11.5)]); ax.text(6, 11.5, "d[i]", ha="right", va="center", fontsize=8)
ax.text(22.5, 4.5, "en", ha="center", fontsize=8); wire(ax, [(22.5, 6), (22.5, 9.2)])
box(ax, 34, 7, 12, 16, "D    Q\n\n>clk\nCLR", fs=7.5, bold=False)
wire(ax, [(25, 15), (34, 15)], "d_in", 0, (0, .4))
wire(ax, [(46.5, 15), (60, 15)]); ax.text(61, 15, "q[i]", va="center", fontsize=8)
wire(ax, [(53, 15), (53, 26), (14, 26), (14, 18.5), (20, 18.5)])
wire(ax, [(28, 3), (40, 3), (40, 6.6)]); ax.text(27, 3, "reset", ha="right", va="center", fontsize=8)
ax.text(35, 1, "en = 1: d_in = d (load)    en = 0: d_in = q (hold)", ha="center", fontsize=7.5, style="italic", color=BLUE)
save(fig, "gate_flopenr_bit.png")

# ---------------- one bit of mux2 at gate level: y = s'd0 + s d1
fig, ax = new(6.5, 2.6)
def gate(x, y, t):
    box(ax, x, y, 8, 6, t, fill="#ffffff", fs=7.5, bold=False)
gate(26, 15, "AND"); gate(26, 4, "AND"); gate(12, 15, "NOT"); gate(42, 9.5, "OR")
wire(ax, [(4, 24), (23, 24), (23, 20), (26, 20)], "d0", 0, (-4, .3)); wire(ax, [(4, 6), (26, 6)], "d1", 0, (-4, .3))
wire(ax, [(4, 13), (8, 13), (8, 17), (12, 17)]); ax.text(3, 13, "s", ha="right", va="center", fontsize=8)
wire(ax, [(20, 17), (26, 17)]); wire(ax, [(8, 13), (8, 8.5), (26, 8.5)])
wire(ax, [(34, 18), (38, 18), (38, 14), (42, 14)]); wire(ax, [(34, 7), (38, 7), (38, 11), (42, 11)])
wire(ax, [(50, 12.5), (60, 12.5)], "y", 0, (0, .3))
ax.text(32, 1, "y = s'.d0 + s.d1   (one 3-input LUT = 1 LE per bit on the Cyclone IV)", ha="center", fontsize=7.5, style="italic", color=BLUE)
save(fig, "gate_mux2_bit.png")
print("ok2")
