#!/bin/sh
# make_waves.sh - fresh VCD files for the report figures, each with its own processor version (run from lab8 folder)
cd "$(dirname "$0")/.." || exit 1
V=sim/waves/vcd; mkdir -p $V; R=rtl; T=tb
cp prog/*.dat prog/*_trace.tv extra/bonus.dat extra/bonus_trace.tv $V/
CPU="$R/mux2.v $R/adder.v $R/sl2.v $R/signext.v $R/flopenr.v $R/regfile.v $R/alu.v $R/aludec.v $R/maindec.v $R/controller.v $R/datapath.v $R/mips.v $R/imem.v $R/dmem.v $R/top.v"
EXT="$R/mux2.v $R/adder.v $R/sl2.v exp6/immext.v $R/flopenr.v $R/regfile.v $R/alu.v exp6/aludec.v exp6/maindec.v exp6/controller.v exp6/datapath.v exp6/mips.v $R/imem.v $R/dmem.v $R/top.v"
BON="$R/mux2.v $R/adder.v $R/sl2.v extra/immext.v $R/flopenr.v $R/regfile.v $R/alu.v extra/aludec.v extra/maindec.v extra/controller.v extra/datapath.v extra/mips.v $R/imem.v $R/dmem.v $R/top.v"
iverilog -g2005 -o $V/a.vvp $R/flopenr.v $R/adder.v $R/imem.v $R/fetch.v $T/tb_fetch.v && (cd $V && vvp -n a.vvp > /dev/null)
iverilog -g2005 -o $V/b.vvp -P tb_top.PROG=\"memfile\" $CPU $T/tb_top.v && (cd $V && vvp -n b.vvp | grep PASS)
iverilog -g2005 -o $V/c.vvp -P tb_top.PROG=\"test_ext\" $EXT $T/tb_top.v && (cd $V && vvp -n c.vvp | grep PASS)
iverilog -g2005 -o $V/d.vvp -P tb_top.PROG=\"bonus\" $BON $T/tb_top.v && (cd $V && vvp -n d.vvp | grep PASS)
python sim/plot_lab5.py .
