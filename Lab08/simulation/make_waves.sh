#!/bin/sh
# make_waves.sh - VCD files and pipeline traces for the figures of the Lab 8 report (own script)
#   needs the executables of run_all.sh (sim/tb_step6 ... sim/tb_top, sim/tb_ext) and of run_extra.sh
cd "$(dirname "$0")/.." || exit 1
V=sim/waves/vcd; T=sim/waves/trace; mkdir -p $V $T
for f in tb_flops tb_regfile tb_controller tb_mem tb_step1 tb_step2 tb_step3 tb_step4 tb_step5 tb_board; do
  cp logs/$f.vcd $V/$f.vcd
done
w() { exe=$1; dir=$2; name=$3
  vvp -n sim/$exe +dir=sim/$dir +vcd +trace | grep -v "VCD info\|readmem\|finish" > $T/$name.txt
  cp sim/$dir/wave.vcd $V/$name.vcd; echo "$name: $(grep -E '^(PASS|FAIL)' $T/$name.txt)"; }
w tb_step6 riscvtest_nops s6_nops
w tb_step6 riscvtest      s6_riscvtest
w tb_step7 riscvtest_fwd  s7_fwd
w tb_step7 t1_forward     s7_t1
w tb_step7 riscvtest_br   s7_br
w tb_step8 t2_lwstall     s8_t2
w tb_step8 riscvtest      s8_riscvtest
w tb_top   riscvtest      top_riscvtest
w tb_top   t3_branch      top_t3
w tb_ext   ext_t5_call    ext_t5
w tb_top   riscvtest      top_riscvtest            # leave sim/riscvtest/wave.vcd as the complete processor
cp sim/tb_top_de2_115.vcd $V/board_de2_115.vcd
