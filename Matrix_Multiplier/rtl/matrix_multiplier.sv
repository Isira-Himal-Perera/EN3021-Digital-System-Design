`timescale 1ns/1ps

module matrix_multiplier #(
    parameter int ARRAY_SIZE = 7,
    parameter int DATA_WIDTH = 16,
    parameter int ACC_WIDTH  = (2 * DATA_WIDTH) + $clog2(ARRAY_SIZE),
    parameter int ADDR_WIDTH = $clog2(ARRAY_SIZE)
)(
    input  logic                                clk,
    input  logic                                rst_n,

    input  logic                                start,
    output logic                                busy,
    output logic                                done,

    input  logic                                wr_en_a,
    input  logic [ADDR_WIDTH-1:0]               wr_addr_a,
    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] wr_data_a,

    input  logic                                wr_en_b,
    input  logic [ADDR_WIDTH-1:0]               wr_addr_b,
    input  logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0] wr_data_b,

    input  logic [ADDR_WIDTH-1:0]               rd_matrix_id,
    output logic [0:ARRAY_SIZE-1][ACC_WIDTH-1:0]  matrix_c_out
);

    logic [ADDR_WIDTH-1:0]                                rd_addr;

    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]                ram_dout_a;
    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]                ram_dout_b;

    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]                skew_dout_a;
    logic [0:ARRAY_SIZE-1][DATA_WIDTH-1:0]                skew_dout_b;

    logic [0:ARRAY_SIZE-1][0:ARRAY_SIZE-1][ACC_WIDTH-1:0] mac_matrix_out;

    logic                                                 mac_en;
    logic                                                 clr_acc;
    logic                                                 skew_en;
    logic                                                 rd_en;
    logic                                                 capture_en;

    input_ram #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_input_ram_a (
        .clk        (clk),
        .write_en   (wr_en_a),
        .wr_addr    (wr_addr_a),
        .din        (wr_data_a),
        .rd_addr    (rd_addr),
        .dout       (ram_dout_a)
    );

    input_ram #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .DATA_WIDTH (DATA_WIDTH),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_input_ram_b (
        .clk        (clk),
        .write_en   (wr_en_b),
        .wr_addr    (wr_addr_b),
        .din        (wr_data_b),
        .rd_addr    (rd_addr),
        .dout       (ram_dout_b)
    );

    input_skew_buffer #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .DATA_WIDTH (DATA_WIDTH)
    ) u_skew_buffer_a (
        .clk        (clk),
        .rst_n      (rst_n),
        .enable     (skew_en),
        .mem_rd_en  (rd_en),
        .din        (ram_dout_a),
        .dout       (skew_dout_a)
    );

    input_skew_buffer #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .DATA_WIDTH (DATA_WIDTH)
    ) u_skew_buffer_b (
        .clk        (clk),
        .rst_n      (rst_n),
        .enable     (skew_en),
        .mem_rd_en  (rd_en),
        .din        (ram_dout_b),
        .dout       (skew_dout_b)
    );

    matrix_controller #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_controller (
        .clk        (clk),
        .rst_n      (rst_n),
        .start      (start),
        .busy       (busy),
        .done       (done),
        .clr_acc    (clr_acc),
        .mac_en     (mac_en),
        .skew_en    (skew_en),
        .mem_rd_en  (rd_en),
        .mem_wr_en  (capture_en),
        .rd_addr_cnt(rd_addr)
    );

    mac_array #(
        .ARRAY_SIZE (ARRAY_SIZE),
        .DATA_WIDTH (DATA_WIDTH),
        .ACC_WIDTH  (ACC_WIDTH),
        .PIPELINE_PRODUCT (1'b1)
    ) u_mac_array (
        .clk        (clk),
        .rst_n      (rst_n),
        .clr_acc    (clr_acc),
        .enable     (mac_en),
        .a_vec      (skew_dout_a),
        .b_vec      (skew_dout_b),
        .c_matrix   (mac_matrix_out)
    );

    output_ram #(
        .ARRAY_SIZE  (ARRAY_SIZE),
        .ACC_WIDTH   (ACC_WIDTH),
        .ADDR_WIDTH  (ADDR_WIDTH)
    ) u_output_ram (
        .clk         (clk),
        .rst_n       (rst_n),
        .write_en    (capture_en),
        .c_matrix    (mac_matrix_out),
        .rd_addr     (rd_matrix_id),
        .dout        (matrix_c_out)
    );

endmodule
