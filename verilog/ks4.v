`timescale 1ns/1ps
// 4-bit Kogge-Stone adder - Mohammed Rehan C, 2025102051
//
// Gate-level model of the transistor circuit (phase1/ks4.sp), one line per gate.
// Every gate module below is one CMOS gate; the ports are always (inputs..., output).
//
//   Level 0 : gb = NAND(a,b)   tb = NOR(a,b)   p = a XOR b
//   Level 1 : G = g_i + t_i.g_(i-1)      P = t_i.t_(i-1)        (true polarity)
//   Level 2 : G[i:0], P[i:0]                                      (inverted polarity)
//   Merge   : c(i+1) = G[i:0] + P[i:0].cin    -> cin is one gate from every carry
//   Sum     : s_i = p_i XOR c_i
//
// t = a OR b is used in the carry tree instead of p = a XOR b: it gives the same
// carries, and a NOR gate is faster than an XOR gate.

// ---------------- gates ----------------
module inv_c   (input a,       output y); assign y = ~a;              endmodule
module nand2_c (input a, b,    output y); assign y = ~(a & b);        endmodule
module nor2_c  (input a, b,    output y); assign y = ~(a | b);        endmodule
module aoi21_c (input a, b, c, output y); assign y = ~(a | (b & c));  endmodule   // y = NOT(a + b.c)
module oai21_c (input a, b, c, output y); assign y = ~(a & (b | c));  endmodule   // y = NOT(a.(b + c))
module xor2_c  (input a, b,    output y); assign y = a ^ b;           endmodule
module xnor2_c (input a, b,    output y); assign y = ~(a ^ b);        endmodule

// ---------------- the adder ----------------
module ks4 (
    input  [3:0] a, b,
    input        cin, cinb,      // the cin flip-flop gives both cin and NOT cin
    output [3:0] sum,
    output       cout
);
    // Level 0: inverted generate (gb), inverted transmit (tb), propagate (p) for each bit
    wire [3:0] gb, tb, p;
    nand2_c u_g0 (a[0], b[0], gb[0]);
    nand2_c u_g1 (a[1], b[1], gb[1]);
    nand2_c u_g2 (a[2], b[2], gb[2]);
    nand2_c u_g3 (a[3], b[3], gb[3]);
    nor2_c  u_t0 (a[0], b[0], tb[0]);
    nor2_c  u_t1 (a[1], b[1], tb[1]);
    nor2_c  u_t2 (a[2], b[2], tb[2]);
    nor2_c  u_t3 (a[3], b[3], tb[3]);
    xor2_c  u_p0 (a[0], b[0], p[0]);
    xor2_c  u_p1 (a[1], b[1], p[1]);
    xor2_c  u_p2 (a[2], b[2], p[2]);
    xor2_c  u_p3 (a[3], b[3], p[3]);

    // Level 1 (span 2), true polarity:  G = NOT(gb_i.(tb_i + gb_j)),  P = NOT(tb_i + tb_j)
    wire G10, G21, G32, P10, P21, P32;
    oai21_c u_G10 (gb[1], tb[1], gb[0], G10);
    oai21_c u_G21 (gb[2], tb[2], gb[1], G21);
    oai21_c u_G32 (gb[3], tb[3], gb[2], G32);
    nor2_c  u_P10 (tb[1], tb[0], P10);
    nor2_c  u_P21 (tb[2], tb[1], P21);
    nor2_c  u_P32 (tb[3], tb[2], P32);

    // Bit 0 has no level-1 gate, so turn its gb and tb back into g0 and t0
    wire g0, t0;
    inv_c u_ig0 (gb[0], g0);
    inv_c u_it0 (tb[0], t0);

    // Level 2 (span 4), inverted polarity:  Gb = NOT(G_hi + P_hi.G_lo),  Pb = NOT(P_hi.P_lo)
    wire G20b, G30b, P20b, P30b;
    aoi21_c u_G20 (G21, P21, g0,  G20b);
    aoi21_c u_G30 (G32, P32, G10, G30b);
    nand2_c u_P20 (P21, t0,  P20b);
    nand2_c u_P30 (P32, P10, P30b);

    // Carry-in merge: c(i+1) = G[i:0] + P[i:0].cin, one gate each
    wire c1, c2b, c3, c4;
    oai21_c u_c1 (gb[0], tb[0], cinb, c1);    // c1
    aoi21_c u_c2 (G10,   P10,   cin,  c2b);   // NOT c2
    oai21_c u_c3 (G20b,  P20b,  cinb, c3);    // c3
    oai21_c u_c4 (G30b,  P30b,  cinb, c4);    // c4
    assign cout = c4;

    // Sum: s = p XOR c  (XNOR on bit 2 because its carry comes inverted)
    xor2_c  u_s0 (p[0], cin, sum[0]);
    xor2_c  u_s1 (p[1], c1,  sum[1]);
    xnor2_c u_s2 (p[2], c2b, sum[2]);
    xor2_c  u_s3 (p[3], c3,  sum[3]);
endmodule

// ---------------- reference: the answer the adder must give ----------------
module ks4_beh (
    input  [3:0] a, b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    assign {cout, sum} = a + b + cin;
endmodule

// ---------------- registered adder of Fig. 1(i) ----------------
// Input register -> adder -> output register, all on the rising clock edge.
module ks4_top (
    input            clk,
    input      [3:0] a, b,
    input            cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;      // input register
    reg        cin_q;
    wire [3:0] s_w;           // adder outputs
    wire       c_w;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
    end

    ks4 core (a_q, b_q, cin_q, ~cin_q, s_w, c_w);

    always @(posedge clk) begin   // output register
        sum  <= s_w;
        cout <= c_w;
    end
endmodule
