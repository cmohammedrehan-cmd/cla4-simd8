* TSPC DFF functional test - Mohammed Rehan C, 2025102051
* Run interactively for plots:  ngspice tb_tspc_func.sp
.include ../../TSMC_180nm.txt
.option scale=0.09u
.include cells.sp

Vdd vdd 0 1.8
* 1 GHz clock, first rising edge at 0.5 ns
Vclk clk 0 PULSE(0 1.8 0.45n 50p 50p 0.45n 1n)
* D changes mid-cycle (data pattern 0 1 1 0 1 0 0 1)
Vd d 0 PWL(0 0 0.95n 0 1n 1.8 2.95n 1.8 3n 0 3.95n 0 4n 1.8 4.95n 1.8 5n 0 6.95n 0 7n 1.8)

Xff d clk q qb vdd 0 tspc
* Load: 4 unit inverters (about what an adder input bit drives)
Xl q ql vdd 0 inv m=4

.tran 1p 9n
.control
run
set curplottitle=MohammedRehanC-2025102051-P1-Q3-TSPC-functional
plot v(clk)+6 v(d)+4 v(q)+2 v(qb)
plot v(clk) v(n1) v(n2)
.endc
.end
