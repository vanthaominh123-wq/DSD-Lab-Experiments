"""Diagrams of the Lab 8 report (own drawings, matplotlib).
usage: python diagrams8.py <lab8 folder>
   -> doc/pipe_<name>.png  pipeline diagrams (instructions x cycles) reconstructed from the RTL traces
                           (sim/waves/trace/<name>.txt, made by sim/make_waves.sh with tb_top +trace)
   -> doc/hierarchy.png    hierarchy of the two DE2-115 top levels
   -> doc/steps.png        the nine steps of Part B and what each adds"""
import sys, os, re, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, Rectangle
P = sys.argv[1]; D = os.path.join(P, "doc"); os.makedirs(D, exist_ok=True)
sys.path.insert(0, os.path.join(P, "tools")); import rvgold
SIGN = "(Van Thao Minh, EEEEIU22097)"
COL = {"F": "#dbe8f7", "D": "#dff0d8", "E": "#fdf2cc", "M": "#f6dce8", "W": "#e3dcf3"}

def read_trace(name):
    rows = []
    for l in open(os.path.join(P, "sim", "waves", "trace", name + ".txt")):
        m = re.match(r"\s*(\d+) \| (\w{4}) \| (----|\w{4}) (-{8}|\w{8}) \| (----|\w{4}) \| (----|\w{4}) \| (----|\w{4}) \|\s+(\d\d)\s+(\d\d)\s+(\d)\s+(\d)\s+(\d)\s+(\d)", l)
        if m:
            g = m.groups()
            rows.append(dict(c=int(g[0]), F=int(g[1], 16), D=None if g[2] == "----" else int(g[2], 16),
                             I=None if g[3].startswith("-") else int(g[3], 16),
                             E=None if g[4] == "----" else int(g[4], 16), M=None if g[5] == "----" else int(g[5], 16),
                             W=None if g[6] == "----" else int(g[6], 16), FAE=g[7], FBE=g[8], StF=g[9] == "1",
                             StD=g[10] == "1", FlD=g[11] == "1", FlE=g[12] == "1"))
    return rows

def instances(rows, words):
    """reconstruct every fetched instruction: list of (pc, {cycle: label}, flushed)"""
    byc = {r["c"]: r for r in rows}
    last = rows[-1]["c"]
    out = []
    c = 1
    # walk the fetch stage: a new instance starts in every cycle in which F is not held by StallF of the previous cycle
    starts = [r["c"] for r in rows if r["c"] == 1 or not byc[r["c"] - 1]["StF"]]
    for s in starts:
        pc = byc[s]["F"]; cells = {s: "F"}; t = s
        while t in byc and byc[t]["StF"] and t + 1 in byc:        # held in Fetch
            t += 1; cells[t] = "F*"
        t += 1
        flushed = None
        if t not in byc: continue
        if byc[t]["D"] != pc or byc[t - 1]["FlD"]:                 # never reached Decode: flushed in Fetch
            flushed = "F"
        else:
            cells[t] = "D"
            while byc[t]["StD"] and t + 1 in byc:
                t += 1; cells[t] = "D*"
            if byc[t]["FlD"] or byc[t]["FlE"] and not byc[t]["StD"] and (t + 1 in byc and byc[t + 1]["E"] is None):
                flushed = "D"
            else:
                for st in ("E", "M", "W"):
                    t += 1
                    if t in byc and byc[t][st] == pc: cells[t] = st
                    else: break
        out.append((pc, cells, flushed))
    return out

