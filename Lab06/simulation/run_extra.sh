#!/bin/sh
# run_extra.sh - own additions (run after ../run_lab.sh all):
#   board-table testbenches (Labs 0-5, 9, 11, memtest, ori), the exercises, Lab 12
cd "$(dirname "$0")" || exit 1
S=../src; F=../fpga; X=../ext_ori
filt() { grep -v "VCD info\|finish called\|WARNING"; }
echo "---- tb_lab_tables (Labs 0-5, 9)"
iverilog -o tb_lab_tables.vvp ../tb/tb_lab_tables.v $F/lab_demos.v $S/mux4.v $S/flopenr.v $S/alu.v $S/regfile.v $S/mem.v $S/maindec.v && \
  vvp -n tb_lab_tables.vvp | filt > logs/tb_lab_tables.log; tail -1 logs/tb_lab_tables.log
B="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/regfile.v $S/mem.v $F/cpu_board.v $F/regfile_dbg.v $F/mem_dbg.v $F/debounce.v"
for v in base memtest ori; do
  case $v in
    base)    D="";         n=tb_board_lab6;         SRC="$F/mips_dbg.v $F/datapath_dbg.v $S/maindec.v $S/aludec.v" ;;
    memtest) D="-DMEMTEST"; n=tb_board_lab6_memtest; SRC="$F/mips_dbg.v $F/datapath_dbg.v $S/maindec.v $S/aludec.v" ;;
    ori)     D="-DORI";     n=tb_board_lab6_ori;     SRC="$X/mips_dbg.v $X/datapath_dbg.v $X/maindec.v $X/aludec.v $X/mux5.v" ;;
  esac
  echo "---- $n"
  iverilog $D -o $n.vvp ../tb/tb_board_lab6.v $SRC $B && vvp -n $n.vvp | filt > logs/$n.log; tail -1 logs/$n.log
done
echo "---- exercises (sim/experiments)"
sh exercises.sh > experiments/exercises.out 2>&1; grep -c "" experiments/exercises.out
echo "---- Lab 12: ext_ori/run_ori.sh"
sh $X/run_ori.sh > $X/logs/run_ori.out 2>&1; grep -E "PASS|FAIL" $X/logs/run_ori.out
echo "---- Lab 11 advanced: clock enable (ext_ce)"
E=../ext_ce
CE="$E/cpu_board_ce.v $E/mips_dbg_ce.v $E/datapath_dbg_ce.v $E/regfile_dbg_ce.v $E/mem_dbg_ce.v $E/maindec_ce.v $E/flopr_ce.v $E/flopenr_ce.v $F/debounce.v $S/aludec.v $S/alu.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v"
iverilog -o tb_board_lab6_ce.vvp $E/tb_board_lab6_ce.v $CE && vvp -n tb_board_lab6_ce.vvp | filt > logs/tb_board_lab6_ce.log; tail -1 logs/tb_board_lab6_ce.log
iverilog -DMEMTEST -o tb_board_lab6_ce_memtest.vvp $E/tb_board_lab6_ce.v $CE && vvp -n tb_board_lab6_ce_memtest.vvp | filt > logs/tb_board_lab6_ce_memtest.log; tail -1 logs/tb_board_lab6_ce_memtest.log
