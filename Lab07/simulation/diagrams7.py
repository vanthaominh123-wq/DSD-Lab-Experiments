"""Diagrams of the Lab 7 report (own drawings, matplotlib).
usage: python diagrams7.py <lab7 folder>  -> doc/pipeline_mipstest.png, doc/datapath_stages.png, doc/hierarchy.png"""
import sys, os, re, importlib.util, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
P = sys.argv[1]; D = os.path.join(P, "doc")
spec = importlib.util.spec_from_file_location("g", os.path.join(P, "prog", "mipsgold.py")); g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
SIGN = "(Van Thao Minh, EEEEIU22097)"

# ---- 1. pipeline occupancy of mipstest from the RTL trace (sim/logs/lab11.log)
rows = []
for line in open(os.path.join(P, "sim", "logs", "lab11.log")):
    m = re.match(r"c\s+(\d+) PCF=(\w+) D=(\w+) E=(\w+) M=(\w+) W=(\w+) \| (.*)", line)
    if m:
        rows.append(m.groups())
    elif rows and line.startswith(("PASS", "FAIL")): break
rows = rows[:25]
words = {}
for l in open(os.path.join(P, "sim", "mipstest", "prog.hex")):
    if l.strip(): words[len(words) * 4] = int(l, 16)
col = {"F": "#cfe3f7", "D": "#d7f0d2", "E": "#fde7c2", "M": "#f6d0d0", "W": "#e3d7f2"}
fig, ax = plt.subplots(figsize=(13, 6.6))
inst = []                                   # (pc, first cycle) of every fetched instruction, in fetch order
prev = None
for c, pcf, d, e, mm, w, hz in rows:
    if pcf != prev: inst.append((int(pcf, 16), int(c)))
    prev = pcf
# place each fetched instruction on its own row and colour the stages it is in (from D/E/M/W words)
stage_of = {}
for c, pcf, d, e, mm, w, hz in rows:
    c = int(c)
    stage_of.setdefault(int(pcf, 16), {}).setdefault(c, "F")
y = 0; labels = []
for k, (pc, c0) in enumerate(inst):
    wd = words.get(pc, 0); txt = f"{pc:02X}: {g.disasm(wd)}".replace("$", r"\$")
    labels.append(txt)
    # follow the instruction: in F from c0 until PCF changes, then D, E, M, W one cycle each unless stalled/flushed
    cyc = [int(r[0]) for r in rows]; byc = {int(r[0]): r for r in rows}
    c = c0; st = []
    while c in byc and int(byc[c][1], 16) == pc and (not st or True):
        st.append((c, "F")); c += 1
        if c in byc and int(byc[c][1], 16) != pc: break
    # Decode: as long as InstrD equals the word and the next row fetches the same PCF+4 path
    nxt = c
    flushed = (nxt - 1) in byc and "FlushD=1" in byc[nxt - 1][6] and "Stall=1" not in byc[nxt - 1][6]
    if flushed:
        if nxt <= 25: st.append((nxt, "x"))
    elif nxt in byc and int(byc[nxt][2], 16) == wd:
        while nxt in byc and int(byc[nxt][2], 16) == wd:
            st.append((nxt, "D")); nxt += 1
            if "Stall=1" not in byc[nxt - 1][6]: break
        flushed = "FlushD=1" in byc.get(nxt - 1, ("",) * 7)[6] and False
        for s, idx in (("E", 3), ("M", 4), ("W", 5)):
            if nxt in byc and int(byc[nxt][idx], 16) == wd:
                st.append((nxt, s)); nxt += 1
            else: break
    st = [x for x in st if x[0] <= 25]
    for cc, s in st:
        if s == "x":
            ax.add_patch(plt.Rectangle((cc - .45, -y - .4), .9, .8, color="#dddddd")); ax.text(cc, -y, "flush", ha="center", va="center", fontsize=6)
        else:
            ax.add_patch(plt.Rectangle((cc - .45, -y - .4), .9, .8, color=col[s])); ax.text(cc, -y, s, ha="center", va="center", fontsize=7)
    y += 1
