#!/bin/bash
# exercises.sh - Lab 7 (pipelined MIPS): the "change the code and run again" exercises of Lab
#   Exercises 1-12, own programs and the Lab 12 extension. src/, steps/ and tb/ are never changed:
#   every modified file is a copy in sim/experiments/gen. Logs: sim/experiments/*.log
cd "$(dirname "$0")/.." || exit 1
X=sim/experiments; G=$X/gen; mkdir -p $G
ED="python3 $X/edit.py"
S="src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/regfile.v src/alu.v src/maindec.v src/aludec.v src/imem.v src/dmem.v"
F="src/datapath.v src/hazard.v src/mips.v src/controller.v src/top.v"
filt() { grep -v "VCD info\|\$finish\|^WARNING: .*readmemh"; }
swap() { echo "$S" | sed "s|src/$1|$2|"; }                     # file list with one module replaced
gold() { python3 prog/mipsgold.py $1 $2 $3 > /dev/null; }
sys()  { # $1 log, $2 program dir, $3 define, rest = files
         local log=$1 dir=$2 def=$3; shift 3
         iverilog -g2005 -D$def -o $G/sys tb/tb_lab.v "$@" && vvp -n $G/sys +dir=$dir +trace | filt > $X/$log.log
         echo "$log: $(grep -E '^(PASS|FAIL)' $X/$log.log | head -1)  $(grep -c '^ERROR' $X/$log.log) error lines"; }

echo "== Lab 1: flopenrc with clear tested before en"
$ED src/flopenrc.v $G/flopenrc_clearfirst.v "    else if (en)\n      if (clear) q <= 0;\n      else       q <= d;" "    else if (clear) q <= 0;\n    else if (en)    q <= d;"
iverilog -g2005 -o $G/f1 tb/tb_flops.v $(swap flopenrc.v $G/flopenrc_clearfirst.v) && vvp -n $G/f1 | filt > $X/ex1_flopenrc_clearfirst.log
grep -E "ERROR|FAIL|PASS" $X/ex1_flopenrc_clearfirst.log | head -3

echo "== Lab 2: signext replaced by zero extension"
$ED src/signext.v $G/signext_zero.v "  assign y = {{16{a[15]}}, a};" "  assign y = {16'b0, a};"
iverilog -g2005 -o $G/f2 tb/tb_misc.v $(swap signext.v $G/signext_zero.v) && vvp -n $G/f2 | filt > $X/ex2_signext_zero.log
grep -E "ERROR|FAIL|PASS|wrong|got" $X/ex2_signext_zero.log | head -6

echo "== Lab 3: slt without the overflow correction"
$ED src/alu.v $G/alu_noovf.v "      2'b11: y = {31'b0, sum[31] ^ v};" "      2'b11: y = {31'b0, sum[31]};"
iverilog -g2005 -o $G/f3 tb/tb_alu.v $(swap alu.v $G/alu_noovf.v) && vvp -n $G/f3 | filt > $X/ex3_alu_noovf.log
grep -E "ERROR|FAIL|PASS" $X/ex3_alu_noovf.log | head -4; echo "  failing vectors: $(grep -c "^FAIL f=" $X/ex3_alu_noovf.log)"

echo "== Lab 7: RegDst multiplexer inputs swapped"
$ED steps/lab07_execute/execute.v $G/execute_regdst.v "mux2 #(5)       wrmux(rtE, rdE, RegDstE, WriteRegE);" "mux2 #(5)       wrmux(rdE, rtE, RegDstE, WriteRegE);"
python3 prog/stage_expect.py lab7 prog/decode.asm sim/lab07 > /dev/null
iverilog -g2005 -o $G/f7 tb/tb_lab07_execute.v $S $G/execute_regdst.v && vvp -n $G/f7 | filt > $X/ex7_regdst_swap.log
grep -E "ERROR|FAIL|PASS|bad|mismatch" $X/ex7_regdst_swap.log | head -12

echo "== Lab 8: register file written with WriteRegE instead of WriteRegW"
$ED steps/lab08_memwb/datapath.v $G/datapath_l8_wrE.v "regfile     rf(clk, RegWriteW, rsD, rtD, WriteRegW, ResultW, RD1D, RD2D);" "regfile     rf(clk, RegWriteW, rsD, rtD, WriteRegE, ResultW, RD1D, RD2D);"
gold prog/nohazard.asm sim/nohazard
sys ex8_writerege sim/nohazard LAB8 $S src/controller.v src/top.v $G/datapath_l8_wrE.v steps/lab08_memwb/mips.v
grep "^ERROR" $X/ex8_writerege.log | head -3

