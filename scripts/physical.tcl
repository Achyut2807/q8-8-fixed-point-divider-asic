source [file join [file dirname [info script]] common.tcl]
set netlist [input_file Q88_NETLIST]
set sdc [input_file Q88_SDC]
set pg [input_file Q88_PG_TCL]
set late [input_file Q88_RC_LATE]
set early [input_file Q88_RC_EARLY]
set map [input_file Q88_LAYER_MAP]
set ref [required Q88_REF_NDM]
if {![file exists $ref]} { error "Check Q88_REF_NDM" }
set out [fresh_dir physical]
set lib $out/divider_lib
create_lib -ref_lib [list $ref] $lib
read_verilog $netlist -library $lib -design $top -top $top
link_block
read_sdc $sdc
check_design -checks pre_placement_stage > $out/preplacement.rpt
initialize_floorplan -core_utilization 0.30 -core_offset 5
set_individual_pin_constraints -ports [get_ports {X[*] Z[*]}] -sides 1
set_individual_pin_constraints -ports [get_ports Clock] -sides 2
set_individual_pin_constraints -ports [get_ports {Y[*]}] -sides 3
place_pins -self
create_placement -floorplan -effort high
check_pin_placement > $out/pins.rpt
# Authorized site script must connect supplies and build the ring, mesh and rails.
source $pg
check_pg_connectivity > $out/power_grid.rpt
remove_scenarios -all
remove_modes -all
remove_corners -all
create_mode func
create_corner nom
create_scenario -name func::nom -mode func -corner nom
current_scenario func::nom
read_sdc $sdc
read_parasitic_tech -tlup $late -layermap $map -name p1
read_parasitic_tech -tlup $early -layermap $map -name p2
set_parasitic_parameters -late_spec p1 -early_spec p2
place_pins -self
place_opt
legalize_placement
check_legality > $out/placement.rpt
report_timing -delay max -max_paths 10 > $out/post_place.rpt
check_design -checks pre_clock_tree_stage
clock_opt
report_clock_qor > $out/clock.rpt
report_timing -delay min -max_paths 10 > $out/post_cts_hold.rpt
report_timing -delay max -max_paths 10 > $out/post_cts_setup.rpt
route_global
route_track
route_detail
route_opt
check_routes > $out/routes.rpt
check_legality > $out/final_legality.rpt
report_timing -delay max -max_paths 20 > $out/final_setup.rpt
report_timing -delay min -max_paths 20 > $out/final_hold.rpt
report_qor > $out/qor.rpt
report_power -hierarchy > $out/power.rpt
write_verilog -exclude {pg_objects} $out/${top}_final.v
write_sdc -output $out/${top}_final.sdc
write_parasitics -format spef -output $out/${top}_final.spef
save_block
save_lib
# Layout stream-out requires approved site-specific layer mapping.
if {[info exists ::env(Q88_EXPORT_TCL)]} { source [input_file Q88_EXPORT_TCL] }
