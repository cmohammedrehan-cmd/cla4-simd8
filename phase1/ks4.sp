* 4-bit Kogge-Stone adder (late carry-in merge) + registered top of Fig. 1(i)
* Mohammed Rehan C, 2025102051.  Needs cells.sp; top level sets .option scale=0.09u
* Gate-for-gate the same circuit as verilog/ks4.v.
*
*   Level 0 : gb = NAND(a,b)   tb = NOR(a,b)   p = AOI21(tb, a, b) = a^b   pb = ~p
*   Level 1 : G[i:i-1] = OAI21(gb_i, tb_i, gb_i-1)    P[i:i-1] = NOR(tb_i, tb_i-1)   (true)
*             g0 = ~gb0, t0 = ~tb0 (bit 0 has no level-1 cell)
*   Level 2 : G20b = AOI21(G21, P21, g0)   G30b = AOI21(G32, P32, G10)              (inverted)
*             P20b = NAND(P21, t0)         P30b = NAND(P32, P10)
*   Merge   : c1 = OAI21(gb0, tb0, cinb)   c2b = AOI21(G10, P10, cin)
*             c3 = OAI21(G20b, P20b, cinb) cout = OAI21(G30b, P30b, cinb)
*   Sum     : sum_i = p_i ^ c_i  with the xsumt cell: tristate inverter (p=1) + transmission
*             gate (p=0), so the carry is one stage from the output either way
*             (select swapped on bit 2 for c2b)
*
* Size multipliers (1 = unit-inverter drive): k0 level 0 NAND/NOR, kp propagate XOR,
* k1 level 1, k2 level 2, kc cin inverter, km carry merge, ko cout merge gate,
* ks sum tristates, ki sum transmission gate.

.subckt ks4 a0 a1 a2 a3 b0 b1 b2 b3 cin sum0 sum1 sum2 sum3 cout vdd gnd
+ k0=1 kp=1 k1=1 k2=1 kc=1 km=1 ko=1 ks=1 ki=1

* ---- level 0 ----
Xg0  a0 b0 gb0 vdd gnd nand2 wn={20*k0} wp={20*k0}
Xg1  a1 b1 gb1 vdd gnd nand2 wn={20*k0} wp={20*k0}
Xg2  a2 b2 gb2 vdd gnd nand2 wn={20*k0} wp={20*k0}
Xg3  a3 b3 gb3 vdd gnd nand2 wn={20*k0} wp={20*k0}
Xt0  a0 b0 tb0 vdd gnd nor2  wn={10*k0} wp={40*k0}
Xt1  a1 b1 tb1 vdd gnd nor2  wn={10*k0} wp={40*k0}
Xt2  a2 b2 tb2 vdd gnd nor2  wn={10*k0} wp={40*k0}
Xt3  a3 b3 tb3 vdd gnd nor2  wn={10*k0} wp={40*k0}
Xp0  tb0 a0 b0 p0 vdd gnd aoi21 wna={10*kp} wn={20*kp} wp={40*kp}
Xp1  tb1 a1 b1 p1 vdd gnd aoi21 wna={10*kp} wn={20*kp} wp={40*kp}
Xp2  tb2 a2 b2 p2 vdd gnd aoi21 wna={10*kp} wn={20*kp} wp={40*kp}
Xp3  tb3 a3 b3 p3 vdd gnd aoi21 wna={10*kp} wn={20*kp} wp={40*kp}
Xpb0 p0 pb0 vdd gnd inv wn={10*kp} wp={20*kp}
Xpb1 p1 pb1 vdd gnd inv wn={10*kp} wp={20*kp}
Xpb2 p2 pb2 vdd gnd inv wn={10*kp} wp={20*kp}
Xpb3 p3 pb3 vdd gnd inv wn={10*kp} wp={20*kp}

* ---- level 1 (span 1, true polarity) ----
XG10 gb1 tb1 gb0 G10 vdd gnd oai21 wn={20*k1} wpa={20*k1} wp={40*k1}
XG21 gb2 tb2 gb1 G21 vdd gnd oai21 wn={20*k1} wpa={20*k1} wp={40*k1}
XG32 gb3 tb3 gb2 G32 vdd gnd oai21 wn={20*k1} wpa={20*k1} wp={40*k1}
XP10 tb1 tb0 P10 vdd gnd nor2  wn={10*k1} wp={40*k1}
XP21 tb2 tb1 P21 vdd gnd nor2  wn={10*k1} wp={40*k1}
XP32 tb3 tb2 P32 vdd gnd nor2  wn={10*k1} wp={40*k1}
Xig0 gb0 g0 vdd gnd inv wn={10*k1} wp={20*k1}
Xit0 tb0 t0 vdd gnd inv wn={10*k1} wp={20*k1}