def pipe(name, title, c1, maxrows=40, note=""):
    rows = [r for r in read_trace(name) if r["c"] <= c1 + 4]
    words = {}
    hexf = {"top_riscvtest": "riscvtest", "s6_nops": "riscvtest_nops", "s8_t2": "t2_lwstall", "top_t3": "t3_branch"}[name]
    for i, l in enumerate(open(os.path.join(P, "sim", hexf, "prog.hex")).read().split()): words[4 * i] = int(l, 16)
    ins = [x for x in instances(rows, words) if min(x[1]) <= c1][:maxrows]
    fig, ax = plt.subplots(figsize=(min(18, 3.2 + 0.43 * c1), 0.33 * len(ins) + 1.3))
    for i, (pc, cells, fl) in enumerate(ins):
        y = len(ins) - 1 - i
        lab = "%02X  %s" % (pc, rvgold.disasm(words.get(pc, 0x13)))
        ax.text(-0.3, y + .5, lab, ha="right", va="center", fontsize=7, family="monospace",
                color="#b02020" if fl else "#222")
        for c, st in cells.items():
            if c > c1: continue
            fc = COL[st[0]]
            if fl and c == max(cells): fc = "#f3b4b4"
            ax.add_patch(Rectangle((c - 1 + .04, y + .08), .92, .84, fc=fc, ec="#889", lw=.5))
            ax.text(c - .5, y + .5, st, ha="center", va="center", fontsize=6.5)
        if fl:
            c = max(cells) + 1
            if c <= c1: ax.text(c - .5, y + .5, "flushed", ha="left", va="center", fontsize=6, color="#b02020", style="italic")
    ax.set_xlim(-0.05, c1); ax.set_ylim(0, len(ins))
    ax.set_xticks([c - .5 for c in range(1, c1 + 1)]); ax.set_xticklabels([str(c) for c in range(1, c1 + 1)], fontsize=6.5)
    ax.xaxis.tick_top(); ax.set_yticks([])
    for s in ax.spines.values(): s.set_visible(False)
    ax.set_title(title + "  " + SIGN, fontsize=9.5, pad=18)
    if note: ax.set_xlabel(note, fontsize=7.5)
    fig.tight_layout(); fig.savefig(os.path.join(D, "pipe_%s.png" % name), dpi=130); plt.close(fig)

pipe("top_riscvtest", "riscvtest on the complete processor (red = flushed, * = stalled), from the RTL trace", 28,
     note="19 instructions + 4 flushed slots; the load-use stall in cycle 18 (D*, F*); stores in cycles 18 and 26")
pipe("s6_nops", "riscvtest_nops on step 6 (no hazard unit): the nops keep every consumer three instructions behind", 26)
pipe("s8_t2", "t2_lwstall on step 8: five load-use stalls, each followed by forwarding from Writeback", 31)
pipe("top_t3", "t3_branch on the complete processor: two lost cycles at every taken branch or jump", 52, maxrows=46)

# ---- hierarchy of the DE2-115 top levels
fig, ax = plt.subplots(figsize=(13, 4.6)); ax.axis("off"); ax.set_xlim(0, 13); ax.set_ylim(0, 4.6)
def node(x, y, t, c="#e8eef8", w=2.0):
    ax.add_patch(FancyBboxPatch((x - w / 2, y - .25), w, .5, boxstyle="round,pad=0.03", fc=c, ec="#456", lw=.8))
    ax.text(x, y, t, ha="center", va="center", fontsize=7.2)
def edge(a, b): ax.plot([a[0], b[0]], [a[1] - .25, b[1] + .25], color="#789", lw=.8)
T = (3.4, 4.1); node(*T, "top_de2_115 (Lab 17, own)", "#fde7c2", 2.6)
C = (3.4, 3.2); node(*C, "cpu_board"); edge(T, C)
H = (6.2, 3.2); node(*H, "hex7seg x 8"); edge(T, H)
for x, y, t in [(0.9, 2.3, "debounce x 2"), (2.6, 2.3, "riscv_dbg"), (4.3, 2.3, "imem_rom (MEMFILE)"), (6.0, 2.3, "dmem_dbg")]:
    node(x, y, t, w=1.6); edge(C, (x, y))
M = (2.6, 2.3)
for x, t in [(0.8, "controller\n(maindec, aludec)"), (2.6, "datapath_dbg"), (4.4, "hazard")]:
    node(x, 1.35, t, w=1.7); edge(M, (x, 1.35))
