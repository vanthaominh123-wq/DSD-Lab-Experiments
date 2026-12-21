# ModelSim: run the self-checking testbench tb_lab2.v (Experiments 1-5)
#   in the sim folder:  do modelsim_verilog.do
if {[file exists work]} { vdel -lib work -all }
vlib work
vlog -sv ../rtl/lab2_ex1.v ../rtl/lab2_ex2.v ../rtl/lab2_ex3.v ../rtl/lab2_ex4.v ../rtl/lab2_ex5.v ../tb/tb_lab2.v
vsim -voptargs=+acc work.tb_lab2
add wave /tb_lab2/*
run -all
