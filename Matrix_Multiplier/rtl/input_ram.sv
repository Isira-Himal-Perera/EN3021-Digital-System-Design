`timescale 1ns/1ps

module input_ram #(
    parameter int ARRAY_SIZE = 7,
    parameter int DATA_WIDTH = 16,
    parameter int ADDR_WIDTH = $clog2(ARRAY_SIZE)
)(
    input  logic                                clk,

    input  logic                                write_en,
    input  logic [ADDR_WIDTH-1:0]               wr_addr,
    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] din,

    input  logic [ADDR_WIDTH-1:0]               rd_addr,
    output logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] dout
);

    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] mem [0:ARRAY_SIZE-1];

    always_ff @(posedge clk) begin
        if (write_en) begin
            mem[wr_addr] <= din;
        end
    end

    assign dout = mem[rd_addr];

endmodule
