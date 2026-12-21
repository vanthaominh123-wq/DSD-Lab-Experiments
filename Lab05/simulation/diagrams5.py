"""Block diagrams for the Lab 5 report (Van Thao Minh, EEEEIU22097).
usage: python diagrams5.py <lab5 folder>   -> doc/dp_*.png, doc/hierarchy.png, doc/exp6_changes.png
The single-cycle datapath of Figure 3 with the wire / instance names of datapath.v; for each step the
path used by one instruction is drawn in colour, everything else in grey."""
import sys, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, Polygon, FancyBboxPatch, Ellipse

ACT, OFF, TXT = "#c0392b", "#b8b8b8", "#222222"

# ---------------------------------------------------------------- blocks: name -> (kind, x, y, w, h, label)
B = {
    "pcmux":   ("mux", 0.3, 4.5, 0.5, 1.4, "pcmux"),
    "pcreg":   ("reg", 1.3, 4.7, 0.8, 1.0, "PC\n(pcreg)"),
    "imem":    ("box", 2.7, 4.0, 1.6, 2.4, "Instruction\nMemory\n(imem)"),
    "pcadd1":  ("add", 3.0, 7.6, 0.9, 0.9, "+\npcadd1"),
    "rf":      ("box", 6.2, 3.8, 2.0, 2.8, "Register\nFile\n(rf)"),
    "wrmux":   ("mux", 5.3, 2.2, 0.4, 1.0, "wrmux"),
    "se":      ("box", 6.4, 1.2, 1.4, 0.6, "Sign Extend (se)"),
    "srcbmux": ("mux", 9.0, 3.6, 0.45, 1.3, "srcbmux"),
    "alu":     ("alu", 10.2, 3.8, 1.2, 2.0, "ALU"),
    "dmem":    ("box", 12.4, 3.4, 1.8, 2.6, "Data\nMemory\n(dmem,\nin top)"),
    "resmux":  ("mux", 14.8, 3.7, 0.45, 1.3, "resmux"),
    "immsh":   ("box", 8.6, 7.0, 0.8, 0.6, "<<2\nimmsh"),
    "pcadd2":  ("add", 10.4, 7.6, 0.9, 0.9, "+\npcadd2"),
    "pcbrmux": ("mux", 12.4, 7.6, 0.45, 1.3, "pcbrmux"),
    "and":     ("and", 12.15, 6.85, 0.45, 0.5, ""),
}
# ---------------------------------------------------------------- wires: name -> (points, label, label position)
W = {
    "pcnext":     ([(0.8, 5.2), (1.3, 5.2)], "PCNext", (0.95, 5.35)),
    "pc":         ([(2.1, 5.2), (2.7, 5.2)], "PC", (2.25, 5.35)),
    "pc_add":     ([(2.4, 5.2), (2.4, 7.8), (3.0, 7.8)], "", None),
    "four":       ([(2.6, 8.3), (3.0, 8.3)], "4", (2.5, 8.3)),
    "pcplus4":    ([(3.9, 8.05), (9.8, 8.05)], "PCPlus4", (5.6, 8.2)),
    "pcplus4_a":  ([(9.8, 8.05), (9.8, 8.3), (10.4, 8.3)], "", None),
    "pcplus4_m":  ([(9.8, 8.05), (9.8, 8.65), (12.4, 8.65)], "", None),
    "pcbranch":   ([(11.3, 8.05), (11.8, 8.05), (11.8, 7.9), (12.4, 7.9)], "PCBranch", (11.55, 7.65)),
    "pcnextbr":   ([(12.85, 8.25), (13.3, 8.25), (13.3, 9.6), (0.05, 9.6), (0.05, 5.55), (0.3, 5.55)], "PCNextBr", (6.5, 9.75)),
    "jta":        ([(4.9, 0.4), (-0.25, 0.4), (-0.25, 4.85), (0.3, 4.85)], "{PCPlus4[31:28], instr[25:0], 00}", (2.2, 0.22)),
    "instr":      ([(4.3, 5.2), (4.9, 5.2)], "Instr", (4.45, 5.35)),
    "bus":        ([(4.9, 0.4), (4.9, 10.5)], "", None),
    "ctl":        ([(4.9, 10.5), (5.6, 10.5)], "op, funct", (5.0, 10.65)),
    "rs":         ([(4.9, 6.2), (6.2, 6.2)], "25:21", (5.3, 6.35)),
    "rt":         ([(4.9, 5.6), (6.2, 5.6)], "20:16", (5.3, 5.75)),
    "rt_wr":      ([(5.1, 5.6), (5.1, 3.0), (5.3, 3.0)], "", None),
    "rd":         ([(4.9, 2.4), (5.3, 2.4)], "15:11", (4.95, 2.2)),
    "writereg":   ([(5.7, 2.7), (5.85, 2.7), (5.85, 4.6), (6.2, 4.6)], "WriteReg", (5.1, 3.6)),
    "imm":        ([(4.9, 1.5), (6.4, 1.5)], "15:0", (5.3, 1.65)),
    "signimm":    ([(7.8, 1.5), (8.4, 1.5)], "SignImm", (7.85, 1.3)),
    "signimm_b":  ([(8.4, 1.5), (8.75, 1.5), (8.75, 4.0), (9.0, 4.0)], "", None),
    "signimm_sh": ([(8.4, 1.5), (8.4, 7.3), (8.6, 7.3)], "", None),
    "signimmsh":  ([(9.4, 7.3), (10.0, 7.3), (10.0, 7.8), (10.4, 7.8)], "", None),
    "srca":       ([(8.2, 5.9), (9.7, 5.9), (9.7, 5.4), (10.2, 5.4)], "SrcA", (8.6, 6.05)),
    "writedata":  ([(8.2, 4.6), (9.0, 4.6)], "WriteData", (8.25, 4.75)),
    "writedata_m": ([(8.55, 4.6), (8.55, 2.8), (12.0, 2.8), (12.0, 3.9), (12.4, 3.9)], "", None),
    "srcb":       ([(9.45, 4.25), (10.2, 4.25)], "SrcB", (9.55, 4.05)),
    "aluout":     ([(11.4, 4.8), (12.4, 4.8)], "ALUResult", (11.45, 4.95)),
    "aluout_r":   ([(12.1, 4.8), (12.1, 6.3), (14.5, 6.3), (14.5, 4.7), (14.8, 4.7)], "", None),
    "zero":       ([(11.4, 5.5), (11.9, 5.5), (11.9, 7.0), (12.15, 7.0)], "Zero", (11.45, 5.65)),
    "branch":     ([(11.75, 7.2), (12.15, 7.2)], "Branch", (11.0, 7.25)),
    "pcsrc":      ([(12.6, 7.1), (12.62, 7.1), (12.62, 7.65)], "PCSrc", (12.7, 7.2)),
    "readdata":   ([(14.2, 4.1), (14.8, 4.1)], "ReadData", (14.2, 3.85)),
    "result":     ([(15.25, 4.35), (15.6, 4.35), (15.6, 0.9), (6.05, 0.9), (6.05, 4.1), (6.2, 4.1)], "Result", (13.0, 0.72)),
}
FETCH = {"pcmux", "pcreg", "imem", "pcadd1", "pcnext", "pc", "pc_add", "four", "pcplus4", "instr", "bus", "ctl"}
SEQ = {"pcplus4_m", "pcbrmux", "pcnextbr"}                                       # next PC = PC + 4
STEPS = {
    "A_fetch": ("Step A - instruction fetch: PC, PC + 4, instruction memory", FETCH | SEQ,
                "every clock: PC <- PC + 4, the instruction at PC appears at RD"),
    "B_add": ("Step B - add $5, $5, $4  (R-type)", FETCH | SEQ | {"rf", "rs", "rt", "rd", "wrmux", "writereg", "srca", "writedata",
              "srcbmux", "srcb", "alu", "aluout", "aluout_r", "resmux", "result"},
              "RegWrite=1 RegDst=1 ALUSrc=0 Branch=0 MemWrite=0 MemtoReg=0 Jump=0 ALUControl=010"),
    "B_addi": ("Step B - addi $7, $3, -9  (sign-extended immediate)", FETCH | SEQ | {"rf", "rs", "rt", "rt_wr", "wrmux", "writereg",
               "srca", "imm", "se", "signimm", "signimm_b", "srcbmux", "srcb", "alu", "aluout", "aluout_r", "resmux", "result"},
               "RegWrite=1 RegDst=0 ALUSrc=1 Branch=0 MemWrite=0 MemtoReg=0 Jump=0 ALUControl=010"),
    "C_lw": ("Step C - lw $2, 80($0)", FETCH | SEQ | {"rf", "rs", "rt", "rt_wr", "wrmux", "writereg", "srca", "imm", "se", "signimm",
             "signimm_b", "srcbmux", "srcb", "alu", "aluout", "dmem", "readdata", "resmux", "result"},
             "RegWrite=1 RegDst=0 ALUSrc=1 Branch=0 MemWrite=0 MemtoReg=1 Jump=0 ALUControl=010"),
    "C_sw": ("Step C - sw $7, 68($3)", FETCH | SEQ | {"rf", "rs", "rt", "srca", "imm", "se", "signimm", "signimm_b", "srcbmux",
             "srcb", "alu", "aluout", "dmem", "writedata", "writedata_m"},
             "RegWrite=0 RegDst=X ALUSrc=1 Branch=0 MemWrite=1 MemtoReg=X Jump=0 ALUControl=010"),
    "D_beq": ("Step D - beq $4, $0, around  (taken)", FETCH | {"rf", "rs", "rt", "srca", "writedata", "srcbmux", "srcb", "alu",
              "zero", "and", "branch", "pcsrc", "imm", "se", "signimm", "signimm_sh", "immsh", "signimmsh", "pcplus4_a", "pcadd2",
              "pcbranch", "pcbrmux", "pcnextbr"},
              "RegWrite=0 ALUSrc=0 Branch=1 Zero=1 -> PCSrc=1, MemWrite=0 Jump=0 ALUControl=110"),
    "D_j": ("Step D - j end", FETCH - {"pcadd1", "pc_add", "four"} | {"pcadd1", "pc_add", "four", "jta"},
            "RegWrite=0 MemWrite=0 Branch=0 Jump=1: PCNext = {PCPlus4[31:28], addr, 00}"),
}

