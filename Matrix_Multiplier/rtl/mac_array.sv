`timescale 1ns/1ps

module mac_array #(
    parameter int ARRAY_SIZE = 7,
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH  = (2 * DATA_WIDTH) + 4,
    parameter bit PIPELINE_PRODUCT = 0
)(
    input  logic                                                clk,
    input  logic                                                rst_n,

    input  logic                                                clr_acc,
    input  logic                                                enable,

    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]               a_vec,
    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]               b_vec,

    output logic [0:ARRAY_SIZE-1][0:ARRAY_SIZE-1][ACC_WIDTH-1:0] c_matrix
);

    logic [DATA_WIDTH-1:0] a_pipe [0:ARRAY_SIZE-1][0:ARRAY_SIZE];
    logic [DATA_WIDTH-1:0] b_pipe [0:ARRAY_SIZE][0:ARRAY_SIZE-1];

    genvar r, c;
    generate
        for (r = 0; r < ARRAY_SIZE; r++) begin : gen_a_boundary
            assign a_pipe[r][0] = a_vec[r];
        end

        for (c = 0; c < ARRAY_SIZE; c++) begin : gen_b_boundary
            assign b_pipe[0][c] = b_vec[c];
        end
    endgenerate

    generate
        for (r = 0; r < ARRAY_SIZE; r++) begin : gen_row
            for (c = 0; c < ARRAY_SIZE; c++) begin : gen_col

                mac #(
                    .DATA_WIDTH       (DATA_WIDTH),
                    .ACC_WIDTH        (ACC_WIDTH),
                    .PIPELINE_PRODUCT (PIPELINE_PRODUCT)
                ) u_mac (
                    .clk     (clk),
                    .rst_n   (rst_n),
                    .clr_acc (clr_acc),
                    .enable  (enable),
                    .a_in    (a_pipe[r][c]),
                    .b_in    (b_pipe[r][c]),
                    .a_out   (a_pipe[r][c+1]),
                    .b_out   (b_pipe[r+1][c]),
                    .acc_out (c_matrix[r][c])
                );

            end
        end
    endgenerate
endmodule
