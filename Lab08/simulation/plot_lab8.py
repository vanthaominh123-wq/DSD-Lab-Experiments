"""Waveform figures for Lab 8 (pipelined RISC-V) from the VCD files of the testbenches (own script).
The VCD times are in ps ($timescale 1ps); the figures use ns.
usage: python plot_lab8.py <lab8 folder>      -> sim/waves/wave_<name>.png"""
import sys, os, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def parse(path):
    scope, vals, t, names = [], {}, 0, {}
    defs = True
    for line in open(path):
        w = line.split()
        if not w: continue
        if defs:
            if w[0] == "$scope": scope.append(w[2])
            elif w[0] == "$upscope": scope.pop()
            elif w[0] == "$var":
                names.setdefault(".".join(scope[1:] + [w[4]]), (w[3], int(w[2])))
            elif w[0] == "$enddefinitions": defs = False
            continue
        c = line.strip()
        if c[0] == "#": t = int(c[1:]) / 1000; continue
        if c[0] in "01xzXZ": code, v = c[1:], c[0]
        elif c[0] in "bB": v, code = c[1:].split()
        else: continue
        vals.setdefault(code, []).append((t, v.lower()))
    return names, vals, t

def fmt(v, w):
    if "x" in v or "z" in v: return "x"
    n = int(v, 2)
    if w == 32 and n >= 0x10000: return f"{n:08X}"
    return f"{n:X}" if w >= 8 else str(n)

def plot(vcd, out, title, sigs, t0=0, t1=None, note=""):
    names, vals, tend = parse(vcd)
    t1 = t1 or tend
    fig, ax = plt.subplots(figsize=(11.5, 0.5 * len(sigs) + 1.1))
    for i, (sig, label) in enumerate(sigs):
        code, w = names[sig] if sig in names else names[sig.split(".", 1)[1]]   # top scope is not part of the key
        y0 = (len(sigs) - 1 - i) * 1.3
        ch = vals.get(code, [(0, "x")])
        last = [c for c in ch if c[0] <= t0]
        seg = ([(t0, last[-1][1])] if last else []) + [c for c in ch if t0 < c[0] < t1]
        seg.append((t1, seg[-1][1] if seg else "x"))
        col = "#1f5fa8" if i % 2 else "#127a3a"
        prev = None
        for (ta, va), (tb, _) in zip(seg[:-1], seg[1:]):
            if tb <= ta: continue
            if w == 1:
                if va in "xz":
                    ax.fill_between([ta, tb], y0, y0 + .8, color="#d33", alpha=.3, lw=0)
                else:
                    lv = y0 + (.8 if va == "1" else 0)
                    ax.plot([ta, tb], [lv, lv], color=col, lw=1.3)
                    if prev in ("0", "1") and prev != va: ax.plot([ta, ta], [y0, y0 + .8], color=col, lw=1.3)
                prev = va
            else:
                xcol = "#d33" if "x" in va else col
                ax.plot([ta, tb], [y0 + .8, y0 + .8], color=xcol, lw=.9)
                ax.plot([ta, tb], [y0, y0], color=xcol, lw=.9)
                ax.plot([ta, ta], [y0, y0 + .8], color=xcol, lw=.9)
                if tb - ta > (t1 - t0) / 70:
                    txt = str(int(va, 2)) if label in ("cycle", "cycles") and "x" not in va else fmt(va, w)
                    ax.text((ta + tb) / 2, y0 + .4, txt, ha="center", va="center", fontsize=6.3)
        ax.text(t0 - (t1 - t0) * .01, y0 + .4, label + (f"[{w-1}:0]" if w > 1 else ""),
                ha="right", va="center", fontsize=8, family="monospace", color=col)
    ax.set_xlim(t0, t1); ax.set_ylim(-.3, len(sigs) * 1.3); ax.set_yticks([])
    ticks = ax.get_xticks(); ax.set_xticks(ticks); ax.set_xticklabels([f"{x:g}" for x in ticks], fontsize=7)
    ax.set_xlim(t0, t1)
    ax.set_xlabel("time (ns)" + ("   -   " + note.replace("$", r"\$") if note else ""), fontsize=8)
    ax.set_title(title.replace("$", r"\$") + "   (Van Thao Minh, EEEEIU22097)", fontsize=9.5)
    for s in ("top", "right", "left"): ax.spines[s].set_visible(False)
    fig.tight_layout(); fig.savefig(out, dpi=130); plt.close(fig)


