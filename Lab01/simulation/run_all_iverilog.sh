#!/bin/sh
# Runs every testbench with Icarus Verilog. Usage: sh run_all_iverilog.sh  (from the sim folder)
for tb in ../tb/tb_ex*.v; do
  name=$(basename "$tb" .v)
  iverilog -g2005 -o "$name.vvp" ../rtl/ex*.v "$tb" && vvp -n "$name.vvp" > "$name.log"
  grep RESULT "$name.log"
done
