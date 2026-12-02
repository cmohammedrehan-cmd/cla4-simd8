`timescale 1ns/1ps
// Testbench for Part III.1 - Mohammed Rehan C, 2025102051
//
// Test 1: cla4_beh, all 512 combinations of (a, b, cin)                       -> must equal a + b + cin
// Test 2: simd8 mode 0, all 131072 combinations of (a, b, cin)                 -> must equal a + b + cin (8 bit)
// Test 3: simd8 mode 1, all 131072 combinations                                -> {a_hi + b_hi} and {a_lo + b_lo + cin}
//                                                                                  (no carry from the low half)
// Test 4: base8 = simd8 mode 0 for all combinations
// Test 5: directed vectors (shown in the waveform, 20 ns each): full carry chain A=FF B=00 with cin 0->1,
//         the same vector in mode 1 (carry stops at bit 3), all generate, all kill, mixed nibbles.
// Test 6: registered simd8_top, 300 random vectors in both modes, result checked one clock later.
// Run: iverilog -o tb_simd8 simd8.v tb_simd8.v && vvp tb_simd8      (waveforms: gtkwave tb_simd8.vcd)
module tb_simd8;
    // combinational adders
    reg  [7:0] a, b;
    reg        cin, mode;
    wire [7:0] s_simd, s_base;
    wire       c0_simd, c1_simd, c0_base, c1_base;
    wire [3:0] s4;
    wire       c4;
    simd8    dut   (a, b, cin, mode, s_simd, c0_simd, c1_simd);
    base8    dutb  (a, b, cin, s_base, c0_base, c1_base);
    cla4_beh dut4  (a[3:0], b[3:0], cin, s4, c4);

    // registered adder
    reg        clk = 0;
    always #5 clk = ~clk;
    reg  [7:0] ra, rb;
    reg        rcin, rmode;
    wire [7:0] rsum;
    wire       rc0, rc1;
    simd8_top dutr (clk, ra, rb, rcin, rmode, rsum, rc0, rc1);

    integer i, k, m, errors, e1, e2, e3, e4, e6;
    reg [4:0] lo, hi;
    reg [8:0] full;
    reg [9:0] exp_s;          // {cout1, cout0, sum} expected
    reg [16:0] dir [0:9];     // {cin, b, a}
    reg [7:0]  ta [0:299], tb [0:299];
    reg        tc [0:299];

    // expected {cout1, cout0, sum[7:0]} for a given mode
    function [9:0] expect;
        input [7:0] x, y;
        input c, md;
        reg [4:0] l, h;
        begin
            l = x[3:0] + y[3:0] + c;
            h = x[7:4] + y[7:4] + (md ? 1'b0 : l[4]);
            expect = {h[4], l[4], h[3:0], l[3:0]};
        end
    endfunction

    initial begin
        $dumpfile("tb_simd8.vcd");
        $dumpvars(0, tb_simd8);
        errors = 0; e1 = 0; e2 = 0; e3 = 0; e4 = 0; e6 = 0;
        a = 0; b = 0; cin = 0; mode = 0;

        // ---- Test 5 first, so the directed vectors are at the start of the waveform ----
        dir[0] = {1'b0, 8'h00, 8'hFF};   // FF + 00 + 0
        dir[1] = {1'b1, 8'h00, 8'hFF};   // FF + 00 + 1 : carry through all 8 bits (mode 0)
        dir[2] = {1'b0, 8'h00, 8'hFF};
        dir[3] = {1'b1, 8'hFF, 8'hFF};   // all generate
        dir[4] = {1'b0, 8'h00, 8'h00};   // all kill
        dir[5] = {1'b1, 8'h0F, 8'hF0};   // propagate everywhere, cin = 1
        dir[6] = {1'b0, 8'h17, 8'h29};   // 0x29 + 0x17 = 0x40 (carry crosses the nibble boundary)
        dir[7] = {1'b1, 8'h88, 8'h77};
        dir[8] = {1'b0, 8'h34, 8'h12};
        dir[9] = {1'b1, 8'hFF, 8'h00};
        for (m = 0; m < 2; m = m + 1) begin
            mode = m;
            for (k = 0; k < 10; k = k + 1) begin
                a = dir[k][7:0]; b = dir[k][15:8]; cin = dir[k][16];
                #20;
                exp_s = expect(a, b, cin, mode);
                if ({c1_simd, c0_simd, s_simd} !== exp_s) begin
                    $display("FAIL directed mode=%0d a=%h b=%h cin=%b got %b%b_%h expected %b%b_%h",
                             mode, a, b, cin, c1_simd, c0_simd, s_simd, exp_s[9], exp_s[8], exp_s[7:0]);
                    errors = errors + 1;
                end
            end
        end
        if (errors == 0) $display("Test 5 (directed vectors, both modes): PASS");
        else             $display("Test 5 (directed vectors, both modes): FAIL");
        $dumpoff;                                  // exhaustive tests are not dumped (file size)

        // ---- Test 1: 4-bit CLA, exhaustive ----
        for (i = 0; i < 512; i = i + 1) begin
            a = {4'b0, i[3:0]}; b = {4'b0, i[7:4]}; cin = i[8];
            #1;
            lo = i[3:0] + i[7:4] + i[8];
            if ({c4, s4} !== lo) e1 = e1 + 1;
        end
        $display("Test 1 (cla4_beh, 512 vectors): %s  (%0d errors)", e1 == 0 ? "PASS" : "FAIL", e1);

        // ---- Tests 2, 3, 4: 8-bit, exhaustive in both modes ----
        for (m = 0; m < 2; m = m + 1) begin
            mode = m;
            for (i = 0; i < 131072; i = i + 1) begin
                a = i[7:0]; b = i[15:8]; cin = i[16];
                #1;
                exp_s = expect(a, b, cin, mode);
                if ({c1_simd, c0_simd, s_simd} !== exp_s) begin
                    if (m == 0) e2 = e2 + 1; else e3 = e3 + 1;
                end
                if (m == 0 && {c1_base, c0_base, s_base} !== exp_s) e4 = e4 + 1;
            end
        end
        $display("Test 2 (simd8 mode 0, 131072 vectors): %s  (%0d errors)", e2 == 0 ? "PASS" : "FAIL", e2);
        $display("Test 3 (simd8 mode 1, 131072 vectors): %s  (%0d errors)", e3 == 0 ? "PASS" : "FAIL", e3);
        $display("Test 4 (base8, 131072 vectors)       : %s  (%0d errors)", e4 == 0 ? "PASS" : "FAIL", e4);

        // ---- Test 6: registered adder, random vectors, both modes ----
        for (i = 0; i < 300; i = i + 1) begin
            ta[i] = $random; tb[i] = $random; tc[i] = $random;
        end
        for (m = 0; m < 2; m = m + 1) begin
            rmode = m;
            @(negedge clk);
            for (i = 0; i < 300; i = i + 1) begin
                if (i == 0)  $dumpon;                  // dump the first 12 registered vectors of each mode
                if (i == 12) $dumpoff;
                ra = ta[i]; rb = tb[i]; rcin = tc[i];
                @(posedge clk); @(posedge clk); #1;
                exp_s = expect(ta[i], tb[i], tc[i], rmode);
                if ({rc1, rc0, rsum} !== exp_s) e6 = e6 + 1;
                @(negedge clk);
            end
        end
        $display("Test 6 (simd8_top registered, 600 vectors): %s  (%0d errors)", e6 == 0 ? "PASS" : "FAIL", e6);

        errors = errors + e1 + e2 + e3 + e4 + e6;
        $display("TOTAL ERRORS = %0d", errors);
        $finish;
    end
endmodule
