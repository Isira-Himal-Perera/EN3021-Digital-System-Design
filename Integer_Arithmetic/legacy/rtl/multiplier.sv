// MODE 1 serial, 2 iterative Booth, 3 parallel Booth
module multiplier #(parameter integer W=32, MODE=1)(
 input wire clk, reset, start,
 input wire signed [W-1:0] x,y,
 output reg busy,done,
 output reg signed [2*W-1:0] product);
 localparam N=W/2;
 localparam STEPS=(MODE==1)?W:(MODE==2)?N:1;
 localparam C=$clog2(STEPS+1);
 reg [C-1:0] count;
 reg signed [2*W-1:0] a,acc;
 reg [W:0] b;
 function automatic signed [2*W-1:0] booth(
   input [2:0] digit,input signed [2*W-1:0] v);
   case(digit)
    1,2: booth=v;
    3: booth=v<<1;
    4: booth=-(v<<1);
    5,6: booth=-v;
    default: booth=0;
   endcase
 endfunction
 wire signed [2*W-1:0] result;
 generate
 if(MODE==3) begin: parallel_tree
   // Binary heap with N leaves and root at 1.
   wire signed [2*W-1:0] tree[1:2*N-1];
   for(genvar i=0;i<N;i=i+1) begin: leaves
     assign tree[N+i]=booth(b[2*i +: 3],a) << (2*i);
   end
   for(genvar j=1;j<N;j=j+1) begin: sums
     assign tree[j]=tree[2*j]+tree[2*j+1];
   end
   assign result=tree[1];
 end else if(MODE==2) begin: iterative
   assign result=acc+booth(b[2:0],a);
 end else begin: serial
   // The multiplier sign bit has negative weight.
   assign result=!b[1]?acc:(count==1)?acc-a:acc+a;
 end
 endgenerate
 always @(posedge clk) begin
   if(reset) begin
     busy<=0; done<=0; product<=0;
   end else begin
     done<=0;
     if(!busy && start) begin
       busy<=1; count<=C'(STEPS); acc<=0;
       a<={{W{x[W-1]}},x}; b<={y,1'b0};
     end else if(busy) begin
       if(count==1) begin
         product<=result; busy<=0; done<=1;
       end else begin
         acc<=result; count<=count-1'b1;
         a<=a<<((MODE==1)?1:2);
         b<=b>>((MODE==1)?1:2);
       end
     end
   end
 end
endmodule
