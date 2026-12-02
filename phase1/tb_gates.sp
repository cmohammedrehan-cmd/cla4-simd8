* Adder gate library - functional test of every gate (Part I Q3)
* Mohammed Rehan C, 2025102051
* a, b, c cycle through all 8 combinations (periods 2, 4, 8 ns), through shaping inverters.
* a switches on whole ns; b and c switch half a ns later, so a-edges see stable b, c:
*   b = 1 in 1.5-3.5 ns, b = 0 in 3.5-5.5 ns, c = 1 in 3.5-7.5 ns
* Every gate output drives 4 unit inverters (FO4).
* Run interactively for the plots:  ngspice tb_gates.sp
* Batch truth-table check:          python3 gate_check.py
.include ../../TSMC_180nm.txt
.option scale=0.09u
.include cells.sp

Vdd vdd 0 1.8
Vsa sa 0 PULSE(1.8 0 0.975n 50p 50p 0.95n 2n)
Vsb sb 0 PULSE(1.8 0 1.475n 50p 50p 1.95n 4n)
Vsc sc 0 PULSE(1.8 0 3.475n 50p 50p 3.95n 8n)
* 4x drivers: a and b each fan out to about eight gate inputs
Xia sa a vdd 0 inv wn=40 wp=80
Xib sb b vdd 0 inv wn=40 wp=80
Xic sc c vdd 0 inv wn=40 wp=80
Xibb b bb vdd 0 inv

Xnand  a b    y_nand  vdd 0 nand2
Xnor   a b    y_nor   vdd 0 nor2
Xaoi   a b c  y_aoi   vdd 0 aoi21
Xoai   a b c  y_oai   vdd 0 oai21
* propagate XOR used in the adder: p = AOI21(NOR(a,b), a, b) = a ^ b
Xnr    a b    nr      vdd 0 nor2
Xxor   nr a b y_xor   vdd 0 aoi21
* sum cell: y = b ? ~a : a = a ^ b  (a plays the carry, b the propagate)
Xsum   a b bb y_xsum  vdd 0 xsumt wtn=10 wtp=20

Xl1 y_nand l1 vdd 0 inv m=4
Xl2 y_nor  l2 vdd 0 inv m=4
Xl3 y_aoi  l3 vdd 0 inv m=4
Xl4 y_oai  l4 vdd 0 inv m=4
Xl5 y_xor  l5 vdd 0 inv m=4
Xl6 y_xsum l6 vdd 0 inv m=4

.tran 2p 16n
.control
run
* sample every combination 0.45 ns after the a-edge (t = k + 0.45 ns, k = 8..15)
foreach t 8.45n 9.45n 10.45n 11.45n 12.45n 13.45n 14.45n 15.45n
  echo "SAMPLE t=$t"
  meas tran va FIND v(a) AT=$t
  meas tran vb FIND v(b) AT=$t
  meas tran vc FIND v(c) AT=$t
  meas tran ynand FIND v(y_nand) AT=$t
  meas tran ynor FIND v(y_nor) AT=$t
  meas tran yaoi FIND v(y_aoi) AT=$t
  meas tran yoai FIND v(y_oai) AT=$t
  meas tran yxor FIND v(y_xor) AT=$t
  meas tran yxsum FIND v(y_xsum) AT=$t
end
* FO4 delays from input a, other inputs non-controlling (a falls at 2, 4 ns and rises at 3, 5 ns)
meas tran nand_tplh  TRIG v(a) VAL=0.9 TD=1.8n FALL=1 TARG v(y_nand) VAL=0.9 TD=1.8n RISE=1
meas tran nand_tphl  TRIG v(a) VAL=0.9 TD=2.8n RISE=1 TARG v(y_nand) VAL=0.9 TD=2.8n FALL=1
meas tran nor_tplh   TRIG v(a) VAL=0.9 TD=3.8n FALL=1 TARG v(y_nor)  VAL=0.9 TD=3.8n RISE=1
meas tran nor_tphl   TRIG v(a) VAL=0.9 TD=4.8n RISE=1 TARG v(y_nor)  VAL=0.9 TD=4.8n FALL=1
meas tran aoi_tplh   TRIG v(a) VAL=0.9 TD=3.8n FALL=1 TARG v(y_aoi)  VAL=0.9 TD=3.8n RISE=1
meas tran aoi_tphl   TRIG v(a) VAL=0.9 TD=4.8n RISE=1 TARG v(y_aoi)  VAL=0.9 TD=4.8n FALL=1
meas tran oai_tplh   TRIG v(a) VAL=0.9 TD=1.8n FALL=1 TARG v(y_oai)  VAL=0.9 TD=1.8n RISE=1
meas tran oai_tphl   TRIG v(a) VAL=0.9 TD=2.8n RISE=1 TARG v(y_oai)  VAL=0.9 TD=2.8n FALL=1
meas tran xor_tplh   TRIG v(a) VAL=0.9 TD=1.8n FALL=1 TARG v(y_xor)  VAL=0.9 TD=1.8n RISE=1
meas tran xor_tphl   TRIG v(a) VAL=0.9 TD=2.8n RISE=1 TARG v(y_xor)  VAL=0.9 TD=2.8n FALL=1
* sum cell: b = 1 -> carry through the tristate inverter; b = 0 -> through the transmission gate
meas tran xsum1_tplh TRIG v(a) VAL=0.9 TD=1.8n FALL=1 TARG v(y_xsum) VAL=0.9 TD=1.8n RISE=1
meas tran xsum1_tphl TRIG v(a) VAL=0.9 TD=2.8n RISE=1 TARG v(y_xsum) VAL=0.9 TD=2.8n FALL=1
meas tran xsum0_tphl TRIG v(a) VAL=0.9 TD=3.8n FALL=1 TARG v(y_xsum) VAL=0.9 TD=3.8n FALL=1
meas tran xsum0_tplh TRIG v(a) VAL=0.9 TD=4.8n RISE=1 TARG v(y_xsum) VAL=0.9 TD=4.8n RISE=1

set curplottitle=MohammedRehanC-2025102051-P1-Q3-inputs
plot v(a)+4 v(b)+2 v(c)
set curplottitle=MohammedRehanC-2025102051-P1-Q3-NAND2-NOR2
plot v(a)+6 v(b)+4 v(y_nand)+2 v(y_nor)
set curplottitle=MohammedRehanC-2025102051-P1-Q3-AOI21-OAI21
plot v(a)+8 v(b)+6 v(c)+4 v(y_aoi)+2 v(y_oai)
set curplottitle=MohammedRehanC-2025102051-P1-Q3-XOR-and-sum-cell
plot v(a)+6 v(b)+4 v(y_xor)+2 v(y_xsum)
.endc
.end
