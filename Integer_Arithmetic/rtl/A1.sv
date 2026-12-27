// Shift-and-add multiplier
module A1 #(
    parameter integer W = 8
) (
    input  logic                    clk, rst, start,
    input  logic signed [W-1:0]     a, b,
    output logic                    busy, done,
    output logic signed [W+W-1:0]   y
);
    logic [W+W-1:0] acc, x;
    logic [W-1:0] bits_q;
    logic neg;
    logic [$clog2(W)-1:0] i;

    // The current multiplier bit selects either x or zero.
    wire [W+W-1:0] sum = acc + (bits_q[0] ? x : '0);

    always_ff @(posedge clk) begin
        done <= 0;

        if (rst) begin
            busy <= 0;
            y    <= 0;
        end else if (!busy) begin
            if (start) begin
                // Multiply magnitudes and apply the saved sign at completion.
                busy   <= 1;
                i      <= 0;
                acc    <= 0;
                neg    <= a[W-1] ^ b[W-1];
                x      <= {{W{1'b0}}, (a[W-1] ? -a : a)};
                bits_q <= b[W-1] ? -b : b;
            end
        end else begin
            x      <= x << 1;
            bits_q <= bits_q >> 1;
            acc    <= sum;
            i      <= i + 1'b1;

            if (i == W - 1) begin
                busy <= 0;
                done <= 1;
                y    <= neg ? -sum : sum;
            end
        end
    end
endmodule
