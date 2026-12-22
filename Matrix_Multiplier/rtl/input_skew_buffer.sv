`timescale 1ns/1ps

module input_skew_buffer #(
    parameter int ARRAY_SIZE = 7,
    parameter int DATA_WIDTH = 16
)(
    input  logic                                clk,
    input  logic                                rst_n,
    input  logic                                enable,
    input  logic                                mem_rd_en,

    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] din,

    output logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] dout
);

    assign dout[0] = mem_rd_en ? din[0] : '0;

    // Shift zeros after the last input so the next operation starts empty.
    genvar i;
    generate
        for (i = 1; i < ARRAY_SIZE; i++) begin : gen_lane
            logic [0:i-1][DATA_WIDTH-1:0] delay_line;
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    delay_line <= '0;
                else if (enable) begin
                    delay_line[0] <= mem_rd_en ? din[i] : '0;
                    for (int j = 1; j < i; j++)
                        delay_line[j] <= delay_line[j-1];
                end
            end
            assign dout[i] = delay_line[i-1];
        end
    endgenerate
endmodule
