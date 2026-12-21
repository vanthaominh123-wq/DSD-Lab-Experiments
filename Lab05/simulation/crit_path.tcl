# crit_path.tcl - worst setup paths of a revision: quartus_sta -t ../sim/crit_path.tcl <revision> <outfile>
set rev [lindex $quartus(args) 0]; set out [lindex $quartus(args) 1]
project_open lab5 -revision $rev
create_timing_netlist -model slow
read_sdc
update_timing_netlist
set f [open $out w]
foreach_in_collection p [get_timing_paths -setup -npaths 5] {
  puts $f "slack [get_path_info $p -slack]  data delay [get_path_info $p -data_delay]  [get_node_info -name [get_path_info $p -from]] -> [get_node_info -name [get_path_info $p -to]]"
}
close $f
report_timing -setup -npaths 1 -detail full_path -file $out.detail
project_close
