module DSP_final_tb();
parameter A0REG = 0;
parameter A1REG = 1;
parameter B0REG = 0;
parameter B1REG = 1;
parameter CREG = 1;
parameter DREG = 1;
parameter MREG = 1;
parameter PREG = 1;
parameter CARRYINREG = 1;
parameter CARRYOUTREG = 1; 
parameter OPMODEREG = 1;
parameter CARRYINSEL = "OPMODE5";
parameter B_reg = "DIRECT";
parameter RSTTYPE = "SYNC";

reg [17:0] A, B, D, BCIN;
reg [47:0] C, PCIN;
reg [7:0] opmode;
reg clk, carryin;
reg CEOPMODE, CEP, CEA, CEB, CED, CEM, CEC, CECARRYIN;
reg RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;

wire [35:0] M_dut;
wire [47:0] p_out_dut;
wire carryout_out_dut, carryoutf_dut;
wire [17:0] BCOUT_dut;
wire [47:0] PCOUT_dut;




DSP_final DUT (.A(A), .B(B), .D(D), .C(C), .BCIN(BCIN), .PCIN(PCIN), .opmode(opmode),
.clk(clk), .carryin(carryin), .CEOPMODE(CEOPMODE), .CEP(CEP), .CEA(CEA), .CEB(CEB),
.CED(CED), .CEM(CEM), .CEC(CEC), .CECARRYIN(CECARRYIN),
.RSTA(RSTA), .RSTB(RSTB), .RSTC(RSTC), .RSTCARRYIN(RSTCARRYIN),
.RSTD(RSTD), .RSTM(RSTM), .RSTOPMODE(RSTOPMODE), .RSTP(RSTP),
.M(M_dut), .p_out(p_out_dut), .carryout_out(carryout_out_dut),
.carryoutf(carryoutf_dut), .BCOUT(BCOUT_dut), .PCOUT(PCOUT_dut));


initial begin
clk = 0;
forever #1 clk = ~clk;
end


initial begin
RSTA=1; RSTB=1; RSTC=1; RSTCARRYIN=1; RSTD=1;
RSTM=1; RSTOPMODE=1; RSTP=1;
CEOPMODE=0; CEP=0; CEA=0; CEB=0; CED=0; CEM=0; CEC=0; CECARRYIN=0;

repeat(20) begin
A = $random; B = $random; C = $random; D = $random;
BCIN = $random; PCIN = $random;
opmode = $random; carryin = $random;
@(negedge clk);
if (M_dut != 0 || p_out_dut != 0 || carryout_out_dut != 0 || carryoutf_dut != 0 || BCOUT_dut != 0 || PCOUT_dut != 0) begin
$display("Failed Reset");
$stop;
end
end

RSTA=0; RSTB=0; RSTC=0; RSTCARRYIN=0; RSTD=0;
RSTM=0; RSTOPMODE=0; RSTP=0;
CEOPMODE=1; CEP=1; CEA=1; CEB=1; CED=1;
CEM=1; CEC=1; CECARRYIN=1;

repeat(20) begin
opmode = 8'b11011101; A = 18'd20; B = 18'd10; C = 48'd350; D = 18'd25;
BCIN = $random; PCIN = $random; carryin = $random;
repeat(4) @(negedge clk);
if (BCOUT_dut != 18'h000F || M_dut != 36'h012C || PCOUT_dut != 48'h32 || p_out_dut != 48'h32) begin
$display("Wrong Output");
$stop;
end
end


repeat(20) begin
opmode = 8'b00010000; A = 18'd20; B = 18'd10; C = 48'd350; D = 18'd25;
BCIN = $random; PCIN = $random; carryin = $random;
repeat(3) @(negedge clk);
if (BCOUT_dut != 18'h0023 || M_dut != 36'h02BC || PCOUT_dut != 0 || p_out_dut != 0) begin
$display("Wrong Output");
$stop;
end
end


repeat(20) begin
opmode = 8'b00001010; A = 18'd20; B = 18'd10; C = 48'd350; D = 18'd25;
BCIN = $random; PCIN = $random; carryin = $random;
repeat(3) @(negedge clk);
if (BCOUT_dut != 18'h000A || M_dut != 36'h00C8 || PCOUT_dut != p_out_dut || carryout_out_dut != carryoutf_dut) begin
$display("Wrong Output");
$stop;
end
end

repeat(20) begin
opmode = 8'b10100111; A = 18'd5; B = 18'd6; C = 48'd350; D = 18'd25;
BCIN = $random; PCIN = 48'd3000; carryin = $random;
repeat(3) @(negedge clk);
if (BCOUT_dut != 18'd6 || M_dut != 36'h001E || PCOUT_dut != 48'hFE6FFFEC0BB1 || 
p_out_dut != 48'hFE6FFFEC0BB1 || carryout_out_dut != 1'b1 || carryoutf_dut != 1'b1) begin
$display("Wrong Output");
$stop;
end
end

$stop;
end
endmodule
