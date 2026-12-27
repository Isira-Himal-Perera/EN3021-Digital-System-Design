// Parallel Booth multiplier with Wallace reduction
module A3 #(
    parameter integer W = 8
) (
    input  logic                    clk, rst, start,
    input  logic signed [W-1:0]     a, b,
    output logic                    busy, done,
    output logic signed [W+W-1:0]   y
);
    localparam integer P = W + W, R = W >> 1;  // Product width and initial row count
    logic [W-1:0] x;
    logic [W:0] rec;

    // Each group of three rows becomes two. Any leftover rows pass through.
    function automatic integer rows(input integer level);
        integer n;
        begin
            n = R;
            for (integer j = 0; j < level; j = j + 1)
                n = n - n / 3;
            rows = n;
        end
    endfunction

    // L counts combinational Wallace levels, not clock cycles.
    localparam integer L = (W == 8)  ? 2 :
                           (W == 16) ? 4 :
                           (W == 32) ? 6 :
                           (W == 64) ? 8 : 10;

    wire [P-1:0] tree [0:L][0:R-1];
    wire [P-1:0] sx      = {{W{x[W-1]}}, x};
    wire [P-1:0] minus_x = -sx;

    genvar j, l;
    generate
        // Adjacent three-bit windows overlap by one bit.
        for (j = 0; j < R; j = j + 1) begin : booth
            logic [P-1:0] pp;

            always_comb case (rec[j+j +: 3])
                3'b001, 3'b010: pp = sx;
                3'b011:         pp = sx << 1;
                3'b100:         pp = minus_x << 1;
                3'b101, 3'b110: pp = minus_x;
                default:        pp = '0;
            endcase

            // Radix-4 digit j has weight 4^j.
            assign tree[0][j] = pp << (j+j);
        end

        for (l = 0; l < L; l = l + 1) begin : layer
            localparam integer G = rows(l) / 3;

            for (j = 0; j < G; j = j + 1) begin : compressor
                wire [P-1:0] u = tree[l][3*j],
                             v = tree[l][3*j+1],
                             z = tree[l][3*j+2];

                // Store the sum and the carry in separate rows.
                assign tree[l+1][j+j]   = u ^ v ^ z;
                assign tree[l+1][j+j+1] = ((u & v) | (v & z) | (u & z)) << 1;
            end

            for (j = 3*G; j < rows(l); j = j + 1) begin : forward_row
                assign tree[l+1][j-G] = tree[l][j];
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        done <= 0;

        if (rst) begin
            busy <= 0;
            y    <= 0;
        end else if (busy) begin
            busy <= 0;
            done <= 1;
            y    <= tree[L][0] + tree[L][1];
        end else if (start) begin
            busy <= 1;
            x    <= a;
            rec  <= {b, 1'b0};
        end
    end
endmodule
