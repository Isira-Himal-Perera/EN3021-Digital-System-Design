`timescale 1ns/1ps
module input_skew_buffer_tb;
    logic clk = 0, rst_n = 0, enable, mem_rd_en;
    logic [0:6][15:0] din, dout;
    logic [0:6][15:0] history [0:5];

    input_skew_buffer dut (.*);
    always #5 clk = ~clk;

    initial begin
        foreach (history[i]) history[i] = '0;
        @(negedge clk);
        rst_n = 1;
        for (int t = 0; t < 40; t++) begin
            enable = t % 4 != 3;
            mem_rd_en = t % 13 < 7;
            for (int i = 0; i < 7; i++) din[i] = $urandom;
            if (enable) begin
                for (int j = 5; j > 0; j--) history[j] = history[j-1];
                history[0] = mem_rd_en ? din : '0;
            end
            @(negedge clk);
            if (dout[0] !== (mem_rd_en ? din[0] : '0)) $fatal(1, "Lane 0");
            for (int i = 1; i < 7; i++)
                if (dout[i] !== history[i-1][i]) $fatal(1, "Lane %0d step %0d", i, t);
        end
        $display("PASS skew");
        $finish;
    end
endmodule
