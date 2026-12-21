"""Waveform figures for Lab 7 (pipelined MIPS) from the VCD files of the testbenches.
The VCD times are in ps ($timescale 1ps); the figures use ns.
usage: python plot_lab7.py <lab7 folder>      -> sim/waves/wave_<name>.png"""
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
                    ax.text((ta + tb) / 2, y0 + .4, fmt(va, w), ha="center", va="center", fontsize=6.3)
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
    plot(f"{L}/tb_flops.vcd", f"{W}/wave_flops.png", "Lab Ex. 1 - tb_flops: the four pipeline registers",
         [("tb_flops.clk", "clk"), ("tb_flops.reset", "reset"), ("tb_flops.en", "en"), ("tb_flops.clear", "clear"),
          ("tb_flops.d", "d"), ("tb_flops.q_r", "flopr"), ("tb_flops.q_en", "flopenr"), ("tb_flops.q_rc", "floprc"),
          ("tb_flops.q_enc", "flopenrc")], 0, None, "stall: flopenr/flopenrc keep AA; flush: floprc/flopenrc = 0; stall + clear: flopenrc keeps 3C")
    plot(f"{L}/tb_regfile.vcd", f"{W}/wave_regfile.png", "Lab Ex. 3 - tb_regfile: write on the falling edge, read in the same cycle",
         [("tb_regfile.clk", "clk"), ("tb_regfile.we3", "we3"), ("tb_regfile.a3", "a3"), ("tb_regfile.wd3", "wd3"),
          ("tb_regfile.a1", "a1"), ("tb_regfile.rd1", "rd1")], 352, 390, "$9 <- CAFEF00D on the falling edge at 365 ns, rd1 shows it in the second half of the cycle")
    plot(f"{S}/tb_controller.vcd", f"{W}/wave_controller.png", "Lab Ex. 4 - tb_controller: control signals travel with the instruction",
         [("tb_controller.clk", "clk"), ("tb_controller.opD", "opD"), ("tb_controller.FlushE", "FlushE"),
          ("tb_controller.RegWriteE", "RegWriteE"), ("tb_controller.ALUSrcE", "ALUSrcE"), ("tb_controller.ALUControlE", "ALUControlE"),
          ("tb_controller.MemtoRegM", "MemtoRegM"), ("tb_controller.MemWriteM", "MemWriteM"), ("tb_controller.RegWriteW", "RegWriteW"),
          ("tb_controller.PCSrcD", "PCSrcD")], 0, None, "lw: RegWrite in E (cycle 2) -> W (cycle 4); FlushE clears slt -> bubble")
    plot(f"{S}/lab05/wave.vcd", f"{W}/wave_fetch.png", "Lab Ex. 5 - Fetch stage (mipstest.asm)",
         [("tb_lab05_fetch.clk", "clk"), ("tb_lab05_fetch.reset", "reset"), ("tb_lab05_fetch.PCF", "PCF"),
          ("tb_lab05_fetch.InstrF", "InstrF"), ("tb_lab05_fetch.PCPlus4F", "PCPlus4F")], 0, 160, "InstrF follows PCF at once (combinational instruction memory)")
    plot(f"{S}/lab06/wave.vcd", f"{W}/wave_decode.png", "Lab Ex. 6 - Decode stage (decode.asm, preloaded registers)",
         [("tb_lab06_decode.clk", "clk"), ("tb_lab06_decode.InstrF", "InstrF"), ("tb_lab06_decode.InstrD", "InstrD"),
          ("tb_lab06_decode.rsD", "rsD"), ("tb_lab06_decode.rtD", "rtD"), ("tb_lab06_decode.rdD", "rdD"),
          ("tb_lab06_decode.RD1D", "RD1D"), ("tb_lab06_decode.RD2D", "RD2D"), ("tb_lab06_decode.SignImmD", "SignImmD")], 0, 150,
         "InstrD = InstrF one cycle later; RD1D/RD2D/SignImmD change with InstrD")
    E = "tb_lab07_execute.dut."
    plot(f"{S}/lab07/wave.vcd", f"{W}/wave_execute.png", "Lab Ex. 7 - Execute stage and control unit (decode.asm)",
         [("tb_lab07_execute.clk", "clk"), (E + "InstrD", "InstrD"), (E + "ALUControlE", "ALUControlE"), (E + "ALUSrcE", "ALUSrcE"),
          (E + "RD1E", "SrcAE"), (E + "SrcBE", "SrcBE"), (E + "ALUOutE", "ALUOutE"), (E + "RegDstE", "RegDstE"), (E + "WriteRegE", "WriteRegE")], 0, 150,
         "addi $13,$2,-20: ALUSrcE = 1, SrcBE = SignImmE = FFFFFFEC")
    D = "tb_lab.dut.mips.dp."; H = "tb_lab.dut.mips."
    base = [("tb_lab.clk", "clk"), (D + "PCF", "PCF"), (D + "InstrD", "InstrD")]
    plot(f"{V}/l8_nohazard/wave.vcd", f"{W}/wave_l8_nohazard.png", "Lab Ex. 8 - nohazard.asm on the five-stage datapath",
         base + [(D + "ALUOutM", "ALUOutM"), (H + "MemWriteM", "MemWriteM"), (D + "WriteDataM", "WriteDataM"),
                 (H + "RegWriteW", "RegWriteW"), (D + "WriteRegW", "WriteRegW"), (D + "ResultW", "ResultW")], 20, 280,
         "results on ResultW four cycles after the fetch; stores on MemWriteM three cycles after")
    plot(f"{V}/l8_forward/wave.vcd", f"{W}/wave_l8_forward.png", "Lab Ex. 8 - forward.asm on the Lab 8 processor (no forwarding): FAIL",
         base + [(D + "rsE", "rsE"), (D + "RD1E", "RD1E"), (D + "ALUOutM", "ALUOutM"), (D + "ResultW", "ResultW"), (D + "WriteRegW", "WriteRegW")], 20, 140,
         "cycle 4: addi $2,$1,7 needs $1 = 5, still in ALUOutM; RD1E is x and every following result is wrong")
    plot(f"{V}/l9_forward/wave.vcd", f"{W}/wave_l9_forward.png", "Lab Ex. 9 - forwarding (forward.asm)",
         base + [(H + "ForwardAE", "ForwardAE"), (H + "ForwardBE", "ForwardBE"), (D + "SrcAE", "SrcAE"), (D + "SrcBE", "SrcBE"),
                 (D + "ALUOutM", "ALUOutM"), (D + "ResultW", "ResultW")], 40, 120,
         "cycle 4: ForwardAE = 2 (SrcAE = ALUOutM); cycle 5: ForwardAE = 1 (ResultW), ForwardBE = 2")
    plot(f"{V}/l10_loaduse/wave.vcd", f"{W}/wave_l10_loaduse.png", "Lab Ex. 10 - load-use stall (loaduse.asm)",
         base + [(H + "MemtoRegE", "MemtoRegE"), (D + "rtE", "rtE"), (D + "rsD", "rsD"), (H + "StallF", "StallF"), (H + "StallD", "StallD"),
                 (H + "FlushE", "FlushE"), (H + "ForwardAE", "ForwardAE"), (D + "ResultW", "ResultW")], 80, 140,
         "cycle 8: lw $4 in E, add $5,$4,$4 in D -> stall; cycle 10: $4 forwarded from Writeback")
    hz = [(H + "StallD", "StallD"), (H + "FlushE", "FlushE"), (H + "ForwardAD", "ForwardAD"), (H + "ForwardBD", "ForwardBD"),
          (H + "EqualD", "EqualD"), (H + "PCSrcD", "PCSrcD"), (H + "FlushD", "FlushD")]
    plot(f"{V}/l11_mipstest/wave.vcd", f"{W}/wave_l11_branch.png", "Lab Ex. 11 - mipstest: branch stalls, forwarding to Decode, taken branch (cycles 6-13)",
         base + hz + [(D + "ResultW", "ResultW")], 70, 150, "beq $5,$7 stalls (c. 8), not taken; beq $4,$0 stalls (c. 11), taken: FlushD, addi $5 flushed")
    plot(f"{V}/l11_mipstest/wave.vcd", f"{W}/wave_l11_jump.png", "Lab Ex. 11 - mipstest: lw, j in Decode and the final store (cycles 16-24)",
         base + [(H + "JumpD", "JumpD"), (H + "FlushD", "FlushD"), (H + "MemWriteM", "MemWriteM"), (D + "ALUOutM", "ALUOutM"),
                 (D + "WriteDataM", "WriteDataM"), (D + "ResultW", "ResultW")], 170, 260, "j end flushes addi $2,$0,1; cycle 23: sw writes 7 to address 84")
    plot(f"{V}/l12_bne/wave.vcd", f"{W}/wave_bne.png", "Lab Ex. 12 ex. 3 - bne on the extended processor (bne_test.asm)",
         base + [(H + "BranchD", "BranchD"), (H + "EqualD", "EqualD"), (H + "PCSrcD", "PCSrcD"), (H + "StallD", "StallD"),
                 (H + "FlushD", "FlushD"), (D + "ResultW", "ResultW")], 20, 200, "bne $2,$0,loop: taken while EqualD = 0 (PCSrcD = BranchD & ~EqualD)")
    B = "tb_top_de2_115.dut."
    plot(f"{S}/tb_top_de2_115.vcd", f"{W}/wave_board.png", "Lab Ex. 13 - DE2-115 top in step mode (KEY1 presses, DIV = 4, DB = 2)",
         [("tb_top_de2_115.clk", "CLOCK_50"), ("tb_top_de2_115.KEY", "KEY"), (B + "cclk", "cpu_clk"), ("tb_top_de2_115.SW", "SW"),
          (B + "value", "value"), ("tb_top_de2_115.LEDR", "LEDR"), ("tb_top_de2_115.LEDG", "LEDG")], 0, 9000,
         "every press of KEY1 = one CPU clock; HEX7..0 show the value selected by SW7-5")
    print("figures written to", W)
