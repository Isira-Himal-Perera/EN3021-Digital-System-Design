// MODE 1 restoring, 2 non-restoring, 3 radix-4
module divider #(parameter integer W=32, MODE=1)(
 input wire clk,reset,start,
 input wire signed [W-1:0] x,y,
 output reg busy,done,
 output reg signed [W-1:0] quotient,remainder,
 output reg div_zero,overflow);
 localparam STEPS=(MODE==3)?W/2:W;
 localparam C=$clog2(STEPS+1);
 localparam [W-1:0] MINVAL={1'b1,{(W-1){1'b0}}};
 reg [C-1:0] count;
 reg [W-1:0] q,original;
 reg [W+1:0] r,d,d3;
 reg negq,negr,zero,ov;
 wire [W-1:0] mag_y=y[W-1]?-y:y;
 wire [W+1:0] dy={2'b00,mag_y};
 wire [W+1:0] trial=(MODE==3)?{r[W-1:0],q[W-1:W-2]}:
                               {r[W:0],q[W-1]};
 wire [W+1:0] rn;
 wire [W-1:0] qn;
 generate
 if(MODE==3) begin: radix4
   // Select the largest multiple that leaves a nonnegative residual.
   wire [W+1:0] d2=d<<1;
   wire [1:0] digit=trial>=d3?3:trial>=d2?2:trial>=d?1:0;
   assign rn=(digit==3)?trial-d3:(digit==2)?trial-d2:
             (digit==1)?trial-d:trial;
   assign qn={q[W-3:0],digit};
 end else if(MODE==2) begin: nonrestoring
   assign rn=r[W+1]?trial+d:trial-d;
   assign qn={q[W-2:0],~rn[W+1]};
 end else begin: restoring
   wire [W+1:0] diff=trial-d;
   assign rn=diff[W+1]?trial:diff;
   assign qn={q[W-2:0],~diff[W+1]};
 end
 endgenerate
 wire [W+1:0] corrected=(MODE==2 && r[W+1])?r+d:r;
 always @(posedge clk) begin
   if(reset) begin
     busy<=0; done<=0; quotient<=0; remainder<=0; div_zero<=0; overflow<=0;
   end else begin
     done<=0;
     if(!busy && start) begin
       busy<=1; count<=C'(STEPS);
       q<=x[W-1]?-x:x; r<=0; d<=dy; d3<=dy+(dy<<1);
       original<=x; zero<=y==0; ov<=(x==MINVAL && y=='1);
       negq<=x[W-1]^y[W-1]; negr<=x[W-1];
     end else if(busy && count!=0) begin
       r<=rn; q<=qn; count<=count-1'b1;
     end else if(busy) begin
       // Separate output cycle for correction and signed conversion.
       quotient<=zero?'1:(negq?-q:q);
       remainder<=zero?original:(negr?-corrected[W-1:0]:corrected[W-1:0]);
       div_zero<=zero; overflow<=ov; busy<=0; done<=1;
     end
   end
 end
endmodule