def mux(ax, x, y, w, h, c):
    ax.add_patch(Polygon([(x, y), (x + w, y + .18 * h), (x + w, y + .82 * h), (x, y + h)], closed=True, fc="white", ec=c, lw=1.6))
def draw(name, title, active, note, out):
    fig, ax = plt.subplots(figsize=(15, 9.6))
    for k, (pts, lab, lp) in W.items():
        on = k in active
        xs, ys = zip(*pts)
        ax.plot(xs, ys, color=ACT if on else OFF, lw=2.4 if on else 1.0, zorder=3 if on else 1, solid_capstyle="round")
        if lab and lp: ax.text(*lp, lab, fontsize=7.5, color=ACT if on else "#888", zorder=4)
    for k, (kind, x, y, w, h, lab) in B.items():
        on = k in active
        c = ACT if on else "#888"
        if kind == "mux":
            mux(ax, x, y, w, h, c); ax.text(x + w / 2, y - .18, lab, ha="center", fontsize=6.5, color=c)
            ax.text(x + .05, y + h * .78, "0", fontsize=6, color=c); ax.text(x + .05, y + h * .12, "1", fontsize=6, color=c)
        elif kind == "add":
            ax.add_patch(Polygon([(x, y), (x + w, y + .25 * h), (x + w, y + .75 * h), (x, y + h), (x, y + .6 * h), (x + .2 * w, y + .5 * h),
                                  (x, y + .4 * h)], closed=True, fc="white", ec=c, lw=1.6))
            ax.text(x + w * .55, y + h / 2, lab, ha="center", va="center", fontsize=7, color=c)
        elif kind == "alu":
            ax.add_patch(Polygon([(x, y), (x + w, y + .3 * h), (x + w, y + .7 * h), (x, y + h), (x, y + .6 * h), (x + .25 * w, y + .5 * h),
                                  (x, y + .4 * h)], closed=True, fc="white", ec=c, lw=1.8))
            ax.text(x + w * .6, y + h / 2, lab, ha="center", va="center", fontsize=10, color=c, weight="bold")
        elif kind == "and":
            ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0,rounding_size=0.22", fc="white", ec=c, lw=1.5))
            ax.text(x + w / 2, y + h / 2, "&", ha="center", va="center", fontsize=8, color=c)
        else:
            ax.add_patch(Rectangle((x, y), w, h, fc="#fdf2f0" if on else "white", ec=c, lw=1.8 if on else 1.2))
            ax.text(x + w / 2, y + h / 2, lab, ha="center", va="center", fontsize=8.5, color=c)
            if kind == "reg": ax.add_patch(Polygon([(x + w * .3, y), (x + w / 2, y + .2), (x + w * .7, y)], fc="none", ec=c, lw=1))
    for (px, py, t) in [(6.2, 6.2, "A1"), (6.2, 5.6, "A2"), (6.2, 4.6, "A3"), (6.2, 4.1, "WD3"), (8.2, 5.9, "RD1"), (8.2, 4.6, "RD2"),
                        (12.4, 4.8, "A"), (12.4, 3.9, "WD"), (14.2, 4.1, "RD"), (2.7, 5.2, "A"), (4.3, 5.2, "RD")]:
        ax.text(px + (.06 if px in (6.2, 12.4, 2.7) else -.06), py, t, fontsize=6.5, va="center",
                ha="left" if px in (6.2, 12.4, 2.7) else "right", color="#555")
    on = "ctl" in active
    ax.add_patch(Ellipse((6.9, 10.5), 2.6, 1.0, fc="#eef3fb", ec="#1f5fa8", lw=1.5))
    ax.text(6.9, 10.5, "Control Unit\n(controller: maindec + aludec)", ha="center", va="center", fontsize=8, color="#1f5fa8")
    ax.text(8.4, 10.5, "RegWrite, RegDst, ALUSrc, Branch,\nMemWrite, MemtoReg, Jump, ALUControl[2:0]", fontsize=7.5,
            va="center", color="#1f5fa8")
    ax.text(0.0, -0.45, note, fontsize=9.5, color=ACT if name != "full" else TXT, weight="bold")
    ax.set_xlim(-0.6, 16.0); ax.set_ylim(-0.7, 11.2); ax.axis("off")
    ax.set_title(title.replace("$", r"\$") + "   (Van Thao Minh, EEEEIU22097)", fontsize=11)
    fig.tight_layout(); fig.savefig(out, dpi=120); plt.close(fig)