ax.set_yticks([-i for i in range(len(labels))]); ax.set_yticklabels(labels, fontsize=7, family="monospace")
ax.set_xticks(range(1, 26)); ax.tick_params(axis="x", labelsize=7)
ax.set_xlim(.4, 25.6); ax.set_ylim(-len(labels) + .4, .6); ax.set_xlabel("clock cycle (from the RTL trace of ./run_lab.sh 11)", fontsize=8)
for s in ("top", "right"): ax.spines[s].set_visible(False)
ax.set_title("Pipeline occupancy of mipstest.asm on the complete processor " + SIGN, fontsize=10)
fig.tight_layout(); fig.savefig(os.path.join(D, "pipeline_mipstest.png"), dpi=130); plt.close(fig)

# ---- 2. the five stages and the lab exercise that adds each part
fig, ax = plt.subplots(figsize=(13, 5.2)); ax.axis("off"); ax.set_xlim(0, 13); ax.set_ylim(0, 5.2)
LC = {5: "#9cc3e6", 6: "#a9d8a0", 7: "#f7c98b", 8: "#e9a3a3", 9: "#c9b3e6", 10: "#f2e394", 11: "#9fe0d8"}
def box(x, y, w, h, t, lab, fs=7.5):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.03", fc=LC[lab], ec="#444", lw=.8))
    ax.text(x + w / 2, y + h / 2, t, ha="center", va="center", fontsize=fs)
stages = ["Fetch", "Decode", "Execute", "Memory", "Writeback"]
for i, s in enumerate(stages):
    ax.text(.4 + i * 2.55 + 1, 4.95, s, ha="center", fontsize=10, weight="bold")
for i in range(4):
    x = .4 + (i + 1) * 2.55 - .2
    ax.add_patch(plt.Rectangle((x, .3), .18, 4.3, fc="#888", ec="none"))
    ax.text(x + .09, .12, ["F/D", "D/E", "E/M", "M/W"][i], ha="center", fontsize=7)
box(.5, 3.6, 1.6, .7, "PC (flopenr)\n+4 adder, imem", 5)
box(.5, 2.6, 1.6, .7, "PC muxes\nPCBranchD / PCJumpD", 11)
box(.5, 1.6, 1.6, .7, "StallF -> PC en", 10)
box(3.0, 3.6, 1.7, .7, "Decode reg (flopenrc)\nregfile, signext", 6)
box(3.0, 2.6, 1.7, .7, "control unit\n(Lab 4) in Decode", 7)
box(3.0, 1.6, 1.7, .7, "eqcmp, branch adder\nForwardAD/BD muxes", 11)
box(3.0, .6, 1.7, .7, "StallD, FlushD", 11)
box(5.55, 3.6, 1.7, .7, "Execute reg (floprc)\nSrcB mux, ALU, RegDst", 7)
box(5.55, 2.6, 1.7, .7, "ForwardAE/BE\n3:1 muxes", 9)
box(5.55, 1.6, 1.7, .7, "FlushE (bubble)", 10)
box(8.1, 3.6, 1.7, .7, "Memory reg\ndata memory", 8)
box(10.65, 3.6, 1.7, .7, "Writeback reg\nresult mux", 8)
box(10.65, 2.6, 1.7, .7, "ResultW, WriteRegW\n-> regfile (negedge)", 8)
box(7.0, .55, 3.6, .75, "hazard unit: forwarding (Lab 9), lwstall (Lab 10),\nbranchstall + FlushD (Lab 11)", 9, 7.5)
for k, (lab, t) in enumerate([(5, "Lab 5 Fetch"), (6, "Lab 6 Decode"), (7, "Lab 7 Execute + control"), (8, "Lab 8 Memory + Writeback"),
                              (9, "Lab 9 forwarding"), (10, "Lab 10 load-use stall"), (11, "Lab 11 branches / jumps")]):
    ax.add_patch(plt.Rectangle((.5 + k * 1.75, -.05 + 0), .25, .0001, fc=LC[lab]))
