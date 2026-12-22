module suite #(parameter W=8)(input wire clk,output reg finished);
 reg reset,start;
 reg signed [W-1:0] x,y;
 wire [5:0] done,busy;
 wire signed [2*W-1:0] p[0:2];
 wire signed [W-1:0] q[0:2],r[0:2];
 wire [2:0] z,o;
 for(genvar i=0;i<3;i++) begin: variants
   multiplier #(W,i+1) m(clk,reset,start,x,y,busy[i],done[i],p[i]);
   divider #(W,i+1) d(clk,reset,start,x,y,busy[i+3],done[i+3],q[i],r[i],z[i],o[i]);
 end
 localparam [W-1:0] MINVAL={1'b1,{(W-1){1'b0}}};
 integer tests;
 task automatic check(input signed [W-1:0] a,b);
   reg signed [2*W-1:0] prod;
   reg signed [W-1:0] quo,remn;
   reg ov;
   reg [5:0] expected;
   begin
     x=a; y=b; start=1;
     prod=a*b; ov=(a==MINVAL && b=='1);
     if(b==0) begin quo=-1; remn=a; end
     else if(ov) begin quo=MINVAL; remn=0; end
     else begin quo=a/b; remn=a%b; end
     @(negedge clk); start=0; x=0; y=0;
     for(integer t=0;t<=W+2;t++) begin
       expected={t==W/2+1,t==W+1,t==W+1,t==1,t==W/2,t==W};
       if(done!==expected || busy!=={t<W/2+1,t<W+1,t<W+1,t<1,t<W/2,t<W})
         $fatal(1,"Timing W=%0d t=%0d done=%b busy=%b",W,t,done,busy);
       for(integer k=0;k<3;k++) begin
         if(done[k] && p[k]!==prod) $fatal(1,"A%0d W=%0d x=%d y=%d got %d expected %d",k+1,W,a,b,p[k],prod);
         if(done[k+3] && {q[k],r[k],z[k],o[k]}!=={quo,remn,b==0,ov})
           $fatal(1,"B%0d W=%0d x=%d y=%d got %d %d expected %d %d",k+1,W,a,b,q[k],r[k],quo,remn);
       end
       @(negedge clk);
     end
     tests=tests+1;
   end
 endtask
 reg [127:0] u,v;
 initial begin
   finished=0; tests=0; reset=1; start=0;
   repeat(2) @(negedge clk);
   reset=0;
   check(MINVAL,-1); check(MINVAL,MINVAL); check(MINVAL,1);
   check(MINVAL,0); check(~MINVAL,~MINVAL); check(-37,5);
   check(37,-5); check(-37,-5); check(0,0); check(-1,MINVAL);
   if(W==8) begin
     for(integer i=0;i<256;i++)
       for(integer j=0;j<256;j++) check(W'(i),W'(j));
   end else repeat(1000) begin
     u={$urandom,$urandom,$urandom,$urandom};
     v={$urandom,$urandom,$urandom,$urandom};
     check(u[W-1:0],v[W-1:0]);
   end
   $display("PASS W=%0d pairs=%0d all six designs",W,tests);
   finished=1;
 end
endmodule
module tb;
 reg clk=0;
 always #5 clk=~clk;
 wire [4:0] f;
 for(genvar i=0;i<5;i++) begin: widths
   suite #(8<<i) s(clk,f[i]);
 end
 initial begin wait(&f); $display("ALL PASSED"); $finish; end
endmodule