if __name__ == "__main__":
    P = sys.argv[1]; S = os.path.join(P, "sim"); V = os.path.join(S, "waves", "vcd"); W = os.path.join(S, "waves")
    L = os.path.join(P, "logs")

def cyc(vcd, var, c0, c1):
    """time window from the start of cycle c0 to the end of cycle c1, using the integer 'cycle' of the tb"""
    names, vals, tend = parse(vcd)
    code, w = names[var] if var in names else names[var.split(".", 1)[1]]
    ch = [(t, int(v, 2)) for t, v in vals[code] if "x" not in v]
    ta = next(t for t, v in ch if v == c0)
    tb = next((t for t, v in ch if v == c1 + 1), tend)
    return ta, tb

def tops(prefix, sigs):            # prefix every name with the top scope (key format of parse())
    return [(prefix + "." + s if not s.startswith(prefix + ".") else s, l) for s, l in sigs]

if __name__ == "__main__":
    P = sys.argv[1]; V = os.path.join(P, "sim", "waves", "vcd"); W = os.path.join(P, "sim", "waves")
    def tt(name, c0, c1): return cyc(f"{V}/{name}.vcd", "cycle", c0, c1)
    # ---------------- Part A
    plot(f"{V}/tb_flops.vcd", f"{W}/wave_flops.png", "Lab Ex. 1 - tb_flops: the four pipeline registers (WIDTH = 8)",
         [("clk", "clk"), ("reset", "reset"), ("en", "en"), ("clear", "clear"), ("d", "d"),
          ("qr", "flopr q"), ("qen", "flopenr q"), ("qrc", "floprc q"), ("qenc", "flopenrc q")],
         note="en = 0: flopenr/flopenrc hold; clear = 1: floprc/flopenrc load 00 (also when en = 0)")
    plot(f"{V}/tb_regfile.vcd", f"{W}/wave_regfile.png", "Lab Ex. 4 - tb_regfile: write on the falling edge, read in the same cycle",
         [("clk", "clk"), ("we3", "we3"), ("a3", "a3"), ("wd3", "wd3"), ("a1", "a1"), ("rd1", "rd1")], 320, 362,
         note="x9 is written at the falling edge (340 ns); rd1 shows CAFEF00D in the second half of the same cycle")
    plot(f"{V}/tb_controller.vcd", f"{W}/wave_controller.png", "Lab Ex. 5 - tb_controller: control signals travel with their instruction",
         [("clk", "clk"), ("instrD", "InstrD"), ("ImmSrcD", "ImmSrcD"), ("ALUControlE", "ALUControlE"), ("ALUSrcE", "ALUSrcE"),
          ("ResultSrcE0", "ResultSrcE0"), ("PCSrcE", "PCSrcE"), ("MemWriteM", "MemWriteM"), ("RegWriteM", "RegWriteM"),
          ("RegWriteW", "RegWriteW"), ("ResultSrcW", "ResultSrcW"), ("FlushE", "FlushE")], 0, 112,
         note="lw: ResultSrcE0 = 1 (cycle 2), RegWriteM (3), ResultSrcW = 01 (4); FlushE turns the jal into a bubble")
    # ---------------- Part B: steps 1-5
    a, b = cyc(f"{V}/tb_step1.vcd", "tb_step1.cycle", 1, 16)
    plot(f"{V}/tb_step1.vcd", f"{W}/wave_step1.png", "Lab Ex. 7 - step 1: the Fetch stage",
         [("clk", "clk"), ("cycle", "cycle"), ("PCSrcE", "PCSrcE"), ("PCTargetE", "PCTargetE"), ("PCF", "PCF"),
          ("InstrF", "InstrF"), ("PCPlus4F", "PCPlus4F")], a, b,
         note="PCSrcE = 1 in cycle 13 loads PCTargetE = 0x10 at the end of the cycle")
    a, b = cyc(f"{V}/tb_step2.vcd", "tb_step2.cycle", 1, 12)
    plot(f"{V}/tb_step2.vcd", f"{W}/wave_step2.png", "Lab Ex. 8 - step 2: Decode register and register file (preloaded x_i = 0x10 i)",
         [("clk", "clk"), ("cycle", "cycle"), ("PCF", "PCF"), ("InstrF", "InstrF"), ("PCD", "PCD"), ("InstrD", "InstrD"),
          ("Rs1D", "Rs1D"), ("Rs2D", "Rs2D"), ("RD1D", "RD1D"), ("RD2D", "RD2D")], a, b,
         note="cycle 4: addi x7,x3,-9 reads the preloaded x3 = 0x30 (the first data hazard)")
    a, b = cyc(f"{V}/tb_step3.vcd", "tb_step3.cycle", 13, 22)
    plot(f"{V}/tb_step3.vcd", f"{W}/wave_step3.png", "Lab Ex. 9 - step 3: immediate and control signals in Decode",
         [("clk", "clk"), ("cycle", "cycle"), ("InstrD", "InstrD"), ("ImmSrcD", "ImmSrcD"), ("ImmExtD", "ImmExtD"),
          ("RegWriteD", "RegWriteD"), ("ALUSrcD", "ALUSrcD"), ("MemWriteD", "MemWriteD"), ("ResultSrcD", "ResultSrcD"),
          ("BranchD", "BranchD"), ("JumpD", "JumpD"), ("ALUControlD", "ALUControlD")], a, b)
    a, b = cyc(f"{V}/tb_step4.vcd", "tb_step4.cycle", 15, 26)
    plot(f"{V}/tb_step4.vcd", f"{W}/wave_step4.png", "Lab Ex. 10 - step 4: Execute stage, branch loop closed (no flush yet)",
         [("clk", "clk"), ("cycle", "cycle"), ("PCF", "PCF"), ("PCE", "PCE"), ("SrcAE", "SrcAE"), ("SrcBE", "SrcBE"),
          ("ALUResultE", "ALUResultE"), ("ZeroE", "ZeroE"), ("PCSrcE", "PCSrcE"), ("PCTargetE", "PCTargetE")], a, b,
         note="jal (cycle 19) and beq x2,x2 (cycle 24) set PCSrcE; 0x44 and 0x48 behind the jal still execute")
    a, b = cyc(f"{V}/tb_step5.vcd", "tb_step5.cycle", 14, 25)
    plot(f"{V}/tb_step5.vcd", f"{W}/wave_step5.png", "Lab Ex. 11 - step 5: Memory stage (dmem preloaded with D00D0000 + 4i)",
         [("clk", "clk"), ("cycle", "cycle"), ("MemWriteM", "MemWriteM"), ("ALUResultM", "ALUResultM"),
          ("WriteDataM", "WriteDataM"), ("ReadDataM", "ReadDataM"), ("RegWriteM", "RegWriteM"), ("RdM", "RdM")], a, b,
         note="sw in cycle 17 (address 0x84) and 24 (0x50), lw in cycle 18 (address 0x60)")
    # ---------------- Part B: steps 6-9 (tb_top)
    dp = "dut.rv.dp"
    WB = [("clk", "clk"), ("cycle", "cycle"), (dp + ".PCF", "PCF"), (dp + ".InstrD", "InstrD"), ("dut.rv.RegWriteW", "RegWriteW"),
          (dp + ".RdW", "RdW"), (dp + ".ResultW", "ResultW"), ("MemWriteM", "MemWriteM"), ("DataAdrM", "DataAdrM"), ("WriteDataM", "WriteDataM")]
    FW = [("clk", "clk"), ("cycle", "cycle"), (dp + ".PCE", "PCE"), (dp + ".Rs1E", "Rs1E"), (dp + ".Rs2E", "Rs2E"),
          (dp + ".RdM", "RdM"), (dp + ".RdW", "RdW"), (dp + ".ForwardAE", "ForwardAE"), (dp + ".ForwardBE", "ForwardBE"),
          (dp + ".SrcAE", "SrcAE"), (dp + ".SrcBE", "SrcBE"), (dp + ".ALUResultM", "ALUResultM"), (dp + ".ResultW", "ResultW")]
    HZ = [("clk", "clk"), ("cycle", "cycle"), (dp + ".PCF", "PCF"), (dp + ".InstrD", "InstrD"), (dp + ".PCE", "PCE"),
          (dp + ".StallF", "StallF"), (dp + ".StallD", "StallD"), (dp + ".FlushD", "FlushD"), (dp + ".FlushE", "FlushE"),
          (dp + ".PCSrcE", "PCSrcE"), (dp + ".ForwardAE", "ForwardAE"), (dp + ".ForwardBE", "ForwardBE"), (dp + ".ResultW", "ResultW")]
    def tb(name, out, title, sigs, c0, c1, note=""):
        a, b = tt(name, c0, c1)
        plot(f"{V}/{name}.vcd", f"{W}/{out}.png", title, tops("tb_top", sigs), a, b, note=note)
    tb("s6_nops", "wave_s6_nops", "Lab Ex. 12 - step 6 with riscvtest_nops: results written in Writeback", WB, 1, 26,
       "every consumer is three instructions behind its producer")
    tb("s6_riscvtest", "wave_s6_hazard", "Lab Ex. 12 - step 6 with riscvtest: data hazard", WB[:4] + FW[3:4] + FW[9:10] + WB[4:7], 1, 9,
       "cycle 5: addi x7,x3,-9 in Execute with SrcAE = x (x3 is written only in cycle 6)")
    tb("s7_fwd", "wave_s7_fwd", "Lab Ex. 13 - step 7: forwarding in riscvtest_fwd", FW, 4, 10,
       "ForwardAE/BE = 2 (10) takes ALUResultM, 1 (01) takes ResultW")
    tb("s7_br", "wave_s7_loaduse", "Lab Ex. 13 - step 7 with riscvtest_br: forwarding cannot solve a load-use hazard", FW, 15, 20,
       "add x9,x2,x5 in Execute with lw x2 in Memory: ALUResultM is the ADDRESS 0x60, not the data")
    tb("s8_t2", "wave_s8_t2", "Lab Ex. 14 - step 8: load-use stalls in t2_lwstall", HZ, 7, 15,
       "stalls in cycles 9, 12 and 15; forwarding from Writeback (01) after each stall")
    tb("top_riscvtest", "wave_top_branch", "Lab Ex. 15 - complete processor: the taken beq x4,x0,around", HZ, 9, 14,
       "cycle 11: PCSrcE = FlushD = FlushE = 1; bubble in Decode (12) and in Execute (13)")
    tb("top_riscvtest", "wave_top_lwjal", "Lab Ex. 15 - complete processor: load-use stall and jal", HZ, 16, 23,
       "stall in cycle 18, loaded value forwarded from Writeback in cycle 20, flush after jal in cycle 21")
    tb("top_riscvtest", "wave_top_1", "Lab Ex. 15 - riscvtest on the complete processor, cycles 1-14", WB, 1, 14)
    tb("top_riscvtest", "wave_top_2", "Lab Ex. 15 - riscvtest on the complete processor, cycles 14-28", WB, 14, 28,
       "the store of 25 to address 100 in cycle 26")
    tb("top_t3", "wave_t3", "Lab Ex. 15 - t3_branch, cycles 1-26", HZ, 1, 26, "every loop iteration loses two cycles at the backward jump")
    tb("ext_t5", "wave_ext_t5", "Lab Ex. 18 - t5_call on the extended processor: jal / bne / jalr", HZ[:9] + [("dut.rv.JalrE", "JalrE"), (dp + ".ForwardAE", "ForwardAE"), (dp + ".ResultW", "ResultW")], 36, 44,
       "lw t1 then jalr x0,0(t1): load-use stall, then the return through the ALU result")
    # ---------------- Lab 17: DE2-115 top
    plot(f"{V}/board_de2_115.vcd", f"{W}/wave_board.png", "Lab Ex. 17 - DE2-115 top in step mode (tb_top_de2_115)",
         tops("tb_top_de2_115", [("KEY", "KEY"), ("dut.cclk", "CPU clock"), ("dut.board.cycles", "cycles"), ("dut.board.PCF", "PCF"),
                                 ("dut.board.InstrD", "InstrD"), ("dut.hz", "hz"), ("LEDR", "LEDR"), ("LEDG", "LEDG")]), 0, 12000,
         note="every KEY1 press (after the debouncer) is one CPU clock; sel is switched between 101, 000 and 001")
