#!/usr/bin/env python3
"""rvasm.py - small two-pass RV32I assembler for the test programs of this lab (own tool, Lab 8 report)

usage:  python3 tools/rvasm.py prog.s out.hex

Written because the riscv64-unknown-elf binutils are not installed on the lab PC; tools/asm.sh
uses it automatically when riscv64-unknown-elf-as is missing.  Output format is the same as
asm.sh: one 32-bit word per line, lower-case hex, address 0 first.

Supported: add sub and or slt xor sll srl sra sltu, addi andi ori slti xori sltiu,
lw sw, beq bne blt bge bltu bgeu, jal (rd, label | label), jalr (rd, imm(rs1) | rd, rs1, imm),
lui auipc, nop, j label, mv, li (12-bit), labels, x0..x31 and ABI names, # comments,
decimal / 0x hex / negative immediates, .text / .globl ignored, .word.
"""
import re, sys

ABI = "zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5 a6 a7 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6".split()
REG = {**{"x%d" % i: i for i in range(32)}, **{n: i for i, n in enumerate(ABI)}, "fp": 8}
R = {"add": (0, 0), "sub": (0, 0x20), "sll": (1, 0), "slt": (2, 0), "sltu": (3, 0), "xor": (4, 0),
     "srl": (5, 0), "sra": (5, 0x20), "or": (6, 0), "and": (7, 0)}
I = {"addi": 0, "slti": 2, "sltiu": 3, "xori": 4, "ori": 6, "andi": 7}
B = {"beq": 0, "bne": 1, "blt": 4, "bge": 5, "bltu": 6, "bgeu": 7}

class AsmError(Exception): pass

def reg(t):
    t = t.strip().lower()
    if t not in REG: raise AsmError("bad register '%s'" % t)
    return REG[t]

def num(t, labels=None, pc=None):
    t = t.strip()
    if labels is not None and t in labels: return labels[t] - pc
    try: return int(t, 0)
    except ValueError: raise AsmError("bad immediate or unknown label '%s'" % t)

def chk(v, bits, what):
    if not -(1 << (bits - 1)) <= v < (1 << (bits - 1)): raise AsmError("%s %d out of range" % (what, v))
    return v & ((1 << bits) - 1)

def memop(t):
    m = re.fullmatch(r"\s*(-?\w+)?\s*\(\s*(\w+)\s*\)\s*", t)
    if not m: raise AsmError("bad memory operand '%s'" % t)
    return num(m.group(1) or "0"), reg(m.group(2))