node(2.6, .45, "flopr / flopenr / floprc / flopenrc, regfile_dbg, extend, alu, mux2, mux3, adder", "#eef6ea", 6.6); edge((2.6, 1.35), (2.6, .45))
L = (10.2, 4.1); node(*L, "top_de2_115_lab (Labs 0-5, own)", "#fde7c2", 2.8)
LD = (10.2, 3.2); node(*LD, "lab_demos #(LAB)"); edge(L, LD)
for x, t in [(8.4, "debounce x 2"), (12.0, "hex7seg x 4")]: node(x, 3.2, t, w=1.6); edge(L, (x, 3.2))
for x, t in [(7.9, "LAB 0\nswitches"), (9.0, "LAB 1 flopenrc\nfloprc"), (10.2, "LAB 2\nextend"), (11.3, "LAB 3\nalu"), (12.45, "LAB 5 maindec\naludec")]:
    node(x, 2.2, t, w=1.08); edge(LD, (x, 2.2))
ax.text(10.2, 1.2, "extended processor (revision ex18_ext): the same tree with fpga_ext/riscv_dbg.v,\nfpga_ext/datapath_dbg.v, ext/maindec.v and ext/controller.v (bne, jalr)", ha="center", fontsize=8, color="#933")
ax.set_title("Design hierarchy of the two DE2-115 top levels " + SIGN, fontsize=10)
fig.tight_layout(); fig.savefig(os.path.join(D, "hierarchy.png"), dpi=130); plt.close(fig)

# ---- the nine steps of Part B
steps = [("1", "Fetch", "pcreg, pcadd, pcmux, imem", "Lab 7"), ("2", "Decode register\n+ register file", "regD (96 b), regfile", "Lab 8"),
         ("3", "decoders +\nextend unit", "maindec, aludec, extend", "Lab 9"), ("4", "Execute", "regE (175 + 10 b), ALU,\nbranch adder, PCSrcE", "Lab 10"),
         ("5", "Memory", "regM (101 + 4 b), dmem", "Lab 11"), ("6", "Writeback", "regW, resultmux,\nRF write port", "Lab 12"),
         ("7", "forwarding", "faemux, fbemux,\nforwarding unit", "Lab 13"), ("8", "load-use stall", "StallF, StallD, FlushE", "Lab 14"),
         ("9", "flush", "FlushD, FlushE = PCSrcE", "Lab 15")]
fig, ax = plt.subplots(figsize=(13, 2.6)); ax.axis("off"); ax.set_xlim(0, 13.5); ax.set_ylim(0, 2.6)
for i, (n, what, blocks, lab) in enumerate(steps):
    x = .1 + i * 1.48
    c = "#dbe8f7" if i < 5 else "#dff0d8" if i == 5 else "#fde7c2"
    ax.add_patch(FancyBboxPatch((x, .5), 1.36, 1.6, boxstyle="round,pad=0.03", fc=c, ec="#456", lw=.8))
    ax.text(x + .68, 1.85, "step " + n, ha="center", fontsize=8.5, weight="bold")
    ax.text(x + .68, 1.45, what, ha="center", va="center", fontsize=7.5)
    ax.text(x + .68, .92, blocks, ha="center", va="center", fontsize=6.2, color="#333")
    ax.text(x + .68, .28, lab, ha="center", fontsize=7.5, color="#1f5fa8")
    if i < 8: ax.annotate("", (x + 1.48, 1.3), (x + 1.37, 1.3), arrowprops=dict(arrowstyle="->", color="#789"))
ax.set_title("Part B: the pipeline built in nine steps (blue: datapath grows, green: complete datapath, orange: hazard unit) " + SIGN, fontsize=9.5)
fig.tight_layout(); fig.savefig(os.path.join(D, "steps.png"), dpi=130); plt.close(fig)
print("diagrams written")
