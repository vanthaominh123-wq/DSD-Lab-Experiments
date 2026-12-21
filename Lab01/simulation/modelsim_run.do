# ModelSim (Intel FPGA Starter Edition) script.
# In ModelSim: File > Change Directory... -> chon thu muc sim, roi go:
#     do modelsim_run.do tb_ex3_full_adder
# (thay ten testbench: tb_ex1_allgates, tb_ex2_half_adder, tb_ex3_full_adder,
#  tb_ex4_ripple_adder, tb_ex5_mux21, tb_ex6_mux41, tb_ex7_mux161, tb_lab1_top)
if {$argc < 1} { set tb tb_ex1_allgates } else { set tb $1 }
if {[file exists work]} { vdel -lib work -all }
vlib work
vlog ../rtl/*.v ../tb/$tb.v
vsim -voptargs=+acc work.$tb
add wave -radix binary /$tb/*
run -all
wave zoom full
