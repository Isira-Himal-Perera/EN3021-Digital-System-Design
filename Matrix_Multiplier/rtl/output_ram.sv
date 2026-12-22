`timescale 1ns/1ps

module output_ram #(
    parameter int ARRAY_SIZE = 7,
    parameter int ACC_WIDTH  = 36,
    parameter int ADDR_WIDTH = $clog2(ARRAY_SIZE)
)(
    input  logic                                                clk,
    input  logic                                                rst_n,

    input  logic                                                write_en,
    input  logic [0:ARRAY_SIZE-1][0:ARRAY_SIZE-1][ACC_WIDTH-1:0] c_matrix,

    input  logic [ADDR_WIDTH-1:0]                               rd_addr,
    output logic [0:ARRAY_SIZE-1][ACC_WIDTH-1:0]                dout
);

    logic [0:ARRAY_SIZE-1][0:ARRAY_SIZE-1][ACC_WIDTH-1:0] saved;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            saved <= '0;
        else if (write_en)
            saved <= c_matrix;
    end

    // Forward the completed row during done, before the snapshot is clocked in.
    assign dout = write_en ? c_matrix[rd_addr] : saved[rd_addr];
endmodule
