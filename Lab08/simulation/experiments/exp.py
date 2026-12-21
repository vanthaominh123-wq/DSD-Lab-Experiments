#!/usr/bin/env python3
"""exp.py - the "change the code and run again" exercises of Lab 8 (own script, Lab 8 report)

run from the project folder:  python3 sim/experiments/exp.py [names...]   (default: all)

Every experiment works on a COPY of src/ (or of a testbench / program) in sim/experiments/work/;
src/, steps/, tb/ and tests/ of the code pack are never changed.  Output: sim/experiments/exp_<name>.log
and a summary on stdout.
"""
import os, re, shutil, subprocess, sys
ROOT = os.getcwd()
W = "sim/experiments/work"
LIB = sorted("src/" + f for f in os.listdir("src") if f.endswith(".v") and f not in ("riscv.v", "top.v"))

def sh(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    return (r.stdout + r.stderr).replace("\r", "")

def clean(t):
    return "\n".join(l for l in t.splitlines() if l.strip() and not re.search(r"VCD info|readmem|\$finish|finish called", l))

def copy_src(name, changes, base="src"):
    """copy base/ to work/<name>/src and apply [(file, old, new)]; every old must occur exactly once"""
    d = os.path.join(W, name, "src")
    shutil.rmtree(os.path.join(W, name), ignore_errors=True); shutil.copytree(base, d)
    for fn, old, new in changes:
        p = os.path.join(d, fn); s = open(p).read()
        assert s.count(old) == 1, (name, fn, old, s.count(old))
        open(p, "w", newline="\n").write(s.replace(old, new))
    return d

def files(d, drop=()):
    return sorted(os.path.join(d, f) for f in os.listdir(d) if f.endswith(".v") and f not in drop)

def unit(tb, srcfiles, tbfile=None):
    exe = os.path.join(W, "u_" + tb)
    if os.path.exists(exe): os.remove(exe)               # never run a stale executable
    out = sh(["iverilog", "-g2005", "-s", tb, "-o", exe, tbfile or "tb/%s.v" % tb] + srcfiles)
    return clean(out + sh(["vvp", "-n", exe]))

def system(name, srcfiles, progs, define=None, tbfile="tb/tb_top.v", extra=()):
    os.makedirs(os.path.join(W, name), exist_ok=True)
    exe = os.path.join(W, name, "tb_top")
    if os.path.exists(exe): os.remove(exe)
    cmd = ["iverilog", "-g2005", "-s", "tb_top", "-o", exe] + (["-DDUT=" + define] if define else []) + [tbfile] + list(extra) + srcfiles
    out = sh(cmd)
    res = {}
    for p in progs:
        res[p] = clean(out + sh(["vvp", "-n", exe, "+dir=" + (p if "/" in p else "sim/" + p)]))
    return res

def textbook(name, srcfiles):
    os.makedirs(os.path.join(W, name), exist_ok=True)
    exe = os.path.join(W, name, "testbench")
    if os.path.exists(exe): os.remove(exe)
    sh(["iverilog", "-g2005", "-s", "testbench", "-o", exe, "tb/testbench.v"] + srcfiles)
    return clean(sh(["vvp", "-n", exe]))

def random_count(name, srcfiles, n=200):
    exe = os.path.join(W, name, "tb_top_r")
    if os.path.exists(exe): os.remove(exe)
    sh(["iverilog", "-g2005", "-s", "tb_top", "-o", exe, "tb/tb_top.v"] + srcfiles)
    fails = [s for s in range(n) if "PASS" not in sh(["vvp", "-n", exe, "+dir=sim/rand/r%03d" % s])]
    return fails

def last(t):
    l = [x for x in t.splitlines() if re.match(r"(PASS|FAIL|Simulation)", x)]
    return l[-1] if l else t.splitlines()[-1] if t else "-"

ALL7 = ["riscvtest", "riscvtest_nops", "riscvtest_fwd", "riscvtest_br", "t1_forward", "t2_lwstall", "t3_branch"]
LOG = {}
def log(name, text):
    LOG[name] = LOG.get(name, "") + text.rstrip() + "\n"

# --------------------------------------------------------------------------------------------- experiments
def e_lab01_priority():
    """Lab 1 home exercise 3: flopenrc with enable tested before clear (opposite priority)"""
    d = copy_src("lab01", [("flopenrc.v", "else if (clear) q <= 0;\n    else if (en)    q <= d;",
                                          "else if (en)    q <= clear ? {WIDTH{1'b0}} : d;   // EXPERIMENT: enable tested first")])
    log("lab01", "== Lab 1: flopenrc with ENABLE before CLEAR (a stalled register ignores clear)")
    log("lab01", unit("tb_flops", files(d)))
    r = system("lab01", files(d), ALL7)
    for p in ALL7: log("lab01", "%-15s %s" % (p, last(r[p])))
    f = random_count("lab01", files(d))
    log("lab01", "random programs: %d of 200 fail %s" % (len(f), f[:5]))
    # the board table of Lab 1 (own tb_lab_tables) with the same register
    exe = os.path.join(W, "lab01", "tb_lab_tables")
    sh(["iverilog", "-g2005", "-o", exe, "tb/tb_lab_tables.v", "fpga/top_de2_115_lab.v", "fpga/lab_demos.v", "fpga/debounce.v",
        "fpga/hex7seg.v", d + "/flopenrc.v", d + "/floprc.v", d + "/extend.v", d + "/alu.v", d + "/maindec.v", d + "/aludec.v"])
    t = clean(sh(["vvp", "-n", exe]))
    log("lab01", "board table of Lab 1 (tb_lab_tables) with the same register:\n" +
        "\n".join(l for l in t.splitlines() if "LAB 1" in l or "STEP" in l or "reset" in l or "lab tables" in l or "ERROR" in l))

def e_lab03_slt():
    d = copy_src("lab03", [("alu.v", "sum[31] ^ v}", "sum[31]}")])
    t = unit("tb_alu", files(d))
    fails = [l for l in t.splitlines() if "FAIL" in l or "ERROR" in l]
    nrand = len([l for l in fails if l.startswith("FAIL f=")])
    log("lab03", "== Lab 3 check question 1: slt = sum[31] (overflow correction removed)")
    log("lab03", "\n".join(fails[:6]) + ("\n... %d failing lines: the 2 directed overflow cases and %d of the random vectors" % (len(fails) - 1, nrand)))
    r = system("lab03", files(d), ALL7)
    for p in ALL7: log("lab03", "%-15s %s" % (p, last(r[p])))
    log("lab03", "textbook testbench: " + last(textbook("lab03", files(d))))

def e_lab04_posedge():
    d = copy_src("lab04", [("regfile.v", "always @(negedge clk)", "always @(posedge clk)")])
    log("lab04", "== Lab 4 check question 1: register file written on the RISING edge")
    log("lab04", unit("tb_regfile", files(d)))
    lib = files(d, ("riscv.v", "top.v"))
    r = system("lab04_s6", lib, ["riscvtest_nops"], define="step6_top", extra=["steps/step6_writeback.v"])
    log("lab04", "step 6 + posedge register file, riscvtest_nops:\n" + r["riscvtest_nops"])
    r = system("lab04", files(d), ["riscvtest"])
    log("lab04", "complete processor + posedge register file, riscvtest:\n" + r["riscvtest"])

def e_lab05_tbctl():
    """Lab 5 check question 4 / Lab 16 part C 3: tb_controller with ZeroE = 0 for a beq in Execute"""
    os.makedirs(os.path.join(W, "lab05_tb"), exist_ok=True)
    s = open("tb/tb_controller.v").read()
    old = "    // flush test: a bubble enters Execute\n"
    add = ("    // EXPERIMENT (Lab 8 report): a beq in Execute with ZeroE = 0 must NOT be taken (kills mutant M13)\n"
           "    @(negedge clk) instrD = 32'h00020463;          // beq enters Decode\n"
           "    @(negedge clk) begin instrD = 32'h00000013; ZeroE = 0; end   // beq in Execute, Zero = 0\n"
           "    #1 $display(\"beq in Execute with ZeroE=0: PCSrcE=%b (must be 0)\", PCSrcE);\n"
           "    if (PCSrcE !== 0) begin errors = errors + 1; $display(\"FAIL branch taken without Zero\"); end\n"
           "    ZeroE = 1;\n")
    assert s.count(old) == 1
    tbf = os.path.join(W, "lab05_tb", "tb_controller.v")
    open(tbf, "w", newline="\n").write(s.replace(old, add + old).replace('$dumpfile("logs/tb_controller.vcd"); $dumpvars(0, tb_controller);', ""))
    log("lab05", "== Lab 5 check question 4 / Lab 16 C3: tb_controller extended with ZeroE = 0 for beq")
    log("lab05", "original design:\n" + "\n".join(unit("tb_controller", LIB + ["src/riscv.v", "src/top.v"], tbf).splitlines()[-3:]))
    d = copy_src("lab05", [("controller.v", "(BranchE & ZeroE) | JumpE", "BranchE | JumpE")])
    log("lab05", "mutant M13 (PCSrcE = BranchE | JumpE):\n" + "\n".join(unit("tb_controller", files(d), tbf).splitlines()[-3:]))
    # re-run the whole mutation analysis with the extended tb_controller
    sys.path.insert(0, "tools"); import mutate
    real = mutate.run
    def patched(cmd):
        cmd = [tbf if c == "tb/tb_controller.v" else c for c in cmd]
        if cmd[0] == "iverilog" and os.path.exists(cmd[cmd.index("-o") + 1]): os.remove(cmd[cmd.index("-o") + 1])
        return real(cmd)
    mutate.run = patched
    lines = ["%-4s %-44s %-15s %s" % ("", "design error", "unit tests", "system tests")]
    ku = ks = 0
    for mid, desc, fn, old2, new in mutate.MUTANTS:
        dd = copy_src("lab05_mut", [(fn, old2, new)])
        u, s2 = mutate.check(dd)
        ku += u is not None; ks += s2 is not None
        lines.append("%-4s %-44s %-15s %s" % (mid, desc, u or "-- alive --", s2 or "-- alive --"))
    lines.append("killed by unit tests: %d of %d    killed by system tests: %d of %d" % (ku, len(mutate.MUTANTS), ks, len(mutate.MUTANTS)))
    mutate.run = real
    log("lab05", "mutate.py again, with the extended tb_controller:\n" + "\n".join(lines))

def e_lab12_nop():
    """Lab 12 check question 4: one nop after beq x4,x0,around removed"""
    d = os.path.join(W, "lab12"); os.makedirs(d, exist_ok=True)
    s = open("tests/riscvtest_nops.s").read()
    old = "        beq  x4, x0, around     # taken\n        nop                     # executed: no flush in step 6\n"
    assert s.count(old) == 1
    open(d + "/prog.s", "w", newline="\n").write(s.replace(old, "        beq  x4, x0, around     # taken\n"))
    sh([sys.executable, "tools/rvasm.py", d + "/prog.s", d + "/prog.hex"])
    g = sh([sys.executable, "tools/rvgold.py", d + "/prog.hex", d])
    log("lab12", "== Lab 12 check question 4: riscvtest_nops with ONE nop after the taken beq x4,x0,around")
    log("lab12", "golden model: " + g.strip())
    r = system("lab12", LIB, [d], define="step6_top", extra=["steps/step6_writeback.v"])
    log("lab12", "step 6:\n" + r[d])

def e_lab14_x0():
    """Lab 14 check question 3: no stall for lw x0 (RdE != 0 added to lwStall)"""
    d = copy_src("lab14", [("hazard.v", "assign lwStallD = ResultSrcE0 &", "assign lwStallD = ResultSrcE0 & (RdE != 5'b0) &")])
    log("lab14", "== Lab 14 check question 3: lwStall only if RdE != 0")
    r = system("lab14", files(d), ["t2_lwstall", "riscvtest"])
    log("lab14", "against the ORIGINAL golden model (stalls also for lw x0):\n" + r["t2_lwstall"] + "\n" + last(r["riscvtest"]))
    # golden model with the same improvement (copy of rvgold.py, one line changed)
    g = open("tools/rvgold.py").read()
    old = "stall = 1 if (prev_load_rd is not None and (rs1 == prev_load_rd or rs2 == prev_load_rd)) else 0"
    assert g.count(old) == 1
    open(os.path.join(W, "lab14", "rvgold_x0.py"), "w", newline="\n").write(
        g.replace(old, "stall = 1 if (prev_load_rd and (rs1 == prev_load_rd or rs2 == prev_load_rd)) else 0   # EXPERIMENT: no stall for x0"))
    pd = os.path.join(W, "lab14", "t2"); os.makedirs(pd, exist_ok=True); shutil.copy("sim/t2_lwstall/prog.hex", pd)
    out = sh([sys.executable, os.path.join(W, "lab14", "rvgold_x0.py"), pd + "/prog.hex", pd])
    log("lab14", "golden model with the same rule: " + out.strip())
    r = system("lab14", files(d), [pd])
    log("lab14", "improved RTL against the improved model: " + last(r[pd]))

def e_lab16_fwd():
    """Lab 16 part C 1: ForwardAE = 10 (Memory) replaced by 00"""
    d = copy_src("lab16a", [("hazard.v", "if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;",
                                         "if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b00;")])
    log("lab16a", "== Lab 16 C1: no forwarding from the Memory stage to SrcA")
    r = system("lab16a", files(d), ["riscvtest", "t1_forward"])
    log("lab16a", "tb_top riscvtest:\n" + r["riscvtest"] + "\ntb_top t1_forward:\n" + r["t1_forward"])
    log("lab16a", "textbook testbench:\n" + textbook("lab16a", files(d)))

def e_lab16_rs2():
    d = copy_src("lab16b", [("hazard.v", "((Rs1D == RdE) | (Rs2D == RdE))", "(Rs1D == RdE)")])
    log("lab16b", "== Lab 16 C2: '| (Rs2D == RdE)' removed from the stall condition")
    r = system("lab16b", files(d), ALL7)
    for p in ALL7: log("lab16b", "%-15s %s" % (p, last(r[p])))
    f = random_count("lab16b", files(d))
    log("lab16b", "random programs: %d of 200 fail (first: %s)" % (len(f), ", ".join("r%03d" % s for s in f[:8])))

def e_lab16_m16():
    """Lab 16 home exercise 4 / part C 4: a program that kills M16 (B-type immediate bit 11 lost)"""
    d = os.path.join(W, "lab16c"); os.makedirs(d, exist_ok=True)
    body = ["# m16.s - kills mutant M16: a branch with offset 2048 (bit 11 of the B immediate set)",
            "        addi x1, x0, 1          # x1 = 1",
            "        beq  x0, x0, far        # offset +2048: bit 11 = 1, all other bits 0",
            "        addi x1, x0, 99         # flushed"]
    body += ["        nop"] * 510                                   # far = 12 + 4 * 510 = 0x804
    body += ["far:    addi x2, x0, 7          # address 0x804", "        sw   x2, 0(x0)          # M[0] = 7", "        sw   x1, 4(x0)          # M[4] = 1",
             "done:   beq  x0, x0, done"]
    open(d + "/prog.s", "w", newline="\n").write("\n".join(body) + "\n")
    log("lab16c", "== Lab 16 home exercise 4: program m16.s (branch offset +2048, target 0x804)")
    log("lab16c", sh([sys.executable, "tools/rvasm.py", d + "/prog.s", d + "/prog.hex"]) + "beq word: " + open(d + "/prog.hex").read().split()[1])
    log("lab16c", "golden model: " + sh([sys.executable, "tools/rvgold.py", d + "/prog.hex", d]).strip())
    r = system("lab16c_64", LIB + ["src/riscv.v", "src/top.v"], [d])
    log("lab16c", "correct processor, 64-word imem (target 0x804 aliases to word 1):\n" + r[d])
    # 1024-word instruction memory: copies of imem.v and tb_top.v
    big = copy_src("lab16c_big", [("imem.v", "reg [31:0] RAM [0:63];", "reg [31:0] RAM [0:1023];   // EXPERIMENT: 1024 words"),
                                  ("imem.v", "for (i = 0; i < 64; i = i + 1)", "for (i = 0; i < 1024; i = i + 1)"),
                                  ("imem.v", "assign rd = RAM[a[7:2]];", "assign rd = RAM[a[11:2]];")])
    t = open("tb/tb_top.v").read().replace("for (i = 0; i < 64; i = i + 1) dut.imem.RAM[i]", "for (i = 0; i < 1024; i = i + 1) dut.imem.RAM[i]")
    tbf = os.path.join(W, "lab16c_big", "tb_top_big.v"); open(tbf, "w", newline="\n").write(t)
    r = system("lab16c_big", files(big), [d], tbfile=tbf)
    log("lab16c", "correct processor, 1024-word imem:\n" + r[d])
    m = copy_src("lab16c_m16", [("extend.v", "instr[7], instr[30:25], instr[11:8], 1'b0", "1'b0, instr[30:25], instr[11:8], 1'b0")], base=big)
    r = system("lab16c_m16", files(m), [d], tbfile=tbf)
    log("lab16c", "mutant M16, 1024-word imem:\n" + r[d])

def e_lab18_mut():
    """Lab 18 check question 3: tb for the new decoder rows and two new mutants of the extension"""
    ext = copy_src("lab18", [], base="src")
    for f in ("maindec.v", "controller.v", "datapath.v", "riscv.v"): shutil.copy("ext/" + f, ext)
    progs = ["sim/ext_riscvtest", "sim/ext_t1_forward", "sim/ext_t2_lwstall", "sim/ext_t3_branch", "sim/ext_t4_bne", "sim/ext_t5_call"]
    log("lab18", "== Lab 18 check question 3: own decoder test of bne/jalr and two new mutants")
    log("lab18", unit("tb_decoders_ext", files(ext, ("riscv.v", "top.v", "datapath.v", "controller.v")), "sim/experiments/tb_decoders_ext.v"))
    r = system("lab18", files(ext), progs)
    log("lab18", "extended processor: " + "; ".join(last(r[p]).split(" :")[0] for p in progs))
    muts = [("X1", "bne treated as beq (funct3 ignored)", "controller.v"),
            ("X2", "jalr target = branch target (jalrmux missing)", "datapath.v")]
    cont = open(os.path.join(ext, "controller.v")).read()
    m = re.search(r"assign\s+PCSrcE\s*=.*;", cont)
    log("lab18", "controller line: " + m.group(0))
    for mid, desc, fn in muts:
        if mid == "X1":
            new = m.group(0).replace("(ZeroE ^ BneE)", "ZeroE") if "BneE" in m.group(0) else None
            old = m.group(0)
            if new is None or new == old:   # fall back: find the funct3 test
                raise SystemExit("cannot build X1 from: " + old)
            dd = copy_src("lab18_" + mid, [(fn, old, new)], base=ext)
        else:
            dd = copy_src("lab18_" + mid, [(fn, "mux2  #(32) jalrmux(BranchTargetE, {ALUResultE[31:1], 1'b0}, JalrE, PCTargetE);",
                                                 "assign PCTargetE = BranchTargetE;   // MUTANT X2")], base=ext)
        r = system("lab18_" + mid, files(dd), progs)
        killed = [p.split("/")[-1] for p in progs if "PASS" not in last(r[p])]
        log("lab18", "%s %-48s killed by: %s" % (mid, desc, ", ".join(killed) or "-- alive --"))

EXP = {"lab01": e_lab01_priority, "lab03": e_lab03_slt, "lab04": e_lab04_posedge, "lab05": e_lab05_tbctl,
       "lab12": e_lab12_nop, "lab14": e_lab14_x0, "lab16a": e_lab16_fwd, "lab16b": e_lab16_rs2,
       "lab16c": e_lab16_m16, "lab18": e_lab18_mut}

if __name__ == "__main__":
    os.makedirs(W, exist_ok=True)
    names = sys.argv[1:] or list(EXP)
    for n in names:
        EXP[n]()
        open("sim/experiments/exp_%s.log" % n, "w", newline="\n").write(LOG.get(n, ""))
        print(LOG.get(n, "").rstrip()); print()
