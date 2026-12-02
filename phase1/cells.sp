* Phase 1 cell library (schematic level) - Mohammed Rehan C, 2025102051
* TSMC 180 nm, lambda = 0.09 um, L = 2 lambda for every device.
* Top level must contain:  .option scale=0.09u   and include TSMC_180nm.txt
* Drain/source area & perimeter assume a 5-lambda diffusion strip (as in MAGIC).

* ---------------- Inverter (unit: Wn = 10, Wp = 20) ----------------
.subckt inv a y vdd gnd wn=10 wp=20
Mn y a gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mp y a vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
.ends

* ---------------- Positive-edge TSPC D flip-flop (9T + output inverter) ----------------
* Stage 1 (p-latch, transparent when clk = 0) : n1 = D'
* Stage 2 (precharged when clk = 0)           : n2 = D  after the rising edge
* Stage 3 (n-latch, transparent when clk = 1) : qb = D' after the rising edge
* Output inverter                             : q  = D  (static drive for the load)
.subckt tspc d clk q qb vdd gnd
+ wp1=40 wn1=10 wp2=20 wn2=40 wp3=40 wn3=20 wno=15 wpo=20
* stage 1
Mp1a x1 d   vdd vdd CMOSP w={wp1} l=2 ad={5*wp1} as={5*wp1} pd={2*wp1+10} ps={2*wp1+10}
Mp1b n1 clk x1  vdd CMOSP w={wp1} l=2 ad={5*wp1} as={5*wp1} pd={2*wp1+10} ps={2*wp1+10}
Mn1  n1 d   gnd gnd CMOSN w={wn1} l=2 ad={5*wn1} as={5*wn1} pd={2*wn1+10} ps={2*wn1+10}
* stage 2
Mp2  n2 clk vdd vdd CMOSP w={wp2} l=2 ad={5*wp2} as={5*wp2} pd={2*wp2+10} ps={2*wp2+10}
Mn2a n2 n1  x2  gnd CMOSN w={wn2} l=2 ad={5*wn2} as={5*wn2} pd={2*wn2+10} ps={2*wn2+10}
Mn2b x2 clk gnd gnd CMOSN w={wn2} l=2 ad={5*wn2} as={5*wn2} pd={2*wn2+10} ps={2*wn2+10}
* stage 3
Mp3  qb n2  vdd vdd CMOSP w={wp3} l=2 ad={5*wp3} as={5*wp3} pd={2*wp3+10} ps={2*wp3+10}
Mn3a qb clk x3  gnd CMOSN w={wn3} l=2 ad={5*wn3} as={5*wn3} pd={2*wn3+10} ps={2*wn3+10}
Mn3b x3 n2  gnd gnd CMOSN w={wn3} l=2 ad={5*wn3} as={5*wn3} pd={2*wn3+10} ps={2*wn3+10}
* output inverter
Mno  q  qb  gnd gnd CMOSN w={wno} l=2 ad={5*wno} as={5*wno} pd={2*wno+10} ps={2*wno+10}
Mpo  q  qb  vdd vdd CMOSP w={wpo} l=2 ad={5*wpo} as={5*wpo} pd={2*wpo+10} ps={2*wpo+10}
.ends

* =====================================================================================
* Adder gates. Default widths give the drive of the unit inverter (Wn = 10, Wp = 20):
* every series stack of 2 is doubled. In every stack the input listed first (a) is
* the transistor nearest the output - connect the latest-arriving signal there.
* =====================================================================================

* ---------------- NAND2 : y = ~(a.b) ----------------
.subckt nand2 a b y vdd gnd wn=20 wp=20
Mna y a x1  gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mnb x1 b gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mpa y  a vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mpb y  b vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
.ends

* ---------------- NOR2 : y = ~(a+b) ----------------
.subckt nor2 a b y vdd gnd wn=10 wp=40
Mna y  a gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mnb y  b gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mpa y  a x1  vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mpb x1 b vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
.ends

* ---------------- AOI21 : y = ~(a + b.c) ----------------
.subckt aoi21 a b c y vdd gnd wna=10 wn=20 wp=40
Mna y  a gnd gnd CMOSN w={wna} l=2 ad={5*wna} as={5*wna} pd={2*wna+10} ps={2*wna+10}
Mnb y  b x1  gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mnc x1 c gnd gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mpa y  a x2  vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
Mpb x2 b vdd vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
Mpc x2 c vdd vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
.ends

* ---------------- OAI21 : y = ~(a.(b + c)) ----------------
.subckt oai21 a b c y vdd gnd wn=20 wpa=20 wp=40
Mna y  a x1  gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mnb x1 b gnd gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mnc x1 c gnd gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mpa y  a vdd vdd CMOSP w={wpa} l=2 ad={5*wpa} as={5*wpa} pd={2*wpa+10} ps={2*wpa+10}
Mpb y  b x2  vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
Mpc x2 c vdd vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
.ends

* ---------------- Sum cell : y = s ? ~x : x  (= s XOR x) ----------------
* x is the late carry, s/sb the early propagate. Two tristate inverters share the output:
*   T1 inverts x  and is enabled when s = 1
*   T2 inverts xb and is enabled when s = 0  (xb from a local inverter)
* With s = 1 the carry reaches the output through one gate; with s = 0 through two.
.subckt xsum x s sb y vdd gnd wn=20 wp=40 wni=10 wpi=20
Mni xb x  gnd gnd CMOSN w={wni} l=2 ad={5*wni} as={5*wni} pd={2*wni+10} ps={2*wni+10}
Mpi xb x  vdd vdd CMOSP w={wpi} l=2 ad={5*wpi} as={5*wpi} pd={2*wpi+10} ps={2*wpi+10}
* T1
Mp1  y  x  u1  vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mp1s u1 sb vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mn1  y  x  v1  gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mn1s v1 s  gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
* T2
Mp2  y  xb u2  vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mp2s u2 s  vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
Mn2  y  xb v2  gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mn2s v2 sb gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
.ends

* ---------------- Sum cell, transmission-gate version : y = s ? ~x : x ----------------
*   T1 : tristate inverter on x, enabled when s = 1        -> y = ~x
*   TG : transmission gate passing x, on when s = 0        -> y = x
* The carry reaches the output through one stage in both cases (no local inverter).
.subckt xsumt x s sb y vdd gnd wn=20 wp=40 wtn=20 wtp=40
Mp1  y  x  u1  vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
Mp1s u1 sb vdd vdd CMOSP w={wp}  l=2 ad={5*wp}  as={5*wp}  pd={2*wp+10}  ps={2*wp+10}
Mn1  y  x  v1  gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mn1s v1 s  gnd gnd CMOSN w={wn}  l=2 ad={5*wn}  as={5*wn}  pd={2*wn+10}  ps={2*wn+10}
Mtn  y  sb x   gnd CMOSN w={wtn} l=2 ad={5*wtn} as={5*wtn} pd={2*wtn+10} ps={2*wtn+10}
Mtp  y  s  x   vdd CMOSP w={wtp} l=2 ad={5*wtp} as={5*wtp} pd={2*wtp+10} ps={2*wtp+10}
.ends
