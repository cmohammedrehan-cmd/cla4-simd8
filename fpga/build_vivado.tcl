# Vivado batch build:  vivado -mode batch -source build_vivado.tcl   (bitstream -> fpga_top.bit)
read_verilog ../verilog/simd8.v fpga_top.v
read_xdc boolean.xdc
synth_design -top fpga_top -part xc7s50csga324-1
report_utilization -file util_synth.rpt
opt_design; place_design; route_design
report_timing_summary -file timing.rpt
report_utilization -file util_impl.rpt
write_bitstream -force fpga_top.bit
