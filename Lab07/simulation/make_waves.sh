#!/bin/bash
# make_waves.sh - VCD files for the report figures, each from the processor of its own lab
#   (sim/<prog>/wave.vcd is overwritten by every run of that program, so the figures use copies)
cd "$(dirname "$0")/.." || exit 1
V=sim/waves/vcd; mkdir -p $V
S="src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/regfile.v src/alu.v src/maindec.v src/aludec.v src/imem.v src/dmem.v src/controller.v src/top.v"
one() { # $1 name, $2 define, $3 asm, rest = files
  local n=$1 d=$2 a=$3; shift 3
  python3 prog/mipsgold.py $a $V/$n > /dev/null
  iverilog -g2005 -D$d -o $V/$n/sim tb/tb_lab.v $S "$@" && vvp -n $V/$n/sim +dir=$V/$n | grep -E "^(PASS|FAIL)" | sed "s/^/$n: /"; }
one l8_nohazard LAB8  prog/nohazard.asm steps/lab08_memwb/datapath.v steps/lab08_memwb/mips.v
one l8_forward  LAB8  prog/forward.asm  steps/lab08_memwb/datapath.v steps/lab08_memwb/mips.v
one l9_forward  LAB9  prog/forward.asm  steps/lab09_forward/datapath.v steps/lab09_forward/hazard.v steps/lab09_forward/mips.v
one l10_loaduse LAB10 prog/loaduse.asm  steps/lab10_stall/datapath.v steps/lab10_stall/hazard.v steps/lab10_stall/mips.v
one l11_mipstest LAB11 prog/mipstest.asm src/datapath.v src/hazard.v src/mips.v
one l11_myprog  LAB11 sim/experiments/src/myprog.asm src/datapath.v src/hazard.v src/mips.v
python3 prog/mipsgold.py sim/experiments/src/bne_test.asm $V/l12_bne --ext > /dev/null
B=$(echo "$S" | sed "s|src/maindec.v|ext_bne/maindec.v|; s|src/controller.v|ext_bne/controller.v|")
iverilog -g2005 -DLAB11 -o $V/l12_bne/sim tb/tb_lab.v $B src/datapath.v src/hazard.v src/mips.v && vvp -n $V/l12_bne/sim +dir=$V/l12_bne | grep -E "^(PASS|FAIL)" | sed "s/^/l12_bne: /"
