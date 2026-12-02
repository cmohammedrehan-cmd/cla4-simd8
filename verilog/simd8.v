`timescale 1ns/1ps
// Part III - behavioural 4-bit Kogge-Stone CLA and the SIMD-reconfigurable 8-bit adder
// Mohammed Rehan C, 2025102051
//
// cla4_beh  : behavioural Kogge-Stone carry look-ahead adder (p/g, two prefix levels, carry-in
//             merged after the tree, sum = p XOR c) - the same equations as the transistor circuit.
// simd8     : two cla4_beh blocks (CLA0 = bits 3..0, CLA1 = bits 7..4) and the carry-gating cell
//               simd_mode = 0 : one 8-bit add,   CLA1.cin = CLA0.cout
//               simd_mode = 1 : two 4-bit adds,  CLA1.cin = 0
// base8     : baseline 8-bit adder, CLA0.cout wired straight to CLA1.cin (no gating)
// *_top     : registered versions (input register -> adder -> output register), as in Fig. 1(i)

// ---------------- 4-bit Kogge-Stone CLA (behavioural) ----------------
module cla4_beh (
    input  [3:0] a, b,
    input        cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg [3:0] p, g;           // propagate, generate
    reg G10, P10, G21, P21, G32, P32;   // level 1 : span 2
    reg G20, P20, G30, P30;             // level 2 : span 4
    reg c1, c2, c3;

    always @(*) begin
        // level 0
        p = a ^ b;
        g = a & b;
        // level 1 (Kogge-Stone: every bit combines with the bit 1 position below)
        G10 = g[1] | (p[1] & g[0]);   P10 = p[1] & p[0];
        G21 = g[2] | (p[2] & g[1]);   P21 = p[2] & p[1];
        G32 = g[3] | (p[3] & g[2]);   P32 = p[3] & p[2];
        // level 2 (combine with the group 2 positions below)
        G20 = G21 | (P21 & g[0]);     P20 = P21 & p[0];
        G30 = G32 | (P32 & G10);      P30 = P32 & P10;
        // carry-in merged after the tree:  c(i+1) = G[i:0] + P[i:0].cin
        c1   = g[0] | (p[0] & cin);
        c2   = G10  | (P10  & cin);
        c3   = G20  | (P20  & cin);
        cout = G30  | (P30  & cin);
        // sum
        sum[0] = p[0] ^ cin;
        sum[1] = p[1] ^ c1;
        sum[2] = p[2] ^ c2;
        sum[3] = p[3] ^ c3;
    end
endmodule

// ---------------- carry-gating cell ----------------
// In the transistor circuit: NAND2(cout0, NOT simd_mode) followed by an inverter (which also buffers
// the cin load of CLA1).  Logic function: cin1 = cout0 AND NOT simd_mode.
module carry_gate (
    input  cout0, simd_mode,
    output cin1
);
    assign cin1 = cout0 & ~simd_mode;
endmodule

// ---------------- SIMD-reconfigurable 8-bit adder ----------------
module simd8 (
    input  [7:0] a, b,
    input        cin,
    input        simd_mode,      // 0: one 8-bit add, 1: two 4-bit adds
    output [7:0] sum,
    output       cout0,          // carry out of CLA0 (bit 3) - the low result's carry in mode 1
    output       cout1           // carry out of CLA1 (bit 7)
);
    wire cin1;
    cla4_beh   cla0 (a[3:0], b[3:0], cin,  sum[3:0], cout0);
    carry_gate gate (cout0, simd_mode, cin1);
    cla4_beh   cla1 (a[7:4], b[7:4], cin1, sum[7:4], cout1);
endmodule

// ---------------- baseline direct 8-bit adder ----------------
module base8 (
    input  [7:0] a, b,
    input        cin,
    output [7:0] sum,
    output       cout0, cout1
);
    cla4_beh cla0 (a[3:0], b[3:0], cin,   sum[3:0], cout0);
    cla4_beh cla1 (a[7:4], b[7:4], cout0, sum[7:4], cout1);
endmodule

// ---------------- registered versions ----------------
module cla4_top (
    input            clk,
    input      [3:0] a, b,
    input            cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] s_w;
    wire       c_w;
    always @(posedge clk) begin a_q <= a; b_q <= b; cin_q <= cin; end
    cla4_beh core (a_q, b_q, cin_q, s_w, c_w);
    always @(posedge clk) begin sum <= s_w; cout <= c_w; end
endmodule

module simd8_top (
    input            clk,
    input      [7:0] a, b,
    input            cin,
    input            simd_mode,          // static control (not registered)
    output reg [7:0] sum,
    output reg       cout0, cout1
);
    reg  [7:0] a_q, b_q;
    reg        cin_q;
    wire [7:0] s_w;
    wire       c0_w, c1_w;
    always @(posedge clk) begin a_q <= a; b_q <= b; cin_q <= cin; end
    simd8 core (a_q, b_q, cin_q, simd_mode, s_w, c0_w, c1_w);
    always @(posedge clk) begin sum <= s_w; cout0 <= c0_w; cout1 <= c1_w; end
endmodule
