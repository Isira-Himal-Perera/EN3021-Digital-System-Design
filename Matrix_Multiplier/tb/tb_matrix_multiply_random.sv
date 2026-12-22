`timescale 1ns/1ps

module tb_matrix_multiply_random;

    parameter int ARRAY_SIZE = 7;
    parameter int DATA_WIDTH = 16;
    parameter int ACC_WIDTH  = (2 * DATA_WIDTH) + $clog2(ARRAY_SIZE);
    parameter int ADDR_WIDTH = $clog2(ARRAY_SIZE);

    parameter int NUM_TESTS  = 50;

    parameter time CLK_PERIOD = 10ns;

    logic clk;
    logic rst_n;

    logic start;
    logic busy;
    logic done;

    logic wr_en_a;
    logic [ADDR_WIDTH-1:0]                wr_addr_a;
    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] wr_data_a;

    logic wr_en_b;
    logic [ADDR_WIDTH-1:0]                wr_addr_b;
    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] wr_data_b;

    logic [ADDR_WIDTH-1:0]                rd_matrix_id;
    logic [0:ARRAY_SIZE-1][ACC_WIDTH-1:0] matrix_c_out;

    logic signed [DATA_WIDTH-1:0] a [ARRAY_SIZE][ARRAY_SIZE];
    logic signed [DATA_WIDTH-1:0] b [ARRAY_SIZE][ARRAY_SIZE];
    localparam logic signed [DATA_WIDTH-1:0] MIN_VAL = {1'b1, {DATA_WIDTH-1{1'b0}}};
    localparam logic signed [DATA_WIDTH-1:0] MAX_VAL = ~MIN_VAL;

    matrix_multiplier #(
        .ARRAY_SIZE(ARRAY_SIZE), .DATA_WIDTH(DATA_WIDTH),
        .ACC_WIDTH(ACC_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (.*);

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    task automatic check_rows;
        longint expected;
        for (int r = 0; r < ARRAY_SIZE; r++) begin
            rd_matrix_id = ADDR_WIDTH'(r);
            #100ps;
            for (int c = 0; c < ARRAY_SIZE; c++) begin
                expected = 0;
                for (int k = 0; k < ARRAY_SIZE; k++)
                    expected += longint'(a[r][k]) * longint'(b[k][c]);
                if ($signed(matrix_c_out[c]) !== expected)
                    $fatal(1, "C[%0d,%0d] expected %0d got %0d",
                           r, c, expected, $signed(matrix_c_out[c]));
            end
        end
    endtask

    initial begin
        rst_n = 0;
        start = 0;
        wr_en_a = 0;
        wr_en_b = 0;
        rd_matrix_id = '0;
        repeat (2) @(negedge clk);
        rst_n = 1;
        for (int t = 0; t < NUM_TESTS + 4; t++) begin
            for (int r = 0; r < ARRAY_SIZE; r++) begin
                for (int c = 0; c < ARRAY_SIZE; c++) begin
                    case (t)
                        0: begin a[r][c] = MIN_VAL; b[r][c] = MIN_VAL; end
                        1: begin a[r][c] = MIN_VAL; b[r][c] = MAX_VAL; end
                        2: begin a[r][c] = '0; b[r][c] = MAX_VAL; end
                        3: begin a[r][c] = (r == c); b[r][c] = r - c; end
                        default: begin a[r][c] = $urandom; b[r][c] = $urandom; end
                    endcase
                end
            end
            wr_en_a = 1;
            wr_en_b = 1;
            for (int k = 0; k < ARRAY_SIZE; k++) begin
                wr_addr_a = ADDR_WIDTH'(k);
                wr_addr_b = ADDR_WIDTH'(k);
                for (int j = 0; j < ARRAY_SIZE; j++) begin
                    wr_data_a[j] = a[j][k];
                    wr_data_b[j] = b[k][j];
                end
                @(negedge clk);
            end
            wr_en_a = 0;
            wr_en_b = 0;
            start = 1;
            @(negedge clk);
            start = 0;
            for (int cycle = 0; cycle < 3*ARRAY_SIZE; cycle++) begin
                if ({busy, done} !== 2'b10) $fatal(1, "Bad busy at cycle %0d", cycle);
                start = (cycle == 2); // Must be ignored while busy.
                @(negedge clk);
            end
            if ({busy, done} !== 2'b01) $fatal(1, "Missing done");
            check_rows();
            if (t == 0) begin
                // Reuse the loaded operands at the earliest possible restart.
                start = 1;
                @(negedge clk);
                start = 0;
                if ({busy, done} !== 2'b10) $fatal(1, "Restart rejected");
                check_rows();
                repeat (3*ARRAY_SIZE) @(negedge clk);
                if ({busy, done} !== 2'b01) $fatal(1, "Restart timing");
                check_rows();
            end
            @(negedge clk);
            if ({busy, done} !== 2'b00) $fatal(1, "Expected idle");
            check_rows();
        end
        start = 1;
        repeat (3) @(negedge clk);
        start = 0;
        rst_n = 0;
        #1;
        if ({busy, done, matrix_c_out} !== '0) $fatal(1, "Reset during compute");
        $display("PASS N=%0d W=%0d cases=%0d cycles=%0d",
                 ARRAY_SIZE, DATA_WIDTH, NUM_TESTS+4, 3*ARRAY_SIZE);
        $finish;
    end
endmodule
