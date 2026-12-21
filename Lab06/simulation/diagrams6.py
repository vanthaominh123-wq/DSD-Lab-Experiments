"""Diagrams for the Lab 6 report (Van Thao Minh, EEEEIU22097).
usage: python diagrams6.py <lab6 folder> -> doc/fsm.png, doc/datapath_stages.png, doc/hierarchy.png"""
import sys, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Circle, FancyArrowPatch, Polygon

SIGN = "   (Van Thao Minh, EEEEIU22097)"

def fsm(out):
    fig, ax = plt.subplots(figsize=(12.5, 7.6))
    S = {0: (6.0, 9.0, "S0 Fetch\nIorD=0 ALUSrcA=0\nALUSrcB=01 ALUOp=00\nPCSrc=00\nIRWrite PCWrite"),
         1: (6.0, 6.9, "S1 Decode\nALUSrcA=0\nALUSrcB=11 ALUOp=00"),
         2: (1.2, 4.6, "S2 MemAdr\nALUSrcA=1\nALUSrcB=10 ALUOp=00"),
         3: (0.3, 2.4, "S3 MemRead\nIorD=1"),
         4: (0.3, 0.4, "S4 Mem WB\nRegDst=0 MemtoReg=1\nRegWrite"),
         5: (2.45, 2.4, "S5 MemWrite\nIorD=1\nMemWrite"),
         6: (4.4, 4.6, "S6 Execute\nALUSrcA=1\nALUSrcB=00 ALUOp=10"),
         7: (4.4, 2.4, "S7 ALU WB\nRegDst=1 MemtoReg=0\nRegWrite"),
         8: (6.6, 4.6, "S8 Branch\nALUSrcA=1 ALUSrcB=00\nALUOp=01 PCSrc=01\nBranch"),
         9: (8.6, 4.6, "S9 ADDI Ex\nALUSrcA=1\nALUSrcB=10 ALUOp=00"),
         10: (8.6, 2.4, "S10 ADDI WB\nRegDst=0 MemtoReg=0\nRegWrite"),
         11: (10.6, 4.6, "S11 Jump\nPCSrc=10\nPCWrite"),
         12: (12.6, 4.6, "S12 ORI Ex  (NEW)\nALUSrcA=1\nALUSrcB=100 ALUOp=11"),
         13: (12.6, 2.4, "S13 ORI WB  (NEW)\nRegDst=0 MemtoReg=0\nRegWrite")}
    w, h = 1.85, 1.15
    for k, (x, y, t) in S.items():
        new = k >= 12
        ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h, boxstyle="round,pad=0.04,rounding_size=0.25",
                                    fc="#fde3e1" if new else "#e8f0fb", ec="#c0392b" if new else "#1f5fa8", lw=1.6 if new else 1.1))
        ax.text(x, y, t, ha="center", va="center", fontsize=6.6, color="#222")
    def arr(a, b, lab="", col="#444", rad=0.0, dx=0, dy=0):
        (x1, y1, _), (x2, y2, _) = S[a], S[b]
        p = FancyArrowPatch((x1, y1 - h / 2 if y2 < y1 else y1), (x2, y2 + h / 2 if y2 < y1 else y2),
                            arrowstyle="-|>", mutation_scale=11, color=col, lw=1.1, connectionstyle=f"arc3,rad={rad}")
        ax.add_patch(p)
        if lab: ax.text((x1 + x2) / 2 + dx, (y1 + y2) / 2 + dy, lab, fontsize=6.8, color=col, ha="center",
                        bbox=dict(fc="white", ec="none", pad=0.5))
    arr(0, 1)
    for b, lab in ((2, "op = lw or sw"), (6, "R-type"), (8, "beq"), (9, "addi"), (11, "j")):
        arr(1, b, lab)
    arr(1, 12, "op = ori", "#c0392b")
    arr(2, 3, "lw", dx=-0.25); arr(2, 5, "sw", dx=0.25); arr(3, 4); arr(6, 7); arr(9, 10); arr(12, 13, col="#c0392b")
    ax.text(6.0, -0.75, "S4, S5, S7, S8, S10, S11 and S13 all return to S0 (arrows to S0 left out for readability).\n"
            "Lab 9 maindec.v implements S0-S11; ext_ori/maindec.v (Lab 12) adds S12 and S13 in red.", ha="center", fontsize=7.8)
    ax.set_xlim(-0.8, 13.8); ax.set_ylim(-1.2, 9.8); ax.axis("off")
    ax.set_title("Multicycle MIPS main controller FSM (Moore) with the Lab 12 extension ori" + SIGN, fontsize=10)
    fig.tight_layout(); fig.savefig(out, dpi=140); plt.close(fig)

