# ModelSim: test the VHDL counter of Experiment 6 (VHDL-2008 testbench)
#   in the sim folder:  do modelsim_vhdl.do
if {[file exists work]} { vdel -lib work -all }
vlib work
vcom -2008 ../rtl/bcd_counter_vhd.vhd ../tb/tb_bcd_vhd.vhd
vsim -voptargs=+acc work.tb
add wave -radix unsigned /tb/*
run -all
wave zoom full