def hierarchy(out):
    fig, ax = plt.subplots(figsize=(11, 4.6)); ax.axis("off")
    def box(x, y, t, c="#1f5fa8", w=1.9):
        ax.add_patch(FancyBboxPatch((x - w / 2, y - .28), w, .56, boxstyle="round,pad=0.02", fc="white", ec=c, lw=1.4))
        ax.text(x, y, t, ha="center", va="center", fontsize=8.2, color=c)
    def line(a, b): ax.plot([a[0], b[0]], [a[1] - .28, b[1] + .28], color="#888", lw=1)
    box(5.5, 4.0, "lab8_top (board)  /  top (simulation)", "#127a3a", 3.6)
    kids = [(1.2, "mips  (cpu)"), (3.6, "imem im0, im1"), (5.6, "dmem dm"), (7.6, "key_pulse, tick_gen"), (9.7, "hex7seg x 8")]
    for x, t in kids: box(x, 2.9, t, "#127a3a" if x > 1.2 else "#1f5fa8"); line((5.5, 4.0), (x, 2.9))
    box(0.4, 1.8, "controller c", w=1.5); box(2.4, 1.8, "datapath dp", w=1.5); line((1.2, 2.9), (0.4, 1.8)); line((1.2, 2.9), (2.4, 1.8))
    box(-0.2, 0.7, "maindec md", w=1.3); box(1.1, 0.7, "aludec ad", w=1.2); line((0.4, 1.8), (-0.2, 0.7)); line((0.4, 1.8), (1.1, 0.7))
    ax.text(2.4, 0.95, "flopenr pcreg, adder pcadd1/pcadd2,\nregfile rf, mux2 wrmux/srcbmux/resmux/\npcbrmux/pcmux, signext se, sl2 immsh,\nalu alu",
            fontsize=7.4, va="top", ha="left", color="#1f5fa8"); ax.plot([2.4, 2.4], [1.52, 1.0], color="#888", lw=1)
    ax.set_xlim(-1.0, 10.8); ax.set_ylim(-0.2, 4.5)
    ax.set_title("Module hierarchy of the Lab 5 processor (instance names as in the code)   (Van Thao Minh, EEEEIU22097)", fontsize=10)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

