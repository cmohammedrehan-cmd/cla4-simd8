`timescale 1ns/1ps
// Part III.2 - FPGA top level for the 4-bit KS CLA (Part I) and the SIMD 8-bit adder (Part II)
// Mohammed Rehan C, 2025102051.   Board: RealDigital Boolean (Spartan-7 xc7s50csga324-1), constraints in boolean.xdc
//
// sw[15]   = test_mode : 0 -> manual (switches/LEDs), 1 -> automatic pattern for the oscilloscope
// sw[14]   = simd_mode : 0 -> one 8-bit add, 1 -> two 4-bit adds
// MANUAL   : btn[0] (port btnC) = cin; LEDs show the registered result
//            8-bit : a = {sw[13:10], sw[3:0]}  is awkward, so the switches carry a 4-bit pattern that
//            is copied to both nibbles:  a_nib = sw[3:0], b_nib = sw[7:4]  ->  a = {a_nib, a_nib}, b = {b_nib, b_nib}
//            sw[9:8] select which result is shown: 00 = 8-bit SIMD adder, 01 = 4-bit CLA (Part I)
//            led[7:0] = sum, led[8] = cout0 (carry of CLA0), led[9] = cout1, led[15] = slow clock
// AUTO     : the adders are clocked by a slow clock (100 MHz / 2^7 = 781 kHz) and a 4-step pattern
//            is applied:  A = FF, B = 00, cin = 0,1,0,1 ...  (the worst-case carry chain of Part II/Q9)
//            Pmod JA (scope): JA0 = adder clock, JA1 = cin, JA2 = s0, JA3 = s3, JA4 = s4, JA5 = s7,
//                             JA6 = cout1, JA7 = cout0 of the 4-bit CLA (Part I)
//            mode 0: s7 and cout1 follow cin (carry crosses the nibble boundary)
//            mode 1: only s0..s3 follow cin, s4..s7 stay 1, cout1 stays 0 (carry is gated)
module fpga_top (
    input         clk,          // 100 MHz
    input  [15:0] sw,
    input         btnC,
    output [15:0] led,
    output [7:0]  JA
);
    // ---- slow clock for the adders (so the scope and the LEDs can follow) ----
    reg [24:0] div = 0;
    always @(posedge clk) div <= div + 1;
    wire test_mode = sw[15];
    wire simd_mode = sw[14];
    wire aclk_auto = div[6];          // 781 kHz
    wire aclk_man  = div[22];         // ~12 Hz for the LEDs
    wire aclk;
    BUFGMUX bm (.I0(aclk_man), .I1(aclk_auto), .S(test_mode), .O(aclk));

    // ---- input pattern ----
    reg cin_auto = 0;
    always @(posedge aclk) cin_auto <= ~cin_auto;     // toggles every adder clock
    wire [7:0] a = test_mode ? 8'hFF : {sw[3:0], sw[3:0]};
    wire [7:0] b = test_mode ? 8'h00 : {sw[7:4], sw[7:4]};
    wire       cin = test_mode ? cin_auto : btnC;

    // ---- the two designs (registered, as in Fig. 1(i)) ----
    wire [7:0] s8;  wire c0, c1;
    simd8_top u8 (.clk(aclk), .a(a), .b(b), .cin(cin), .simd_mode(simd_mode), .sum(s8), .cout0(c0), .cout1(c1));
    wire [3:0] s4;  wire c4;
    cla4_top  u4 (.clk(aclk), .a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(s4), .cout(c4));

    // ---- outputs ----
    wire show4 = sw[8];
    assign led[7:0]   = show4 ? {4'b0, s4} : s8;
    assign led[8]     = show4 ? c4 : c0;
    assign led[9]     = show4 ? 1'b0 : c1;
    assign led[14:10] = 5'b0;
    assign led[15]    = aclk;
    assign JA = {c4, c1, s8[7], s8[4], s8[3], s8[0], cin, aclk};
endmodule
