# ModelSim: mixed-language simulation of Experiment 2 with the VHDL Moore machine
# run from the project folder:  vsim -c -do sim/modelsim_vhdl.do
vlib work
vcom -2008 rtl/seq1011_moore_vhd.vhd
vlog rtl/lab3_common.v rtl/key_pulse.v rtl/lab3_ex2.v rtl/lab3_ex2_vhdl.v tb/tb_ex2_vhdl.v
vsim -c tb_ex2_vhdl
run -all
quit -f
