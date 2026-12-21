#!/bin/sh
# make_waves.sh - VCDs for the report figures that run_lab.sh does not write
#   (ori processor running ori_test, and the datapath bug 2) -> sim/waves/vcd
cd "$(dirname "$0")" || exit 1
S=../src; T=../tb; X=../ext_ori; V=waves/vcd
BASE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/regfile.v $S/mem.v"
one() { name=$1; pd=$2; shift 2
  mkdir -p $V/$name; cp $pd/memfile.dat $pd/cpu_expected.tv $pd/cpu_regs.tv $pd/cpu_mem.tv $V/$name/
  ( cd $V/$name && iverilog -o w.vvp $(for f in "$@"; do printf "../../../%s " $f; done) && vvp -n w.vvp > out.log 2>&1; mv wave.vcd ../$name.vcd )
  tail -1 $V/$name/out.log; }
one ori $X/prog_ori $T/tb_top.v waves/dump_tb_top.v $X/mips_monitor_ori.v $S/top.v $X/mips.v $X/controller.v $X/maindec.v $X/aludec.v $X/datapath.v $X/mux5.v $BASE
one bug2 ../prog/main $T/tb_top.v waves/dump_tb_top.v $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/aludec.v ../bug/datapath_bug2.v $BASE
