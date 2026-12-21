#!/bin/sh
# exercises.sh - the simulation exercises of Lab Exercises 1-10 (own additions)
#   every experiment uses a MODIFIED COPY in sim/experiments/; src/ and tb/ stay unchanged
#   logs: sim/experiments/<name>.log
cd "$(dirname "$0")" || exit 1           # = sim/
S=../src; T=../tb; X=experiments; G=$X/gen
mkdir -p $G
CORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v $S/mem.v"
CPU="$S/top.v $S/mips.v $S/controller.v $S/datapath.v"
run() { name=$1; shift; echo "==== $name"; iverilog -o $X/$name.vvp "$@" && vvp -n $X/$name.vvp 2>&1 | grep -v "VCD info\|finish called\|WARNING" | tee $X/$name.log | tail -${TAILN:-6}; }

# Lab 1 ex.1: tb_mux3 also checks s = 11 -> d2
run ex1_mux3_s11 $X/src/tb_mux3_s11.v $S/mux3.v
# Lab 1 ex.2: bug - d1 and d2 swapped in mux4
sed -e 's/2.b01: y = d1;/2'"'"'b01: y = d2;/' -e 's/2.b10: y = d2;/2'"'"'b10: y = d1;/' $S/mux4.v > $G/mux4_swap.v
TAILN=3 run ex1_mux4_swap $T/tb_mux4.v $G/mux4_swap.v

# Lab 2 check question: synchronous reset
run ex2_flopenr_sync $T/tb_flopenr.v $X/src/flopenr_sync.v

# Lab 3 ex.1: three slt-with-overflow vectors added to alu.tv
cp $T/alu.tv $G/alu_ovf.tv
cat >> $G/alu_ovf.tv <<'V'
7_80000001_7FFFFFFF_00000001_0
7_7FFFFFFF_80000001_00000000_1
7_C0000000_40000001_00000001_0
V
cp $G/alu_ovf.tv alu.tv
TAILN=5 run ex3_alu_ovf_vectors $T/tb_alu.v $S/alu.v
# Lab 3 ex.2: remove ^ ovf (mutant M7)
sed 's/sum\[31\] ^ ovf/sum[31]/' $S/alu.v > $G/alu_noovf.v
TAILN=8 run ex3_alu_no_ovf $T/tb_alu.v $G/alu_noovf.v
cp $T/alu.tv alu.tv                      # restore the original vectors

# Lab 6 ex.1 + ex.2: PCEn = 1, IRWrite = 0 in one cycle; ALUResult displayed
TAILN=10 run ex6_fetch_skip $X/src/tb_dp_fetch_ex.v $S/dp_fetch.v $CORE

# Lab 7 ex.2: slt $8, $7, $2 added, loop count 9
python -I ../prog/asm.py $X/src/rtype_slt.asm $X/rtype_slt | tee $X/rtype_slt_asm.log
sed -e 's#../prog/rtype/#experiments/rtype_slt/#g' -e 's/n < 8; n = n + 1) run_instruction;/n < 9; n = n + 1) run_instruction;/' \
    -e 's/k < 8; k = k + 1)/k < 9; k = k + 1)/' \
    -e 's/registers: \$2=%0d/registers: $8=%0d $2=%0d/' -e 's/\$signed(dut.rf.rf\[7\]));/$signed(dut.rf.rf[7]));/' \
    -e 's/(dut.rf.rf\[2\], dut.rf.rf\[3\],/(dut.rf.rf[8], dut.rf.rf[2], dut.rf.rf[3],/' \
    -e 's/dp_rtype.vcd/experiments\/dp_rtype_slt.vcd/' $T/tb_dp_rtype.v > $G/tb_dp_rtype_slt.v
