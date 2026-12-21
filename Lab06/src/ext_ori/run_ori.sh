#!/bin/sh
# run_ori.sh - Lab 12 verification of the ori extension (run from ext_ori/)
cd "$(dirname "$0")" || exit 1
S=../src; T=../tb; L=logs
mkdir -p $L
BASE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/regfile.v $S/mem.v"
EXT="mux5.v"
filt() { grep -v "VCD info\|finish called\|WARNING"; }
echo "==== unit: tb_maindec_ori"
iverilog -o $L/tb_maindec_ori.vvp tb_maindec_ori.v maindec.v && vvp -n $L/tb_maindec_ori.vvp | filt | tee $L/tb_maindec_ori.log
# tb_top on one program: topcheck <name> <progdir> <maindec> <aludec> <datapath>
topcheck() {
  name=$1; pd=$2; md=$3; ad=$4; dp=$5
  mkdir -p $L/run_$name; cp $pd/memfile.dat $pd/cpu_expected.tv $pd/cpu_regs.tv $pd/cpu_mem.tv $L/run_$name/
  ( cd $L/run_$name && iverilog -o tb.vvp ../../$T/tb_top.v ../../mips_monitor_ori.v ../../$S/top.v ../../mips.v \
      ../../controller.v ../../$md ../../$ad ../../$dp ../../$EXT \
      $(for f in $BASE; do printf "../../%s " $f; done) && vvp -n tb.vvp +cov | filt ) > $L/$name.log 2>&1
  printf "%-22s " $name; tail -1 $L/$name.log
}
echo "==== tb_top +cov on the ori processor"
python -I asm_ori.py ori_test.asm prog_ori > $L/asm_ori.log
cat $L/asm_ori.log
topcheck ori_test prog_ori maindec.v aludec.v datapath.v
echo "==== regression: old programs on the ori processor"
topcheck reg_main ../prog/main maindec.v aludec.v datapath.v
topcheck reg_rtype ../prog/rtype maindec.v aludec.v datapath.v
topcheck reg_memtest ../prog/memtest maindec.v aludec.v datapath.v
topcheck reg_fpga ../prog/fpga maindec.v aludec.v datapath.v
topcheck reg_myprog ../sim/experiments/myprog maindec.v aludec.v datapath.v
echo "==== mutation testing (3 + 1 bugs in the new logic)"
topcheck m1_signext   prog_ori maindec.v aludec.v mut/datapath_m1.v
topcheck m2_aluop_add prog_ori mut/maindec_m2.v aludec.v datapath.v
topcheck m3_regdst    prog_ori mut/maindec_m3.v aludec.v datapath.v
topcheck m4_aludec    prog_ori maindec.v mut/aludec_m4.v datapath.v
iverilog -o $L/tbm_m2.vvp tb_maindec_ori.v mut/maindec_m2.v && printf "%-22s " "m2 in tb_maindec_ori" && vvp -n $L/tbm_m2.vvp | filt | tail -1
iverilog -o $L/tbm_m3.vvp tb_maindec_ori.v mut/maindec_m3.v && printf "%-22s " "m3 in tb_maindec_ori" && vvp -n $L/tbm_m3.vvp | filt | tail -1
