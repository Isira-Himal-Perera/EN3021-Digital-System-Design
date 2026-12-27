// Non-restoring divider
module B2 #(
    parameter integer W = 8
) (
    input  logic                    clk, rst, start,
    input  logic signed [W-1:0]     a, b,
    output logic                    busy, done,
    output logic signed [W+W-1:0]   y
);
    // S is the number of bits per step. N is the number of steps.
    localparam integer S = 1, N = W >> 0;
    logic [$clog2(N)-1:0] i;
    logic [W+1:0] rem_q, den;
    logic [W-1:0] q;
    logic neg_q, neg_r;

    // Bring down the next S dividend bits from the high end of q.
    wire [W+1:0] shifted = {rem_q[W+1-S:0], q[W-1 -: S]};

    // A negative partial remainder calls for addition on the next step.
    wire [W+1:0] next_r = rem_q[W+1] ? shifted + den : shifted - den;
    wire digit = ~next_r[W+1];

    // Only the final output uses the correction. The next cycle uses next_r.
    wire [W+1:0] corrected = next_r[W+1] ? next_r + den : next_r;

    // Quotient digits replace the consumed dividend bits.
    wire [W-1:0] next_q    = {q[W-1-S:0], digit};
    wire [W-1:0] magnitude = corrected[W-1:0];

    always_ff @(posedge clk) begin
        done <= 0;

        if (rst) begin
            busy <= 0;
            y    <= 0;
        end else if (!busy) begin
            if (start) begin
                if (b == 0) begin
                    // Return the dividend as remainder and -1 as quotient.
                    done <= 1;
                    y    <= {a, {W{1'b1}}};
                end else begin
                    busy  <= 1;
                    i     <= 0;
                    rem_q <= 0;
                    den   <= {2'b00, (b[W-1] ? -b : b)};
                    q     <= a[W-1] ? -a : a;
                    neg_q <= a[W-1] ^ b[W-1];
                    neg_r <= a[W-1];
                end
            end
        end else begin
            i     <= i + 1'b1;
            rem_q <= next_r;
            q     <= next_q;

            if (i == N - 1) begin
                busy <= 0;
                done <= 1;
                // Pack the signed remainder above the signed quotient.
                y <= {(neg_r ? -magnitude : magnitude),
                      (neg_q ? -next_q : next_q)};
            end
        end
    end
endmodule
