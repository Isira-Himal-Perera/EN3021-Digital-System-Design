`timescale 1ns/1ps

module tb_custom;
    // Edit only this section. Use N = 3, 5 or 7 and enter both matrices by row.
    localparam int N = 3;
    parameter int DATA_WIDTH = 16; // Signed bits per element

    integer A [N][N] = '{
        '{1, 2, 3},
        '{4, 5, 6},
        '{7, 8, 9}
    };
    integer B [N][N] = '{
        '{9, 8, 7},
        '{6, 5, 4},
        '{3, 2, 1}
    };

    localparam int ADDR = $clog2(N);
    localparam int ACC_WIDTH = 2*DATA_WIDTH + ADDR;
    localparam int MIN_VAL = -(1 <<< (DATA_WIDTH-1));
    localparam int MAX_VAL = -MIN_VAL - 1;
    logic clk = 0, rst_n = 0, start = 0, load = 0, busy, done;
    logic [ADDR-1:0] index = 0;
    logic [0:N-1][DATA_WIDTH-1:0] a_col, b_row;
    logic [0:N-1][ACC_WIDTH-1:0] result;

    always #5 clk = ~clk;
    matrix_multiplier #(.ARRAY_SIZE(N), .DATA_WIDTH(DATA_WIDTH)) dut (
        .clk, .rst_n, .start, .busy, .done,
        .wr_en_a(load), .wr_addr_a(index), .wr_data_a(a_col),
        .wr_en_b(load), .wr_addr_b(index), .wr_data_b(b_row),
        .rd_matrix_id(index), .matrix_c_out(result)
    );

    initial begin
        if (N != 3 && N != 5 && N != 7) $fatal(1, "Choose N = 3, 5 or 7");
        if (DATA_WIDTH < 1 || DATA_WIDTH > 16) $fatal(1, "Choose DATA_WIDTH from 1 to 16");
        repeat (2) @(negedge clk);
        rst_n = 1;
        load = 1;
        for (int k = 0; k < N; k++) begin
            index = k;
            for (int j = 0; j < N; j++) begin
                if ($isunknown({A[j][k], B[k][j]}) || A[j][k] < MIN_VAL || A[j][k] > MAX_VAL ||
                    B[k][j] < MIN_VAL || B[k][j] > MAX_VAL)
                    $fatal(1, "Use signed %0d-bit values (%0d to %0d)", DATA_WIDTH, MIN_VAL, MAX_VAL);
                a_col[j] = A[j][k];
                b_row[j] = B[k][j];
            end
            @(negedge clk);
        end
        load = 0;
        start = 1;
        @(negedge clk);
        start = 0;
        repeat (3*N) @(negedge clk);
        if (done !== 1) $fatal(1, "Missing done");

        $display("C = A x B");
        for (int r = 0; r < N; r++) begin
            index = r;
            #1;
            for (int c = 0; c < N; c++) begin
                longint expected;
                expected = 0;
                for (int k = 0; k < N; k++)
                    expected += A[r][k] * B[k][c];
                if ($signed(result[c]) !== expected)
                    $fatal(1, "C[%0d,%0d] expected %0d got %0d",
                           r, c, expected, $signed(result[c]));
                $write(" %0d", $signed(result[c]));
            end
            $display("");
            @(negedge clk);
        end
        $display("PASS %0dx%0d (%0d-bit inputs)", N, N, DATA_WIDTH);
        $finish;
    end
endmodule
