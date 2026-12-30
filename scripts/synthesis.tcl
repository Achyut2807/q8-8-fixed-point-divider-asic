source [file join [file dirname [info script]] common.tcl]
set db [input_file Q88_SLOW_DB]
set_app_var target_library [list $db]
set_app_var link_library [list * $db [input_file Q88_FAST_DB]]
set out [fresh_dir synthesis]
read_verilog [file join $root rtl ${top}_rtl.v]
current_design $top
link
# Historical cell restriction. Verify the match in the authorized target library.
set_dont_use [get_lib_cells */NAND*]
source [file join $root constraints ${top}.sdc]
compile_ultra
remove_unconnected_ports [get_cells -hierarchical *]
report_area -hierarchy > $out/area.rpt
report_qor > $out/qor.rpt
report_timing -delay max -max_paths 10 > $out/setup.rpt
report_timing -delay min -max_paths 10 > $out/hold.rpt
report_constraint -all_violators > $out/constraints.rpt
report_power -hierarchy > $out/power.rpt
write -format verilog -hierarchy -output $out/${top}_netlist.v
write_sdc $out/${top}.sdc
