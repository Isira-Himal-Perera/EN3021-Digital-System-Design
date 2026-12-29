module bench #(parameter integer W=8)(output bit finished);
 bit clk,rst,start;
 logic signed [W-1:0] a,b;
 wire [5:0] busy,done;
 wire [W+W-1:0] y[0:5];
 A1 #(W) m1(clk,rst,start,a,b,busy[0],done[0],y[0]);
 A2 #(W) m2(clk,rst,start,a,b,busy[1],done[1],y[1]);
 A3 #(W) m3(clk,rst,start,a,b,busy[2],done[2],y[2]);
 B1 #(W) d1(clk,rst,start,a,b,busy[3],done[3],y[3]);
 B2 #(W) d2(clk,rst,start,a,b,busy[4],done[4],y[4]);
 B3 #(W) d3(clk,rst,start,a,b,busy[5],done[5],y[5]);
 integer count;
 task automatic tick;
   #5 clk=1; #5 clk=0;
 endtask
 task automatic check(input logic signed [W-1:0] x,z);
   logic signed [W+W-1:0] product;
   logic signed [W-1:0] q,r;
   integer n;
   product=x*z;
   if(z==0) begin q=-1; r=x; end
   else begin q=x/z; r=x%z; end
   a=x; b=z; start=1;
   for(int t=0;t<=W+1;t++) begin
     tick();
     for(int j=0;j<6;j++) begin
       n=(j>=3 && z==0) ? 0 : j==2 ? 1 : (j==1 || j==5) ? W/2 : W;
       if(done[j] !== (t==n) || busy[j] !== (t<n) ||
          (t>=n && y[j] !== (j<3 ? product : {r,q})))
         $fatal(1,"W=%0d unit=%0d t=%0d a=%h b=%h got=%h mul=%h div=%h busy=%b done=%b",W,j,t,x,z,y[j],product,{r,q},busy[j],done[j]);
     end
     start=0; a='x; b='x;
   end
   count++;
 endtask
 logic [W-1:0] corners[0:9];
 logic [127:0] u,v;
 initial begin
   count=0; rst=1; tick(); rst=0; start=1; a=3; b=2; tick();
   rst=1; tick(); rst=0; start=0;
   if({busy,done} !== '0) $fatal(1,"reset");
   foreach(y[j]) if(y[j]!=='0) $fatal(1,"reset result");
   corners[0]=0; corners[1]=1; corners[2]=-1; corners[3]=2; corners[4]=-2;
   corners[5]=1<<(W-1); corners[6]=corners[5]-1; corners[7]=corners[5]+1;
   corners[8]={W{1'b1}}/3; corners[9]=~corners[8];
   if(W==8) begin
     for(int i=0;i<256;i++) for(int j=0;j<256;j++) check(i,j);
   end else begin
     foreach(corners[i]) for(int j=0;j<10;j++) check(corners[i],corners[j]);
     for(int i=0;i<1000;i++) begin
       u={$urandom,$urandom,$urandom,$urandom};
       v={$urandom,$urandom,$urandom,$urandom};
       check(u,v); check(u,$signed(v[W-1:0])>>>(i%W));
     end
   end
   $display("PASS W=%0d vectors=%0d units=6",W,count);
   finished=1;
 end
endmodule
module tb;
 wire [4:0] f;
 bench #(8) a(f[0]);
 bench #(16) b(f[1]);
 bench #(32) c(f[2]);
 bench #(64) d(f[3]);
 bench #(128) e(f[4]);
 initial begin wait(&f); $display("ALL PASS"); $finish; end
endmodule
