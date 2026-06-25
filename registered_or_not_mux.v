module registered_or_not_mux(clk,rst,cenable,x,out);
parameter XREG = 1;
parameter WIDTH = 18;
parameter RSTTYPE = "SYNC";
input clk,rst,cenable;
input [WIDTH-1:0] x;
reg [WIDTH-1:0] x_reg;
output [WIDTH-1:0] out;

assign out = (XREG == 1)? x_reg : x;

generate
if(RSTTYPE == "SYNC")begin
always @(posedge clk) begin
    if(rst) 
    x_reg <= 0;
    else if(cenable)
    x_reg <= x;    
end
end
else begin 
    always @(posedge clk or posedge rst) begin
    if(rst) 
    x_reg <= 0;
    else if(cenable)
    x_reg <= x;    
end
end
endgenerate
endmodule