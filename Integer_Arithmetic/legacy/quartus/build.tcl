# Run from Integer_Arithmetic/quartus using quartus_sh -t build.tcl A 2 32
package require ::quartus::project
load_package flow
lassign $quartus(args) part mode width
if {$part ni {A B} || $mode ni {1 2 3} || $width ni {8 16 32 64 128}} {
    error "Use A or B, mode 1..3 and width 8/16/32/64/128"
}
set top [expr {$part eq "A" ? "multiplier" : "divider"}]
set name "${part}${mode}_w${width}"
if {[project_exists $name]} {project_open $name} else {project_new $name}
set_global_assignment -name FAMILY "Cyclone IV E"
set_global_assignment -name DEVICE EP4CE22F17C8
set_global_assignment -name TOP_LEVEL_ENTITY $top
set_global_assignment -name SYSTEMVERILOG_FILE ../rtl/$top.sv
set_global_assignment -name SDC_FILE clock.sdc
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_$name
set_parameter -name MODE $mode
set_parameter -name W $width
foreach port {x[*] y[*] product[*] quotient[*] remainder[*]} {
    set_instance_assignment -name VIRTUAL_PIN ON -to $port
}
export_assignments
execute_flow -compile
project_close
