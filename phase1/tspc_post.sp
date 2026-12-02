* post-layout TSPC flip-flop (extracted FF_O) as subckt tspc_post d clk q qb vdd gnd
.subckt INV_n15_p20_f1_x A Y vdd gnd
M1000 Y A gnd gnd CMOSN w=15 l=2 ad=90 pd=42 as=90 ps=42
M1001 Y A vdd vdd CMOSP w=20 l=2 ad=120 pd=52 as=120 ps=52
C0 Y vdd 0.02fF
C1 vdd A 0.06fF
C2 Y A 0.07fF
C3 gnd gnd 0.14fF
C4 Y gnd 0.18fF
C5 A gnd 0.33fF
C6 vdd gnd 0.16fF
.ends INV_n15_p20_f1_x

.subckt NORH_n10_p40_x B A Y vdd gnd
M1000 Y A a_10_80h vdd CMOSP w=40 l=2 ad=240 pd=92 as=320 ps=96
M1001 Y B gnd gnd CMOSN w=10 l=2 ad=60 pd=32 as=60 ps=32
M1002 a_10_80h B vdd vdd CMOSP w=40 l=2 ad=0 pd=0 as=240 ps=92
C0 A vdd 0.06fF
C1 A Y 0.11fF
C2 vdd B 0.06fF
C3 A B 0.02fF
C4 Y vdd 0.02fF
C5 gnd gnd 0.20fF
C6 Y gnd 0.20fF
C7 A gnd 0.17fF
C8 B gnd 0.36fF
C9 vdd gnd 0.25fF
.ends NORH_n10_p40_x

.subckt NANDH_n20_p40_x B A Y vdd gnd
M1000 Y A a_10_20h gnd CMOSN w=20 l=2 ad=120 pd=52 as=160 ps=56
M1001 Y B vdd vdd CMOSP w=40 l=2 ad=240 pd=92 as=240 ps=92
M1002 a_10_20h B gnd gnd CMOSN w=20 l=2 ad=0 pd=0 as=120 ps=52
C0 Y vdd 0.02fF
C1 Y A 0.16fF
C2 vdd B 0.06fF
C3 Y B 0.07fF
C4 gnd gnd 0.16fF
C5 A gnd 0.31fF
C6 Y gnd 0.20fF
C7 B gnd 0.37fF
C8 vdd gnd 0.24fF
.ends NANDH_n20_p40_x

.subckt NANDH_n20_p10_x B A Y vdd gnd
M1000 Y A a_10_20h gnd CMOSN w=20 l=2 ad=120 pd=52 as=160 ps=56
M1001 Y B vdd vdd CMOSP w=10 l=2 ad=60 pd=32 as=60 ps=32
M1002 a_10_20h B gnd gnd CMOSN w=20 l=2 ad=0 pd=0 as=120 ps=52
C0 Y vdd 0.02fF
C1 Y A 0.16fF
C2 vdd B 0.06fF
C3 Y B 0.07fF
C4 gnd gnd 0.16fF
C5 A gnd 0.31fF
C6 Y gnd 0.20fF
C7 B gnd 0.37fF
C8 vdd gnd 0.24fF
.ends NANDH_n20_p10_x

.subckt FF_O_x vdd gnd D CLK Q
Xo o_A Q vdd gnd INV_n15_p20_f1_x
Xs1 D CLK s1_Y vdd gnd NORH_n10_p40_x
Xs3 s3_B CLK o_A vdd gnd NANDH_n20_p40_x
Xs2_0 CLK s1_Y s3_B vdd gnd NANDH_n20_p10_x
Xs2_1 CLK s1_Y s3_B vdd gnd NANDH_n20_p10_x
C0 s1_Y CLK 0.28fF
C1 s1_Y s3_B 0.12fF
C2 s3_B CLK 0.23fF
C3 Q o_A 0.03fF
C4 CLK o_A 0.28fF
C5 s3_B o_A 0.02fF
C6 vdd CLK 0.79fF
C7 s3_B vdd 0.12fF
C8 Q gnd 0.10fF
C9 vdd D 0.50fF
C10 s3_B 0 0.78fF
C11 s1_Y 0 0.60fF
C12 gnd 0 0.53fF
C13 CLK 0 0.24fF
C14 D 0 0.20fF
C15 vdd 0 0.53fF
C16 Q 0 0.68fF
C17 o_A 0 -0.03fF
.ends FF_O_x

.subckt tspc_post d clk q qb vdd gnd
Xff vdd gnd d clk q FF_O_x
.ends