def stages(out):
    fig, ax = plt.subplots(figsize=(13, 6.6))
    col = {6: "#e67e22", 7: "#2e86c1", "8a": "#27ae60", "8b": "#8e44ad", 12: "#c0392b"}
    B = [("pcmux", 0.2, 3.2, 0.55, 1.4, "PCSrc\nmux3", "8b"), ("PC", 1.2, 3.4, 0.8, 1.0, "PC\nflopenr\n(PCEn)", 6),
         ("adrmux", 2.5, 3.3, 0.5, 1.2, "IorD\nmux2", "8a"), ("mem", 3.5, 2.8, 1.5, 2.2, "Memory\n(instr + data)\nmem.v", 6),
         ("IR", 5.6, 4.0, 0.9, 1.0, "IR\nflopenr\n(IRWrite)", 6), ("Data", 5.6, 2.2, 0.9, 0.9, "Data\nflopr", "8a"),
         ("rdmux", 7.0, 0.6, 0.5, 1.1, "RegDst\nmux2", 7), ("wdmux", 7.0, 2.0, 0.5, 1.1, "MemtoReg\nmux2", "8a"),
         ("rf", 7.9, 3.2, 1.6, 2.2, "Register\nfile\nregfile.v", 7), ("se", 7.9, 6.0, 1.4, 0.6, "signext", 7),
         ("sl2", 9.6, 6.0, 0.7, 0.6, "<<2", 7), ("ze", 7.9, 6.9, 1.4, 0.6, "zero-ext (NEW)", 12),
         ("A", 10.0, 4.4, 0.7, 0.8, "A\nflopr", 7), ("B", 10.0, 3.0, 0.7, 0.8, "B\nflopr", 7),
         ("srca", 11.2, 4.3, 0.5, 1.0, "ALUSrcA\nmux2", 7), ("srcb", 11.2, 2.4, 0.55, 1.6, "ALUSrcB\nmux4\n(mux5)", 7),
         ("alu", 12.3, 2.9, 1.0, 2.2, "ALU\nalu.v", 6), ("aluout", 13.8, 3.5, 0.9, 1.0, "ALUOut\nflopr", 7),
         ("jta", 12.0, 0.4, 2.1, 0.6, "{PC[31:28], addr, 00}", "8b"), ("pcen", 0.1, 5.6, 2.4, 0.8, "PCEn = PCWrite |\n(Branch & Zero)", "8b")]
    for n, x, y, w, h, t, s in B:
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.08", fc=col[s] + "22", ec=col[s], lw=1.6))
        ax.text(x + w / 2, y + h / 2, t, ha="center", va="center", fontsize=6.7)
    def L(pts, c="#555"):
        xs, ys = zip(*pts); ax.plot(xs, ys, color=c, lw=0.9)
        ax.annotate("", xy=pts[-1], xytext=pts[-2], arrowprops=dict(arrowstyle="-|>", color=c, lw=0.9))
    L([(0.75, 3.9), (1.2, 3.9)]); L([(2.0, 3.9), (2.5, 3.9)]); L([(3.0, 3.9), (3.5, 3.9)])
    L([(5.0, 4.5), (5.6, 4.5)]); L([(5.0, 3.3), (5.3, 3.3), (5.3, 2.65), (5.6, 2.65)])
    L([(6.5, 4.5), (7.9, 4.5)]); L([(6.5, 2.65), (7.0, 2.65)]); L([(7.5, 2.55), (7.7, 2.55), (7.7, 3.5), (7.9, 3.5)])
    L([(7.5, 1.15), (7.8, 1.15), (7.8, 3.3), (7.9, 3.3)]); L([(9.5, 4.8), (10.0, 4.8)]); L([(9.5, 3.4), (10.0, 3.4)])
    L([(10.7, 4.8), (11.2, 4.8)]); L([(10.7, 3.4), (11.2, 3.4)]); L([(11.7, 4.8), (12.3, 4.6)]); L([(11.75, 3.2), (12.3, 3.4)])
    L([(13.3, 4.0), (13.8, 4.0)]); L([(14.7, 4.0), (14.9, 4.0), (14.9, 1.75), (7.0, 1.75), (7.0, 2.3)])
    L([(13.3, 3.6), (13.55, 3.6), (13.55, 7.6), (0.0, 7.6), (0.0, 3.6), (0.2, 3.6)])
    L([(14.9, 4.0), (14.9, 8.0), (-0.15, 8.0), (-0.15, 4.0), (0.2, 4.0)]); L([(12.0, 0.7), (-0.3, 0.7), (-0.3, 4.3), (0.2, 4.3)])
    L([(9.3, 6.3), (9.6, 6.3)]); L([(9.3, 6.3), (10.85, 6.3), (10.85, 3.0), (11.2, 3.0)]); L([(10.3, 6.3), (11.0, 6.3), (11.0, 2.7), (11.2, 2.7)])
    L([(9.3, 7.2), (11.1, 7.2), (11.1, 2.55), (11.2, 2.55)], "#c0392b")
    L([(14.9, 4.0), (14.9, 1.4), (2.75, 1.4), (2.75, 3.3)])
    for i, (s, t) in enumerate([(6, "Lab Ex. 6 fetch path"), (7, "Lab Ex. 7 R-type / addi"), ("8a", "Lab Ex. 8a lw / sw"),
                                ("8b", "Lab Ex. 8b beq / j (complete)"), (12, "Lab Ex. 12 ori (zero-ext, 5th SrcB input)")]):
        ax.add_patch(FancyBboxPatch((1.6 + i * 2.75, 8.55), 0.3, 0.3, boxstyle="square,pad=0", fc=col[s] + "44", ec=col[s]))
        ax.text(3.6 + i * 2.35, 8.7, t, fontsize=7, va="center")
    ax.set_xlim(-0.6, 15.3); ax.set_ylim(0.1, 9.1); ax.axis("off")
    ax.set_title("The multicycle datapath built stage by stage (block = instance of datapath.v, colour = lab exercise that adds it)" + SIGN, fontsize=9.5)
    fig.tight_layout(); fig.savefig(out, dpi=140); plt.close(fig)

