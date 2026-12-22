`timescale 1ns/1ps
module mac_tb;
    logic clk = 0, rst_n = 0, enable, clr_acc;
    logic signed [15:0] a_in, b_in, a_out, b_out;
    logic signed [35:0] acc_out;
    longint sum = 0, pending = 0;
    logic signed [15:0] prev_a = 0, prev_b = 0;

    mac dut (.*);
    always #5 clk = ~clk;

    initial begin
        @(negedge clk);
        rst_n = 1;
        for (int i = 0; i < 100; i++) begin
            enable = i % 5 != 4;
            clr_acc = i % 7 == 0;
            a_in = $urandom;
            b_in = $urandom;
            if (enable) begin
                sum = clr_acc ? 0 : sum + pending;
                pending = longint'(a_in) * longint'(b_in);
                prev_a = a_in;
                prev_b = b_in;
            end
            @(negedge clk);
            if (a_out !== prev_a || b_out !== prev_b || acc_out !== sum)
                $fatal(1, "MAC mismatch step %0d", i);
        end
        $display("PASS MAC");
        $finish;
    end
endmodule
