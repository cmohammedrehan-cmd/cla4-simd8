# Adds the design to an open Vivado project (RealDigital Boolean, xc7s50csga324-1).
# Usage: create an empty RTL project in the GUI, then in the Tcl console:
#   source <path>/fpga/vivado_project.tcl
# Then run Synthesis -> Implementation -> Generate Bitstream.
set here [file dirname [file normalize [info script]]]
set rtl  [file normalize $here/../verilog]

set_property part xc7s50csga324-1 [current_project]

add_files -norecurse [list $rtl/simd8.v $here/fpga_top.v]
add_files -fileset constrs_1 -norecurse $here/boolean.xdc
add_files -fileset sim_1 -norecurse $rtl/tb_simd8.v

set_property top fpga_top [current_fileset]
set_property top tb_simd8 [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
