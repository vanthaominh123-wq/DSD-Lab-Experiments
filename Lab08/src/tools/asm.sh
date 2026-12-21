#!/bin/sh
# asm.sh prog.s out.hex : assemble an RV32I program and write one 32-bit word per line
set -e
# Lab 8 report: fall back to the own assembler tools/rvasm.py when the riscv64 binutils are missing
if ! command -v riscv64-unknown-elf-as >/dev/null 2>&1; then
  exec python3 "$(dirname "$0")/rvasm.py" "$1" "$2"
fi
T=$(mktemp -d)
riscv64-unknown-elf-as -march=rv32i -mabi=ilp32 -o $T/p.o "$1"
riscv64-unknown-elf-ld -m elf32lriscv -Ttext=0 -e 0 -o $T/p.elf $T/p.o
riscv64-unknown-elf-objcopy -O binary -j .text $T/p.elf $T/p.bin
python3 -c "
import struct,sys
b=open('$T/p.bin','rb').read()
open(sys.argv[1],'w').write(''.join('%08x\n'%w for w in struct.unpack('<%dI'%(len(b)//4),b)))" "$2"
rm -rf $T