* ---- level 2 (span 2, inverted polarity) ----
XG20 G21 P21 g0  G20b vdd gnd aoi21 wna={10*k2} wn={20*k2} wp={40*k2}
XG30 G32 P32 G10 G30b vdd gnd aoi21 wna={10*k2} wn={20*k2} wp={40*k2}
XP20 P21 t0  P20b vdd gnd nand2 wn={20*k2} wp={20*k2}
XP30 P32 P10 P30b vdd gnd nand2 wn={20*k2} wp={20*k2}

* ---- carry-in merge ----
Xcb  cin cinb vdd gnd inv wn={10*kc} wp={20*kc}
Xc1  gb0  tb0  cinb c1   vdd gnd oai21 wn={20*km} wpa={20*km} wp={40*km}
Xc2  G10  P10  cin  c2b  vdd gnd aoi21 wna={10*km} wn={20*km} wp={40*km}
Xc3  G20b P20b cinb c3   vdd gnd oai21 wn={20*km} wpa={20*km} wp={40*km}
Xc4  G30b P30b cinb cout vdd gnd oai21 wn={20*ko} wpa={20*ko} wp={40*ko}

* ---- sum ----
Xs0  cin p0  pb0 sum0 vdd gnd xsumt wn={20*ks} wp={40*ks} wtn={20*ki} wtp={40*ki}
Xs1  c1  p1  pb1 sum1 vdd gnd xsumt wn={20*ks} wp={40*ks} wtn={20*ki} wtp={40*ki}
Xs2  c2b pb2 p2  sum2 vdd gnd xsumt wn={20*ks} wp={40*ks} wtn={20*ki} wtp={40*ki}
Xs3  c3  p3  pb3 sum3 vdd gnd xsumt wn={20*ks} wp={40*ks} wtn={20*ki} wtp={40*ki}
.ends

* ------------------------------------------------------------------------------------
* Registered adder of Fig. 1(i): 9 input TSPC FFs -> ks4 -> 5 output TSPC FFs.
* Each adder output (sum0..3, cout) drives the specified Wp/Wn = 20/10 inverter and the
* D input of its output FF. Separate supplies: vddf (flip-flops), vdda (adder),
* vddl (load inverters), so the power of each part can be measured.
* ------------------------------------------------------------------------------------
.subckt ks4_reg da0 da1 da2 da3 db0 db1 db2 db3 dcin clk
+ q0 q1 q2 q3 qc vddf vdda vddl gnd
+ k0=1 kp=1 k1=1 k2=1 kc=1 km=1 ko=1 ks=1 ki=1 kfa=1 kfc=1
* input register (kfa / kfc scale the output inverter of the a/b and cin flip-flops,
* which drive the adder inputs)
Xfa0 da0  clk a0  a0b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa1 da1  clk a1  a1b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa2 da2  clk a2  a2b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfa3 da3  clk a3  a3b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb0 db0  clk b0  b0b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb1 db1  clk b1  b1b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb2 db2  clk b2  b2b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfb3 db3  clk b3  b3b  vddf gnd tspc wno={15*kfa} wpo={20*kfa}
Xfc  dcin clk cin cinq vddf gnd tspc wno={15*kfc} wpo={20*kfc}
* adder
Xadd a0 a1 a2 a3 b0 b1 b2 b3 cin sum0 sum1 sum2 sum3 cout vdda gnd ks4
+ k0={k0} kp={kp} k1={k1} k2={k2} kc={kc} km={km} ko={ko} ks={ks} ki={ki}
* specified load: Wp/Wn = 20/10 inverter on every output bit
XL0 sum0 l0 vddl gnd inv wn=10 wp=20
XL1 sum1 l1 vddl gnd inv wn=10 wp=20
XL2 sum2 l2 vddl gnd inv wn=10 wp=20
XL3 sum3 l3 vddl gnd inv wn=10 wp=20
XLc cout lc vddl gnd inv wn=10 wp=20
* output register
Xfs0 sum0 clk q0 q0b vddf gnd tspc
Xfs1 sum1 clk q1 q1b vddf gnd tspc
Xfs2 sum2 clk q2 q2b vddf gnd tspc
Xfs3 sum3 clk q3 q3b vddf gnd tspc
Xfsc cout clk qc qcb vddf gnd tspc
.ends
