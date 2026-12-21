# ModelSim: tb_lab3 (all five experiments).  Run from the project folder:  vsim -c -do sim/modelsim_verilog.do
vlib work
vlog rtl/lab3_common.v rtl/key_pulse.v rtl/lab3_ex1.v rtl/lab3_ex2.v rtl/lab3_ex3.v rtl/lab3_ex4.v rtl/lab3_ex5.v tb/tb_lab3.v
vsim -c tb_lab3
run -all
quit -f
