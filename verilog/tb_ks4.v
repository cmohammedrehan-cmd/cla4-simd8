`timescale 1ns/1ps
// Testbench for the 4-bit Kogge-Stone adder - Mohammed Rehan C, 2025102051
//
// Test 1: all 512 input combinations; the gate-level adder must equal a + b + cin.
// Test 2: corner cases (full carry propagation, all generate, all kill, zero ...).
// Test 3: the registered adder; each input is applied, and its sum checked one clock later.
// Run: iverilog -o tb_ks4 ks4.v tb_ks4.v && vvp tb_ks4     (waveforms: gtkwave tb_ks4.vcd)
module tb_ks4;
    // ---- adder without registers ----
    reg  [3:0] a, b;
    reg        cin;
    wire [3:0] s_ks, s_ref;
    wire       c_ks, c_ref;
    ks4     dut (a, b, cin, ~cin, s_ks, c_ks);    // gate-level adder
    ks4_beh ref (a, b, cin, s_ref, c_ref);        // reference answer

    // ---- registered adder ----
    reg        clk = 0;
    always #5 clk = ~clk;                         // 10 ns clock
    reg  [3:0] ra, rb;
    reg        rcin;
    wire [3:0] rsum;
    wire       rcout;
    ks4_top dut_r (clk, ra, rb, rcin, rsum, rcout);

    integer i, k, errors;
    reg [4:0] expected;
    reg [8:0] corner [0:5];                       // {cin, b, a} of the corner cases

    initial begin
        $dumpfile("tb_ks4.vcd");
        $dumpvars(0, tb_ks4);
        errors = 0;

        // ---- Test 1: all 512 combinations ----
        for (i = 0; i < 512; i = i + 1) begin
            a = i[3:0];  b = i[7:4];  cin = i[8];
            #1;
            expected = a + b + cin;
            if ({c_ks, s_ks} !== expected || {c_ref, s_ref} !== expected) begin
                $display("FAIL: a=%b b=%b cin=%b  got %b_%b  expected %b_%b",
                         a, b, cin, c_ks, s_ks, expected[4], expected[3:0]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("Test 1 (exhaustive, 512 vectors): PASS");
        else             $display("Test 1 (exhaustive, 512 vectors): FAIL");

        // ---- Test 2: corner cases ----
        corner[0] = {1'b0, 4'b0000, 4'b1111};     // 1111 + 0000 + 0: carry stops
        corner[1] = {1'b1, 4'b0000, 4'b1111};     // 1111 + 0000 + 1: carry runs through every bit
        corner[2] = {1'b1, 4'b1111, 4'b1111};     // all generate
        corner[3] = {1'b1, 4'b0000, 4'b0000};     // all kill
        corner[4] = {1'b0, 4'b0000, 4'b0000};     // zero
        corner[5] = {1'b1, 4'b0111, 4'b1000};     // propagate + generate
        for (k = 0; k < 6; k = k + 1) begin
            a = corner[k][3:0];  b = corner[k][7:4];  cin = corner[k][8];
            #4;
            expected = a + b + cin;
            if ({c_ks, s_ks} !== expected) begin
                $display("FAIL corner %0d: a=%b b=%b cin=%b  got %b_%b", k, a, b, cin, c_ks, s_ks);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("Test 2 (directed vectors): PASS");
        else             $display("Test 2 (directed vectors): FAIL");

        // ---- Test 3: registered adder, result one clock later ----
        @(negedge clk);
        for (i = 0; i < 512; i = i + 1) begin
            ra = i[3:0];  rb = i[7:4];  rcin = i[8];   // set the inputs while the clock is low
            @(posedge clk);                            // input register takes them
            @(posedge clk);                            // output register takes the sum
            #1;
            expected = i[3:0] + i[7:4] + i[8];
            if ({rcout, rsum} !== expected) begin
                $display("FAIL registered: a=%b b=%b cin=%b  got %b_%b", i[3:0], i[7:4], i[8], rcout, rsum);
                errors = errors + 1;
            end
            @(negedge clk);
        end
        if (errors == 0) $display("Test 3 (registered, 512 vectors): PASS");
        else             $display("Test 3 (registered, 512 vectors): FAIL");

        $display("TOTAL ERRORS = %0d", errors);
        $finish;
    end
endmodule
