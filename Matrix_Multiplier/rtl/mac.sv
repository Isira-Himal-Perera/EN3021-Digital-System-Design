`timescale 1ns/1ps

module mac #(
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH  = (2 * DATA_WIDTH) + 4,
    parameter bit PIPELINE_PRODUCT = 0
)(
    input  logic                    clk,
    input  logic                    rst_n,

    input  logic                    clr_acc,
    input  logic                    enable,

    input  logic [DATA_WIDTH-1:0]   a_in,
    input  logic [DATA_WIDTH-1:0]   b_in,

    output logic [DATA_WIDTH-1:0]   a_out,
    output logic [DATA_WIDTH-1:0]   b_out,

    output logic [ACC_WIDTH-1:0]    acc_out
);

    logic signed [2*DATA_WIDTH-1:0] product, addend;
    assign product = $signed(a_out) * $signed(b_out);

    // Split the multiplier and carry chain. Flush the pending product on clear.
    generate
        if (PIPELINE_PRODUCT) begin : gen_product
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    addend <= '0;
                else if (enable)
                    addend <= clr_acc ? '0 : product;
            end
        end else begin : gen_direct
            assign addend = product;
        end
    endgenerate

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out   <= '0;
            b_out   <= '0;
            acc_out <= '0;
        end else if (enable) begin
            a_out   <= a_in;
            b_out   <= b_in;
            acc_out <= clr_acc ? '0 : $signed(acc_out) + ACC_WIDTH'(addend);
        end
    end
endmodule
