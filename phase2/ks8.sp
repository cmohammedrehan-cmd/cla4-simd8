* Part II - 8-bit adders built from two ks4 blocks (Mohammed Rehan C, 2025102051)
* Needs ../phase1/cells.sp and ../phase1/ks4.sp; top level sets .option scale=0.09u.
* Same structure as the layout (layout/scripts/ksblocks.py ADD8_REG): 17 input TSPC FFs, CLA0, CLA1,
* 10 output TSPC FFs (s0..s7, c4, c8), a 20/10 load inverter on every adder output. One supply (vdda).

* ---------------- carry-gating cell ----------------
* cin1 = cout0 AND (NOT SIMD_MODE), built as NAND2(cout0, modeb) followed by an inverter.
*   SIMD_MODE = 0 : cin1 = cout0  (8-bit mode)      SIMD_MODE = 1 : cin1 = 0 (dual 4-bit mode)
* cout0 goes to the NAND input nearest the output (latest-arriving signal).  The output inverter is
* sized 30/60 (3x unit): CLA1's cin drives a large load (cin inverter 60/120 + merge AOI + sum cell),
* so this inverter works as a buffer and the gated 8-bit adder is not slower than the direct one.
* (A transmission gate + pull-down was tried first: it adds series resistance in front of that load.)
.subckt cgate co m ci vdd gnd
Xmi m mb vdd gnd inv wn=10 wp=20
Xnd co mb x vdd gnd nand2 wn=20 wp=20
Xbf x ci vdd gnd inv wn=30 wp=60
.ends

.subckt add8_core da0 da1 da2 da3 da4 da5 da6 da7 db0 db1 db2 db3 db4 db5 db6 db7 dcin clk cin1
+ q0 q1 q2 q3 q4 q5 q6 q7 qc4 qc8 c4 vdda gnd
+ k0=1 kp=1 k1=1 k2=1 kc=1 km=1 ko=1 ks=1 ki=1 kfa=1 kfc=1
Xfa0 da0 clk a0 a0b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa1 da1 clk a1 a1b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa2 da2 clk a2 a2b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa3 da3 clk a3 a3b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa4 da4 clk a4 a4b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa5 da5 clk a5 a5b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa6 da6 clk a6 a6b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa7 da7 clk a7 a7b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb0 db0 clk b0 b0b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb1 db1 clk b1 b1b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb2 db2 clk b2 b2b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb3 db3 clk b3 b3b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb4 db4 clk b4 b4b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb5 db5 clk b5 b5b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb6 db6 clk b6 b6b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb7 db7 clk b7 b7b vdda gnd tspc wno={15*kfa} wpo={20*kfa}
Xfc  dcin clk cin cinq vdda gnd tspc wno={15*kfc} wpo={20*kfc}
* CLA0 (bits 3..0) and CLA1 (bits 7..4): the same ks4 block twice
Xcla0 a0 a1 a2 a3 b0 b1 b2 b3 cin  s0 s1 s2 s3 c4 vdda gnd ks4
+ k0={k0} kp={kp} k1={k1} k2={k2} kc={kc} km={km} ko={ko} ks={ks} ki={ki}
Xcla1 a4 a5 a6 a7 b4 b5 b6 b7 cin1 s4 s5 s6 s7 c8 vdda gnd ks4
+ k0={k0} kp={kp} k1={k1} k2={k2} kc={kc} km={km} ko={ko} ks={ks} ki={ki}
* loads + output register
XL0 s0 l0 vdda gnd inv wn=10 wp=20
XL1 s1 l1 vdda gnd inv wn=10 wp=20
XL2 s2 l2 vdda gnd inv wn=10 wp=20
XL3 s3 l3 vdda gnd inv wn=10 wp=20
XL4 s4 l4 vdda gnd inv wn=10 wp=20
XL5 s5 l5 vdda gnd inv wn=10 wp=20
XL6 s6 l6 vdda gnd inv wn=10 wp=20
XL7 s7 l7 vdda gnd inv wn=10 wp=20
XLc4 c4 lc4 vdda gnd inv wn=10 wp=20
XLc8 c8 lc8 vdda gnd inv wn=10 wp=20
Xfs0 s0 clk q0 q0b vdda gnd tspc
Xfs1 s1 clk q1 q1b vdda gnd tspc
Xfs2 s2 clk q2 q2b vdda gnd tspc
Xfs3 s3 clk q3 q3b vdda gnd tspc
Xfs4 s4 clk q4 q4b vdda gnd tspc
Xfs5 s5 clk q5 q5b vdda gnd tspc
Xfs6 s6 clk q6 q6b vdda gnd tspc
Xfs7 s7 clk q7 q7b vdda gnd tspc
Xfc4 c4 clk qc4 qc4b vdda gnd tspc
Xfc8 c8 clk qc8 qc8b vdda gnd tspc
.ends

* SIMD-reconfigurable 8-bit adder: Cout(CLA0) -> carry-gating cell -> Cin(CLA1)
.subckt simd8_reg da0 da1 da2 da3 da4 da5 da6 da7 db0 db1 db2 db3 db4 db5 db6 db7 dcin clk mode
+ q0 q1 q2 q3 q4 q5 q6 q7 qc4 qc8 vdda gnd
+ k0=1 kp=1 k1=1 k2=1 kc=1 km=1 ko=1 ks=1 ki=1 kfa=1 kfc=1
Xcore da0 da1 da2 da3 da4 da5 da6 da7 db0 db1 db2 db3 db4 db5 db6 db7 dcin clk cin1
+ q0 q1 q2 q3 q4 q5 q6 q7 qc4 qc8 c4 vdda gnd add8_core
+ k0={k0} kp={kp} k1={k1} k2={k2} kc={kc} km={km} ko={ko} ks={ks} ki={ki} kfa={kfa} kfc={kfc}
Xgt c4 mode cin1 vdda gnd cgate
.ends

* Baseline direct 8-bit adder: Cout(CLA0) wired straight to Cin(CLA1) (mode pin unused)
.subckt base8_reg da0 da1 da2 da3 da4 da5 da6 da7 db0 db1 db2 db3 db4 db5 db6 db7 dcin clk mode
+ q0 q1 q2 q3 q4 q5 q6 q7 qc4 qc8 vdda gnd
+ k0=1 kp=1 k1=1 k2=1 kc=1 km=1 ko=1 ks=1 ki=1 kfa=1 kfc=1
Xcore da0 da1 da2 da3 da4 da5 da6 da7 db0 db1 db2 db3 db4 db5 db6 db7 dcin clk c4
+ q0 q1 q2 q3 q4 q5 q6 q7 qc4 qc8 c4 vdda gnd add8_core
+ k0={k0} kp={kp} k1={k1} k2={k2} kc={kc} km={km} ko={ko} ks={ks} ki={ki} kfa={kfa} kfc={kfc}
.ends