def exp6(out):
    fig, ax = plt.subplots(figsize=(11, 3.6)); ax.axis("off")
    ACC = "#c0392b"
    ax.add_patch(Rectangle((1.0, 1.0), 2.2, 1.0, fc="#fdf2f0", ec=ACC, lw=1.6)); ax.text(2.1, 1.5, "immext se\n{16{a[15] & ~zeroext}, a}", ha="center", va="center", fontsize=8.5, color=ACC)
    ax.annotate("", (1.0, 1.5), (0.0, 1.5), arrowprops=dict(arrowstyle="->")); ax.text(0.0, 1.62, "instr[15:0]", fontsize=8)
    ax.annotate("", (2.1, 2.0), (2.1, 2.7), arrowprops=dict(arrowstyle="->", color=ACC)); ax.text(2.2, 2.45, "ZeroExt (ori)", fontsize=8, color=ACC)
    ax.annotate("", (4.4, 1.5), (3.2, 1.5), arrowprops=dict(arrowstyle="->")); ax.text(3.3, 1.62, "SignImm", fontsize=8)
    ax.text(4.5, 1.5, "-> srcbmux and immsh\n(unchanged)", fontsize=8, va="center")
    gx = 6.8
    ax.add_patch(FancyBboxPatch((gx, 2.1), .5, .45, boxstyle="round,pad=0,rounding_size=.2", fc="white", ec="#333")); ax.text(gx + .25, 2.32, "&", ha="center", va="center")
    ax.add_patch(FancyBboxPatch((gx, 1.1), .5, .45, boxstyle="round,pad=0,rounding_size=.2", fc="#fdf2f0", ec=ACC)); ax.text(gx + .25, 1.32, "&", ha="center", va="center", color=ACC)
    ax.add_patch(FancyBboxPatch((gx + 1.1, 1.55), .55, .55, boxstyle="round,pad=0,rounding_size=.25", fc="#fdf2f0", ec=ACC)); ax.text(gx + 1.37, 1.82, ">=1", ha="center", va="center", fontsize=8, color=ACC)
    for (t, y, c) in [("Branch", 2.42, "#333"), ("Zero", 2.2, "#333"), ("Bne", 1.42, ACC), ("~Zero", 1.2, ACC)]:
        ax.plot([gx - .6, gx], [y, y], color=c, lw=1); ax.text(gx - 1.25, y, t, fontsize=8, va="center", color=c)
    ax.plot([gx + .5, gx + .8, gx + .8, gx + 1.1], [2.32, 2.32, 1.95, 1.95], color="#333", lw=1)
    ax.plot([gx + .5, gx + .8, gx + .8, gx + 1.1], [1.32, 1.32, 1.7, 1.7], color=ACC, lw=1)
    ax.annotate("", (gx + 2.5, 1.82), (gx + 1.65, 1.82), arrowprops=dict(arrowstyle="->", color=ACC)); ax.text(gx + 2.55, 1.82, "PCSrc -> pcbrmux", fontsize=8, va="center", color=ACC)
    ax.text(0.0, 0.45, "maindec: new outputs Bne and ZeroExt, new rows bne (000101) and ori (001101, ALUOp = 11);  aludec: ALUOp 11 -> ALUControl 001 (OR);"
            "  mips: wire zeroext controller -> datapath", fontsize=8, color=ACC)
    ax.set_xlim(-0.3, 11.2); ax.set_ylim(0.2, 3.0)
    ax.set_title("Experiment 6 - what changes for bne and ori (new parts in red)   (Van Thao Minh, EEEEIU22097)", fontsize=10)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)

if __name__ == "__main__":
    D = os.path.join(sys.argv[1], "doc"); os.makedirs(D, exist_ok=True)
    draw("full", "The single-cycle MIPS datapath (names as in datapath.v)", set(W) | set(B), "all wires and instances", os.path.join(D, "dp_full.png"))
    for k, (t, a, n) in STEPS.items(): draw(k, t, a, n, os.path.join(D, f"dp_{k}.png"))
    hierarchy(os.path.join(D, "hierarchy.png")); exp6(os.path.join(D, "exp6_changes.png"))
    print("ok")