def hierarchy(out):
    fig, ax = plt.subplots(figsize=(12, 5.4))
    def box(x, y, t, c="#1f5fa8", w=2.2, h=0.62):
        ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h, boxstyle="round,pad=0.02,rounding_size=0.08", fc=c + "18", ec=c, lw=1.2))
        ax.text(x, y, t, ha="center", va="center", fontsize=7)
    def ln(a, b): ax.plot([a[0], b[0]], [a[1] - 0.31, b[1] + 0.31], color="#777", lw=0.8)
    box(2.2, 5.0, "top_de2_115_lab #(LAB)\n(Labs 0-5, 9)", "#e67e22", 2.6)
    box(1.0, 3.8, "debounce x2"); box(3.4, 3.8, "lab_demos #(LAB)"); ln((2.2, 5.0), (1.0, 3.8)); ln((2.2, 5.0), (3.4, 3.8))
    box(3.4, 2.6, "mux4 | flopenr | alu |\nregfile | mem | maindec", w=2.6); ln((3.4, 3.8), (3.4, 2.6))
    box(1.0, 2.6, "hex7seg x4"); ln((2.2, 5.0), (1.0, 2.6))
    box(8.6, 5.0, "top_de2_115_prog #(MEMFILE)\n(Lab 11 / 12; = top_de2_115 + parameter)", "#8e44ad", 3.6)
    box(6.8, 3.8, "hex7seg x8"); box(9.4, 3.8, "cpu_board #(DIV=23, DB=19)"); ln((8.6, 5.0), (6.8, 3.8)); ln((8.6, 5.0), (9.4, 3.8))
    box(7.6, 2.6, "debounce x2\ndiv counter, cycles, done"); box(9.9, 2.6, "mips_dbg"); box(12.0, 2.6, "mem_dbg #(MEMFILE)")
    for x in (7.6, 9.9, 12.0): ln((9.4, 3.8), (x, 2.6))
    box(8.8, 1.4, "maindec + aludec\n+ PCEn logic"); box(11.0, 1.4, "datapath_dbg\n(regfile_dbg, ...)")
    ln((9.9, 2.6), (8.8, 1.4)); ln((9.9, 2.6), (11.0, 1.4))
    ax.text(9.9, 0.45, "ex12_ori: mips_dbg, datapath_dbg, maindec, aludec taken from ext_ori/ (+ mux5)", ha="center", fontsize=7.5, color="#c0392b")
    ax.text(2.4, 1.6, "Simulation only: top = mips + mem (tb_top, tb_top_manual)\nmips = controller (maindec, aludec) + datapath", ha="center", fontsize=7.5)
    ax.set_xlim(-0.4, 13.6); ax.set_ylim(0.1, 5.6); ax.axis("off")
    ax.set_title("Design hierarchy of the two board top levels (10 Quartus revisions in quartus/lab6.qpf)" + SIGN, fontsize=9.5)
    fig.tight_layout(); fig.savefig(out, dpi=140); plt.close(fig)

if __name__ == "__main__":
    D = os.path.join(sys.argv[1], "doc")
    fsm(os.path.join(D, "fsm.png")); stages(os.path.join(D, "datapath_stages.png")); hierarchy(os.path.join(D, "hierarchy.png"))
    print("ok")