sed -i 's/\$display("registers: \$8=%0d \$2=%0d \$3=%0d \$4=%0d \$5=%0d \$6=%0d \$7=%0d", dut.rf.rf\[2\], dut.rf.rf\[3\],/$display("registers: $8=%0d $2=%0d $3=%0d $4=%0d $5=%0d $6=%0d $7=%0d", dut.rf.rf[8], dut.rf.rf[2], dut.rf.rf[3],/' $G/tb_dp_rtype_slt.v
TAILN=6 run ex7_rtype_slt -I $T $G/tb_dp_rtype_slt.v $S/dp_rtype.v $CORE
# Lab 7 ex.3: S7 applied instead of S10 for addi
sed -e 's/step(S10_ADDIWB, "S10");/step(S7_ALUWB, "S7*");/' -e 's/dp_rtype.vcd/experiments\/dp_rtype_s7.vcd/' $T/tb_dp_rtype.v > $G/tb_dp_rtype_s7.v
TAILN=40 run ex7_addi_with_s7 -I $T $G/tb_dp_rtype_s7.v $S/dp_rtype.v $CORE

# Lab 8 ex.1: PCSrc of S8 = 00
mkdir -p $G/inc_pcsrc
sed 's/S8_BRANCH  = 15.b000011000_00_01_01/S8_BRANCH  = 15'"'"'b000011000_00_00_01/' $T/ctrl_words.vh > $G/inc_pcsrc/ctrl_words.vh
sed 's/dp_full.vcd/experiments\/dp_full_pcsrc.vcd/' $T/tb_dp_full.v > $G/tb_dp_full_pcsrc.v
TAILN=14 run ex8_s8_pcsrc00 -I $G/inc_pcsrc $G/tb_dp_full_pcsrc.v $S/datapath.v $CORE
# Lab 8 ex.2: PCEn = PCWrite only (Branch ignored)
sed -e 's/assign pcen = cw\[14\] | (cw\[9\] & zero);/assign pcen = cw[14];   \/\/ EXPERIMENT: Branch ignored/' \
    -e 's/dp_full.vcd/experiments\/dp_full_nobranch.vcd/' $T/tb_dp_full.v > $G/tb_dp_full_nobranch.v
TAILN=12 run ex8_pcen_pcwrite_only -I $T $G/tb_dp_full_nobranch.v $S/datapath.v $CORE

# Lab 9 ex.1: bug MEMADR: nextstate = MEMRD
sed 's/MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;/MEMADR:  nextstate = MEMRD;   \/\/ BUG/' $S/maindec.v > $G/maindec_memadr_bug.v
TAILN=12 run ex9_memadr_bug $T/tb_maindec.v $G/maindec_memadr_bug.v
# Lab 9 ex.2: one-hot state encoding
TAILN=8 run ex9_onehot_maindec $T/tb_maindec.v $X/src/maindec_onehot.v
TAILN=3 run ex9_onehot_controller $T/tb_controller.v $S/controller.v $X/src/maindec_onehot.v $S/aludec.v
TAILN=5 run ex9_onehot_top $T/tb_top.v $T/mips_monitor.v $CPU $X/src/maindec_onehot.v $CORE

# Lab 10 B4: injected bugs
TAILN=10 run ex10_bug1_maindec $T/tb_top.v $T/mips_monitor.v $CPU ../bug/maindec_bug1.v $CORE
TAILN=12 run ex10_bug2_datapath $T/tb_top.v $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v $S/maindec.v ../bug/datapath_bug2.v $CORE
# Lab 10 B3: coverage report of the typical program
iverilog -o $X/tb_top_cov.vvp $T/tb_top.v $T/mips_monitor.v $CPU $S/maindec.v $CORE && \
  vvp -n $X/tb_top_cov.vvp +cov | grep -v "VCD info\|finish called\|WARNING" | tee $X/ex10_tb_top_cov.log
# Lab 10 ex.2 + ex.3: own program (sum loop), CPI
python -I ../prog/asm.py $X/src/myprog.asm $X/myprog | tee $X/myprog_asm.log
( cd $X/myprog && iverilog -o tb_top.vvp ../../$T/tb_top.v ../../$T/mips_monitor.v \
    $(for f in $CPU $S/maindec.v $CORE; do printf "../../%s " $f; done) && \
  vvp -n tb_top.vvp +cov | grep -v "VCD info\|finish called\|WARNING" ) | tee $X/ex10_myprog.log
for p in rtype memtest fpga; do
  python -I ../prog/asm.py ../prog/$p.asm $G/asm_$p > /dev/null
  printf "%-8s " $p; python -I ../prog/asm.py ../prog/$p.asm $G/asm_$p
done | tee $X/cpi_programs.log