def enc_r(f3, f7, rd, rs1, rs2): return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | 0x33
def enc_i(op, f3, rd, rs1, imm): return (chk(imm, 12, "I-immediate") << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | op
def enc_s(f3, rs1, rs2, imm):
    v = chk(imm, 12, "S-immediate")
    return ((v >> 5) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | ((v & 31) << 7) | 0x23
def enc_b(f3, rs1, rs2, off):
    if off & 1: raise AsmError("odd branch offset")
    v = chk(off, 13, "branch offset")
    return (((v >> 12) & 1) << 31) | (((v >> 5) & 63) << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | \
           (((v >> 1) & 15) << 8) | (((v >> 11) & 1) << 7) | 0x63
def enc_j(rd, off):
    if off & 1: raise AsmError("odd jump offset")
    v = chk(off, 21, "jump offset")
    return (((v >> 20) & 1) << 31) | (((v >> 1) & 1023) << 21) | (((v >> 11) & 1) << 20) | \
           (((v >> 12) & 255) << 12) | (rd << 7) | 0x6F

def parse(src):
    """-> list of (line number, mnemonic, operands), labels"""
    items, labels, pc = [], {}, 0
    for n, line in enumerate(src.splitlines(), 1):
        line = line.split("#")[0].strip()
        while True:
            m = re.match(r"([A-Za-z_.$][\w.$]*)\s*:\s*(.*)", line)
            if not m: break
            if m.group(1) in labels: raise AsmError("line %d: label '%s' defined twice" % (n, m.group(1)))
            labels[m.group(1)] = pc; line = m.group(2).strip()
        if not line: continue
        parts = line.split(None, 1)
        mn = parts[0].lower(); ops = [o.strip() for o in parts[1].split(",")] if len(parts) > 1 else []
        if mn in (".text", ".globl", ".global", ".section", ".align", ".option"): continue
        items.append((n, mn, ops, pc)); pc += 4
    return items, labels

def assemble(src):
    items, labels = parse(src)
    words = []
    for n, mn, o, pc in items:
        try:
            if mn in R and len(o) == 3: w = enc_r(R[mn][0], R[mn][1], reg(o[0]), reg(o[1]), reg(o[2]))
            elif mn in I and len(o) == 3: w = enc_i(0x13, I[mn], reg(o[0]), reg(o[1]), num(o[2]))
            elif mn in ("slli", "srli", "srai") and len(o) == 3:
                sh = num(o[2])
                if not 0 <= sh < 32: raise AsmError("shift amount out of range")
                w = enc_i(0x13, 1 if mn == "slli" else 5, reg(o[0]), reg(o[1]), sh | (0x400 if mn == "srai" else 0))
            elif mn == "lw" and len(o) == 2: imm, rs1 = memop(o[1]); w = enc_i(0x03, 2, reg(o[0]), rs1, imm)
            elif mn == "sw" and len(o) == 2: imm, rs1 = memop(o[1]); w = enc_s(2, rs1, reg(o[0]), imm)
            elif mn in B and len(o) == 3: w = enc_b(B[mn], reg(o[0]), reg(o[1]), num(o[2], labels, pc))
            elif mn == "jal" and len(o) == 2: w = enc_j(reg(o[0]), num(o[1], labels, pc))
            elif mn == "jal" and len(o) == 1: w = enc_j(1, num(o[0], labels, pc))
            elif mn == "j" and len(o) == 1: w = enc_j(0, num(o[0], labels, pc))
            elif mn == "jalr" and len(o) == 2: imm, rs1 = memop(o[1]); w = enc_i(0x67, 0, reg(o[0]), rs1, imm)
            elif mn == "jalr" and len(o) == 3: w = enc_i(0x67, 0, reg(o[0]), reg(o[1]), num(o[2]))
            elif mn == "jr" and len(o) == 1: w = enc_i(0x67, 0, 0, reg(o[0]), 0)
            elif mn == "ret" and not o: w = enc_i(0x67, 0, 0, 1, 0)
            elif mn in ("lui", "auipc") and len(o) == 2:
                v = num(o[1])
                if not 0 <= v < (1 << 20): raise AsmError("U-immediate out of range")
                w = (v << 12) | (reg(o[0]) << 7) | (0x37 if mn == "lui" else 0x17)
            elif mn == "nop" and not o: w = 0x00000013
            elif mn == "mv" and len(o) == 2: w = enc_i(0x13, 0, reg(o[0]), reg(o[1]), 0)
            elif mn == "li" and len(o) == 2: w = enc_i(0x13, 0, reg(o[0]), 0, num(o[1]))
            elif mn == ".word" and len(o) == 1: w = num(o[0]) & 0xFFFFFFFF
            else: raise AsmError("unknown instruction or wrong operands: %s %s" % (mn, ", ".join(o)))
        except AsmError as e:
            raise AsmError("line %d: %s" % (n, e))
        words.append(w)
    return words

if __name__ == "__main__":
    if len(sys.argv) != 3: raise SystemExit(__doc__)
    try: words = assemble(open(sys.argv[1]).read())
    except AsmError as e: raise SystemExit("rvasm: %s: %s" % (sys.argv[1], e))
    open(sys.argv[2], "w").write("".join("%08x\n" % w for w in words))
