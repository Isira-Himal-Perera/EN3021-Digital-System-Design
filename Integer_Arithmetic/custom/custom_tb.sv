`timescale 1ns/1ps
// Match the Quartus top-level entity (A1, A2, A3, B1, B2 or B3).
`define MODEL B1
module custom_tb;
    localparam int W = 16;
    localparam logic signed [W-1:0] INPUT_A = 65;
    localparam logic signed [W-1:0] INPUT_B = 20;

    bit clk, rst, start;
    logic signed [W-1:0] a, b;
    wire busy, done;
    wire signed [2*W-1:0] y;
    wire signed [W-1:0] quotient = y[W-1:0];
    wire signed [W-1:0] remainder = y[2*W-1:W];
    `MODEL #(.W(W)) dut (.*);

    `define NAME_OF(m) `"m`"
    localparam string MODEL_NAME = `NAME_OF(`MODEL);
    logic signed [2*W-1:0] expected;
    logic signed [W-1:0] q, r;
    int cycles;
    always #5 clk = ~clk;

    initial begin
        a = INPUT_A;
        b = INPUT_B;
        rst = 1;
        @(negedge clk);
        rst = 0;
        start = 1;
        @(negedge clk);
        start = 0;
        // Check immediately for division by zero, then wait at most W cycles.
        while (done !== 1'b1 && cycles < W) begin
            @(negedge clk);
            cycles++;
        end
        if (done !== 1'b1) $fatal(1, "Timeout waiting for done");
        if (MODEL_NAME[0] == "A") begin
            expected = a * b;
            $display("%s: %0d * %0d = %0d", MODEL_NAME, a, b, y);
        end else begin
            // Keep the unsigned all-ones literal out of the signed division.
            if (b == 0) begin
                q = '1;
                r = a;
            end else begin
                q = a / b;
                r = a % b;
            end
            expected = {r, q};
            $display("%s: %0d / %0d => quotient=%0d remainder=%0d",
                     MODEL_NAME, a, b, quotient, remainder);
        end
        if (y !== expected) $fatal(1, "Expected %h, got %h", expected, y);
        $display("PASS W=%0d cycles=%0d", W, cycles);
        @(negedge clk);
        $stop;
    end
endmodule
`undef MODEL
`undef NAME_OF
