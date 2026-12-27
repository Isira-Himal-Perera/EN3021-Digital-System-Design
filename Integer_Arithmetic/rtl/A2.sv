// Iterative radix-4 Booth multiplier
module A2 #(
    parameter integer W = 8
) (
    input  logic                    clk, rst, start,
    input  logic signed [W-1:0]     a, b,
    output logic                    busy, done,
    output logic signed [W+W-1:0]   y
);
    logic [W+W-1:0] acc, x, term;
    logic signed [W:0] rec;
    logic [$clog2(W)-2:0] i;

    // Booth digit = -2*rec[2] + rec[1] + rec[0].
    always_comb case (rec[2:0])
        3'b001, 3'b010: term = x;
        3'b011:         term = x << 1;
        3'b100:         term = -(x << 1);
        3'b101, 3'b110: term = -x;
        default:        term = '0;
    endcase

    always_ff @(posedge clk) begin
        done <= 0;

        if (rst) begin
            busy <= 0;
            y    <= 0;
        end else if (!busy) begin
            if (start) begin
                busy <= 1;
                i    <= 0;
                acc  <= 0;
                x    <= {{W{a[W-1]}}, a};
                rec  <= {b, 1'b0};  // Initial overlap bit
            end
        end else begin
            x   <= x << 2;
            rec <= rec >>> 2;
            acc <= acc + term;
            i   <= i + 1'b1;

            if (i == (W >> 1) - 1) begin
                busy <= 0;
                done <= 1;
                // Include the final term before acc updates.
                y <= acc + term;
            end
        end
    end
endmodule
