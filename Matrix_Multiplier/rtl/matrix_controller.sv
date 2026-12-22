`timescale 1ns/1ps

module matrix_controller #(
    parameter int ARRAY_SIZE = 7,
    parameter int ADDR_WIDTH = $clog2(ARRAY_SIZE)
)(
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  start,
    output logic                  busy,
    output logic                  done,

    output logic                  clr_acc,
    output logic                  mac_en,

    output logic                  skew_en,
    output logic                  mem_rd_en,
    output logic                  mem_wr_en,
    output logic [ADDR_WIDTH-1:0] rd_addr_cnt
);

    // Last operands reach the far corner on edge 3N-2, then multiply and add.
    localparam int STEPS = 3 * ARRAY_SIZE;
    localparam int COUNT_WIDTH = $clog2(STEPS);
    logic [COUNT_WIDTH-1:0] step;

    assign mac_en     = busy;
    assign skew_en    = busy && step < 2 * ARRAY_SIZE - 1;
    assign clr_acc    = busy && step == 0;
    assign mem_wr_en  = done;

    // Keep the RAM address and input mask off the step-counter decode path.
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_addr_cnt <= '0;
            mem_rd_en   <= 1'b0;
        end else if (!busy) begin
            rd_addr_cnt <= '0;
            mem_rd_en   <= start;
        end else if (mem_rd_en) begin
            if (rd_addr_cnt == ARRAY_SIZE - 1)
                mem_rd_en <= 1'b0;
            else
                rd_addr_cnt <= rd_addr_cnt + 1'b1;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 1'b0;
            done <= 1'b0;
            step <= '0;
        end else begin
            done <= 1'b0;
            if (!busy) begin
                busy <= start;
                step <= '0;
            end else if (step == STEPS - 1) begin
                busy <= 1'b0;
                done <= 1'b1;
            end else begin
                step <= step + 1'b1;
            end
        end
    end
endmodule
