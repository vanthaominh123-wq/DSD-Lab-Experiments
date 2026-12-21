#!/bin/sh
# run_extra.sh - every OWN check of the Lab 8 report (run after run_all.sh, from any folder)
#   1. DE2-115 lab tops (tb_lab_tables)       2. DE2-115 processor top in step mode (tb_top_de2_115)
#   3. DE2-115 top in run mode with 6 programs + negative control (tb_board_prog)
#   4. lint of the own Verilog (iverilog -Wall) 5. code-change experiments (sim/experiments/exp.py)
#   6. VCD files, traces and figures (make_waves.sh, plot_lab8.py, diagrams8.py)
cd "$(dirname "$0")/.." || exit 1
mkdir -p sim/logs
filt() { grep -v "VCD info\|readmem\|\$finish\|finish called"; }
LIBF=$(ls src/*.v | grep -v "src/\(riscv\|top\|regfile\|dmem\|datapath\|imem\)\.v")
LIBX=$(echo $LIBF | tr ' ' '\n' | grep -v "src/\(maindec\|controller\)\.v")
COM="fpga/top_de2_115.v fpga/cpu_board.v fpga/imem_rom.v fpga/debounce.v fpga/hex7seg.v fpga/regfile_dbg.v fpga/dmem_dbg.v"
BASE="fpga/datapath_dbg.v fpga/riscv_dbg.v $LIBF"
EXT="fpga_ext/datapath_dbg.v fpga_ext/riscv_dbg.v ext/maindec.v ext/controller.v $LIBX"
LAB="fpga/top_de2_115_lab.v fpga/lab_demos.v fpga/debounce.v fpga/hex7seg.v src/flopenrc.v src/floprc.v src/extend.v src/alu.v src/maindec.v src/aludec.v"

echo "=== 1. tb_lab_tables"
rm -f sim/tb_lab_tables
iverilog -g2005 -o sim/tb_lab_tables tb/tb_lab_tables.v $LAB && vvp -n sim/tb_lab_tables | filt > sim/logs/tb_lab_tables.log
tail -1 sim/logs/tb_lab_tables.log

echo "=== 2. tb_top_de2_115 (step mode, 27 presses)"
python3 tools/board_files.py steps logs/tb_board.log sim/board_steps.hex
rm -f sim/tb_top_de2_115
iverilog -g2005 -o sim/tb_top_de2_115 tb/tb_top_de2_115.v $COM $BASE && vvp -n sim/tb_top_de2_115 | filt > sim/logs/tb_top_de2_115.log
tail -1 sim/logs/tb_top_de2_115.log

echo "=== 3. tb_board_prog (run mode)"
board() { name=$1; prog=$2; cyc=$3; cpu=$4; d=sim/$prog
  python3 tools/pad64.py $d/prog.hex $d/prog64.hex
  python3 tools/board_files.py final $d/final.txt $d/board_final.hex
  rm -f sim/tb_board_$name
  iverilog -g2005 -Ptb_board_prog.MF=\"$d/prog64.hex\" -o sim/tb_board_$name tb/tb_board_prog.v $COM $cpu &&
  vvp -n sim/tb_board_$name +final=$d/board_final.hex +cycles=$cyc | filt > sim/logs/tb_board_$name.log
  echo "$name: $(tail -1 sim/logs/tb_board_$name.log)"; }
board riscvtest       riscvtest    30 "$BASE"
board t1_forward      t1_forward   24 "$BASE"
board t2_lwstall      t2_lwstall   34 "$BASE"
board t3_branch       t3_branch    56 "$BASE"
board ext_t4_bne      ext_t4_bne   64 "$EXT"
board ext_t5_call     ext_t5_call  76 "$EXT"
board t5_call_on_base ext_t5_call  76 "$BASE"
echo "(t5_call_on_base is the negative control: the base processor has no jalr, FAIL expected)"

echo "=== 4. lint (iverilog -Wall) of the own tops"
iverilog -g2005 -Wall -o /dev/null -s top_de2_115 $COM $BASE 2>&1 | grep -v "readmem\|timescale\|inherit" | head -20
iverilog -g2005 -Wall -o /dev/null -s top_de2_115 $COM $EXT 2>&1 | grep -v "readmem\|timescale\|inherit" | head -20
iverilog -g2005 -Wall -o /dev/null -s top_de2_115_lab $LAB 2>&1 | grep -v "readmem\|timescale\|inherit" | head -20
echo "lint done"

echo "=== 5. experiments"
python3 sim/experiments/exp.py

echo "=== 6. waves and figures"
sh sim/make_waves.sh
python3 sim/plot_lab8.py .
python3 sim/diagrams8.py .
