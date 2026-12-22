if {![file exists work]} {vlib work}
vlog -sv rtl/multiplier.sv rtl/divider.sv tb/tb.sv
vsim -onfinish stop work.tb
run -all
