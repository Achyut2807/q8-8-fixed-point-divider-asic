# Use a fresh PrimeTime session per corner and a consistent final extraction set.
source [file join [file dirname [info script]] common.tcl]
set corner [required Q88_CORNER]
if {$corner ni {P1 P2}} { error "Choose P1 or P2" }
set netlist [input_file Q88_FINAL_V]
set constraints [input_file Q88_FINAL_SDC]
set spef [input_file Q88_${corner}_SPEF]
if {$corner eq "P1"} {
    set db [input_file Q88_SLOW_DB]
} else {
    set db [input_file Q88_FAST_DB]
}
set out [fresh_dir sta_$corner]
set_app_var link_path [list * $db]
set report_default_significant_digits 6
read_verilog $netlist
current_design $top
link_design $top
read_sdc $constraints
read_parasitics $spef
update_timing -full
report_design > $out/design.rpt
check_timing -verbose > $out/checks.rpt
report_annotated_parasitics -check > $out/annotation.rpt
report_analysis_coverage > $out/coverage.rpt
report_timing -path_type full -delay_type max -max_paths 10 > $out/setup.rpt
report_timing -path_type full -delay_type min -max_paths 10 > $out/hold.rpt
