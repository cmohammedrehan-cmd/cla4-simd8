* Phase 1 - process characterization (TSMC 180 nm, VDD = 1.8 V, L = 2 lambda)
* 1) PMOS/NMOS width ratio sweep : tpHL, tpLH, tpd of an FO4 inverter
* 2) Logical-effort fit           : d = tau*(h + p_inv) from fanouts 1..8
* Run: ngspice -b char_inv.sp

.include ../../TSMC_180nm.txt
.option scale=0.09u

* Inverter with drain areas/perimeters as MAGIC would extract them (5 lambda diffusion)
.subckt inv a y vdd gnd wn=10 wp=20
Mn y a gnd gnd CMOSN w={wn} l=2 ad={5*wn} as={5*wn} pd={2*wn+10} ps={2*wn+10}
Mp y a vdd vdd CMOSP w={wp} l=2 ad={5*wp} as={5*wp} pd={2*wp+10} ps={2*wp+10}
.ends

.param wpr=20 fo=4

Vdd vdd 0 1.8
Vin in 0 PULSE(0 1.8 0.5n 50p 50p 1.5n 3n)

* Shaping stages give a realistic input slope; DUT = X3; its load = fo copies
X1 in  n1 vdd 0 inv wp={wpr}
X2 n1  n2 vdd 0 inv wp={wpr} m=4
X3 n2  n3 vdd 0 inv wp={wpr} m=16
X4 n3  n4 vdd 0 inv wp={wpr} m={16*fo}
X5 n4  n5 vdd 0 inv wp={wpr} m={16*fo*4}

.control
set wr_singlescale
echo "==== Wp sweep (Wn = 10 lambda, FO4) ===="
echo "wp  tphl(ps)  tplh(ps)  tpd(ps)"
foreach w 10 15 20 25 30 35 40
  alterparam wpr=$w
  reset
  tran 0.5p 3.5n
  meas tran thl TRIG v(n2) VAL=0.9 RISE=1 TARG v(n3) VAL=0.9 FALL=1
  meas tran tlh TRIG v(n2) VAL=0.9 FALL=1 TARG v(n3) VAL=0.9 RISE=1
  let a1 = thl*1e12
  let a2 = tlh*1e12
  let a3 = (thl+tlh)/2*1e12
  echo "$w $&a1 $&a2 $&a3"
end

echo "==== Delay vs fanout (Wp = 20 lambda) ===="
alterparam wpr=20
echo "h  tpd(ps)"
foreach h 1 2 4 6 8
  alterparam fo=$h
  reset
  tran 0.5p 3.5n
  meas tran thl TRIG v(n2) VAL=0.9 RISE=1 TARG v(n3) VAL=0.9 FALL=1
  meas tran tlh TRIG v(n2) VAL=0.9 FALL=1 TARG v(n3) VAL=0.9 RISE=1
  let a3 = (thl+tlh)/2*1e12
  echo "$h $&a3"
end
.endc
.end
