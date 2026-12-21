#!/usr/bin/env python3
"""board_files.py - expected-value files for the own DE2-115 testbenches (Lab 8 report)

  board_files.py steps  logs/tb_board.log  out.hex   27 rows of the reference board table:
        {cycles[7:0], PCF[31:0], InstrD[31:0], hz[6:0] padded to 8, MemW, done padded to 8} per line
  board_files.py final  sim/<prog>/final.txt out.hex  final state of the golden model for tb_board_prog:
        {kind[3:0] (1 = register, 2 = memory word), index[11:0], value[31:0]} per line;
        all 31 registers (0 if not listed) and the listed memory words below address 128
"""
import re, sys
mode, src, out = sys.argv[1:4]
lines = []
if mode == "steps":
    for l in open(src):
        m = re.match(r"\s*(\d+)\s+\|\s+(\d+)\s+([0-9a-f]{8}) ([0-9a-f]{8}) \|\s+(\d\d)\s+(\d\d)\s+(\d)\s+(\d)\s+(\d)\s+\|\s+(\d)\s+(\d)", l)
        if m:
            p, cyc, pc, ins, fae, fbe, fle, fld, std, mw, dn = m.groups()
            hz = int(fae + fbe + fle + fld + std, 2)
            lines.append("%02x%s%s%02x%02x" % (int(cyc), pc, ins, hz, int(mw) * 2 + int(dn)))
    assert len(lines) == 27, len(lines)
else:
    regs, mem = {i: 0 for i in range(1, 32)}, {}
    for l in open(src):
        m = re.match(r"x(\d+)\s*= ([0-9A-F]{8})", l)
        if m: regs[int(m.group(1))] = int(m.group(2), 16)
        m = re.match(r"M\[(\d+)\] = ([0-9A-F]{8})", l)
        if m and int(m.group(1)) < 128: mem[int(m.group(1)) // 4] = int(m.group(2), 16)
    lines = ["1%03x%08x" % (i, v) for i, v in regs.items()] + ["2%03x%08x" % (a, v) for a, v in sorted(mem.items())]
open(out, "w").write("\n".join(lines) + "\n")
print("%s: %d lines" % (out, len(lines)))