echo "== Lab 9: forwarding priority reversed (Writeback before Memory)"
$ED steps/lab09_forward/hazard.v $G/hazard_l9_tmp.v \
  "    if      ((rsE != 0) & (rsE == WriteRegM) & RegWriteM) ForwardAE = 2'b10;\n    else if ((rsE != 0) & (rsE == WriteRegW) & RegWriteW) ForwardAE = 2'b01;" \
  "    if      ((rsE != 0) & (rsE == WriteRegW) & RegWriteW) ForwardAE = 2'b01;\n    else if ((rsE != 0) & (rsE == WriteRegM) & RegWriteM) ForwardAE = 2'b10;"
$ED $G/hazard_l9_tmp.v $G/hazard_l9_wfirst.v \
  "    if      ((rtE != 0) & (rtE == WriteRegM) & RegWriteM) ForwardBE = 2'b10;\n    else if ((rtE != 0) & (rtE == WriteRegW) & RegWriteW) ForwardBE = 2'b01;" \
  "    if      ((rtE != 0) & (rtE == WriteRegW) & RegWriteW) ForwardBE = 2'b01;\n    else if ((rtE != 0) & (rtE == WriteRegM) & RegWriteM) ForwardBE = 2'b10;"
gold prog/forward.asm sim/forward
sys ex9_priority_wfirst sim/forward LAB9 $S src/controller.v src/top.v steps/lab09_forward/datapath.v $G/hazard_l9_wfirst.v steps/lab09_forward/mips.v
grep -A1 "^ERROR" $X/ex9_priority_wfirst.log | head -4

echo "== Lab 10: loaduse.asm reordered by hand (check question 3)"
gold prog/loaduse.asm $X/loaduse;  gold $X/src/loaduse_reorder.asm $X/loaduse_reorder
sys ex10_loaduse_orig    $X/loaduse         LAB11 $S $F
sys ex10_loaduse_reorder $X/loaduse_reorder LAB11 $S $F
for d in loaduse loaduse_reorder; do echo "  $d: $(grep -m1 -o 'stalls=[0-9]*' $X/$d/trace.txt 2>/dev/null || head -c 200 $X/$d/summary.txt)"; done
diff <(sed 's/\r//' $X/loaduse/regs.tv) <(sed 's/\r//' $X/loaduse_reorder/regs.tv) > /dev/null && echo "  same final registers"

echo "== Lab 11: own program (sum 1..10)"
gold $X/src/myprog.asm $X/myprog
sys ex11_myprog $X/myprog LAB11 $S $F
cat $X/myprog/summary.txt

echo "== Lab 12 exercise 1: t5_f2f5.asm on the correct design"
gold $X/src/t5_f2f5.asm $X/t5_f2f5
sys ex12_t5_f2f5 $X/t5_f2f5 LAB11 $S $F
cat $X/t5_f2f5/summary.txt
echo "== Lab 12 exercises 1 + 2: fault injection with t5 and the new fault F10 (ForwardBD uses rsD)"
bash $X/lab12_faults_ext.sh > $X/ex12_faults_ext.log 2>&1; cat $X/ex12_faults_ext.log

echo "== Lab 12 exercise 3: bne"
gold $X/src/bne_test.asm $X/bne_test --ext; cat $X/bne_test/summary.txt
B="src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/regfile.v src/alu.v ext_bne/maindec.v src/aludec.v src/imem.v src/dmem.v src/datapath.v src/hazard.v src/mips.v ext_bne/controller.v src/top.v"
sys ex12_bne_on_original $X/bne_test LAB11 $S $F
sys ex12_bne_test        $X/bne_test LAB11 $B
for p in mipstest forward loaduse t1_forward t2_lwstall t3_branch t4_program; do
  gold prog/$p.asm sim/$p; sys ex12_bne_reg_$p sim/$p LAB11 $B; done
sys ex12_bne_reg_t5 $X/t5_f2f5 LAB11 $B
sys ex12_bne_reg_myprog $X/myprog LAB11 $B
echo "-- tb_decoders on the bne main decoder (bne is no longer an unsupported opcode)"
iverilog -g2005 -o $G/dec tb/tb_decoders.v $(swap maindec.v ext_bne/maindec.v) && vvp -n $G/dec | filt > $X/ex12_bne_tb_decoders.log; tail -2 $X/ex12_bne_tb_decoders.log
