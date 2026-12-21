project_open lab4 -revision lab4_e10
create_timing_netlist -model slow
read_sdc
update_timing_netlist
report_timing -setup -npaths 1 -detail full_path -file ../sim/lab4_e10_critical_path.txt
delete_timing_netlist
project_close