for k, (lab, t) in enumerate([(5, "Lab 5"), (6, "Lab 6"), (7, "Lab 7"), (8, "Lab 8"), (9, "Lab 9"), (10, "Lab 10"), (11, "Lab 11")]):
    ax.add_patch(FancyBboxPatch((8.3 + (k % 4) * 1.15, 2.15 - (k // 4) * .45), .3, .25, boxstyle="round,pad=0.02", fc=LC[lab], ec="#444", lw=.5))
    ax.text(8.7 + (k % 4) * 1.15, 2.27 - (k // 4) * .45, t, fontsize=7, va="center")
ax.set_title("The five-stage datapath built in Lab Exercises 5-11 (colour = lab that adds the part) " + SIGN, fontsize=10)
fig.tight_layout(); fig.savefig(os.path.join(D, "datapath_stages.png"), dpi=130); plt.close(fig)

# ---- 3. hierarchy of the DE2-115 top levels
fig, ax = plt.subplots(figsize=(13, 4.6)); ax.axis("off"); ax.set_xlim(0, 13); ax.set_ylim(0, 4.6)
def node(x, y, t, c="#e8eef8", w=2.0):
    ax.add_patch(FancyBboxPatch((x - w / 2, y - .25), w, .5, boxstyle="round,pad=0.03", fc=c, ec="#456", lw=.8))
    ax.text(x, y, t, ha="center", va="center", fontsize=7.2)
def edge(a, b): ax.plot([a[0], b[0]], [a[1] - .25, b[1] + .25], color="#789", lw=.8)
T = (3.4, 4.1); node(*T, "top_de2_115 (Lab 13, own)", "#fde7c2", 2.6)
C = (3.4, 3.2); node(*C, "cpu_board"); edge(T, C)
H = (6.2, 3.2); node(*H, "hex7seg x 8"); edge(T, H)
kids = [(0.9, 2.3, "debounce x 2"), (2.6, 2.3, "mips_dbg"), (4.3, 2.3, "imem (MEMFILE)"), (6.0, 2.3, "dmem_dbg")]
for x, y, t in kids: node(x, y, t, w=1.6); edge(C, (x, y))
M = (2.6, 2.3)
for x, t in [(0.8, "controller\n(maindec, aludec)"), (2.6, "datapath_dbg"), (4.4, "hazard")]:
    node(x, 1.35, t, w=1.7); edge(M, (x, 1.35))
node(2.6, .45, "flopr / flopenr / floprc / flopenrc, regfile_dbg, alu, mux2, mux3, adder, sl2, signext, eqcmp", "#eef6ea", 7.2); edge((2.6, 1.35), (2.6, .45))
L = (10.2, 4.1); node(*L, "top_de2_115_lab (Labs 0-4, own)", "#fde7c2", 2.8)
LD = (10.2, 3.2); node(*LD, "lab_demos #(LAB)"); edge(L, LD)
for x, t in [(8.4, "debounce x 2"), (12.0, "hex7seg x 4")]: node(x, 3.2, t, w=1.6); edge(L, (x, 3.2))
for x, t in [(8.2, "LAB 1\nflopenrc"), (9.5, "LAB 2 mux3\nadder eqcmp"), (10.9, "LAB 3\nalu"), (12.2, "LAB 4 maindec\naludec")]:
    node(x, 2.2, t, w=1.25); edge(LD, (x, 2.2))
ax.text(10.2, 1.2, "bne processor (revision ex12_bne): the same tree with\next_bne/maindec.v and ext_bne/controller.v", ha="center", fontsize=8, color="#933")
ax.set_title("Design hierarchy of the two DE2-115 top levels " + SIGN, fontsize=10)
fig.tight_layout(); fig.savefig(os.path.join(D, "hierarchy.png"), dpi=130); plt.close(fig)
print("diagrams written")
