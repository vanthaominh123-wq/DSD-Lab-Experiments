project_open lab6 -revision ex11_ce
create_timing_netlist -model slow
read_sdc
update_timing_netlist
report_timing -setup -npaths 1 -detail summary -file ../sim/ex11_ce_critical_path.txt
delete_timing_netlist
project_close
