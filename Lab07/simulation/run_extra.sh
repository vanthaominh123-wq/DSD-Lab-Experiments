#!/bin/bash
# run_extra.sh - Lab 7: own testbenches of the DE2-115 port, the exercises and the Lab 12 extension
#   (needs iverilog on PATH and a python3 command)
cd "$(dirname "$0")/.." || exit 1
S="src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/regfile.v src/alu.v src/aludec.v src/imem.v src/dmem.v src/hazard.v"
B="fpga/top_de2_115.v fpga/cpu_board.v fpga/mips_dbg.v fpga/datapath_dbg.v fpga/regfile_dbg.v fpga/dmem_dbg.v fpga/debounce.v fpga/hex7seg.v"
filt() { grep -v "VCD info\|\$finish\|readmem"; }
echo "---- tb_lab_tables (FPGA tables of Labs 0-4 on lab_demos)"
iverilog -g2005 -o sim/tb_lab_tables tb/tb_lab_tables.v fpga/lab_demos.v $S src/maindec.v && vvp -n sim/tb_lab_tables | filt > sim/logs/tb_lab_tables.log; tail -1 sim/logs/tb_lab_tables.log
echo "---- tb_top_de2_115 (DE2-115 top, 26 STEP presses, Table 13.3)"
iverilog -g2005 -o sim/tb_top_de2_115 tb/tb_top_de2_115.v $B $S src/maindec.v src/controller.v && vvp -n sim/tb_top_de2_115 | filt > sim/logs/tb_top_de2_115.log; tail -1 sim/logs/tb_top_de2_115.log
echo "---- tb_board_prog (DE2-115 top in run mode)"
python3 prog/mipsgold.py prog/t4_program.asm sim/t4_program > /dev/null
python3 prog/mipsgold.py sim/experiments/src/bne_test.asm sim/experiments/bne_test --ext > /dev/null
run() { n=$1; mf=$2; d=$3; c=$4; shift 4
  iverilog -g2005 -Ptb_board_prog.MF=\"$mf\" -o sim/$n tb/tb_board_prog.v $B $S "$@" && vvp -n sim/$n +dir=$d +cycles=$c | filt > sim/logs/$n.log
  echo "$n: $(tail -1 sim/logs/$n.log)"; }
python3 prog/mipsgold.py prog/mipstest.asm sim/mipstest > /dev/null
run tb_board_mipstest fpga/mipstest.hex sim/mipstest 30 src/maindec.v src/controller.v
run tb_board_t4 sim/t4_program/prog.hex sim/t4_program 110 src/maindec.v src/controller.v
run tb_board_bne sim/experiments/bne_test/prog.hex sim/experiments/bne_test 50 ext_bne/maindec.v ext_bne/controller.v
echo "---- exercises (sim/exercises.sh)"
bash sim/exercises.sh > sim/experiments/exercises.out 2>&1; grep -E "^==|PASS|FAIL" sim/experiments/exercises.out | grep -v "^F[0-9]\|^none" | head -60
echo "---- gate-level check of the Quartus netlist (needs quartus/simulation/modelsim/gl_ram.vo)"
for f in sim/gatelevel/gl_ram_before_fix.log sim/gatelevel/gl_ram_after_fix.log; do echo "$f: $(tail -1 $f)"; done
