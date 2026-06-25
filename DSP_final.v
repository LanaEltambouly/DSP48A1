module DSP_final(A,B,D,C,BCIN,PCIN,opmode,clk,carryin,CEOPMODE,CEP,CEA,CEB,CED,CEM,CEC,CECARRYIN,
RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,M,p_out,carryout_out,carryoutf,BCOUT,PCOUT); 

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
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";

input [17:0] A, B, D, BCIN;
input [47:0] C;
input [7:0] opmode;
input [47:0] PCIN;
input CEOPMODE, CEP, CEA, CEB, CED, CEM, CEC, CECARRYIN;
input RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;
input clk, carryin;

output [35:0] M;
output [47:0] p_out;
output carryout_out, carryoutf;
output [17:0] BCOUT;
output [47:0] PCOUT;

//reg & wire part
wire [17:0] d_out, a_out1, b_out1, a_out2, b_out2;
reg [17:0] b_choice; 
wire [47:0] c_out, concat;
wire [7:0] opmode_out;
reg [17:0] pre_op_result, mux1_out;
wire [35:0] mult_result, mult_result_out;
reg [47:0] P;
reg carry_choice;
wire carryin_out;
reg carryout;
reg [47:0] X_out, Z_out;

//instantiations
registered_or_not_mux #(OPMODEREG,8,RSTTYPE) for_opmode(clk,RSTOPMODE,CEOPMODE,opmode,opmode_out);
registered_or_not_mux #(A0REG,18,RSTTYPE) for_A1(clk,RSTA,CEA,A,a_out1);
registered_or_not_mux #(B0REG,18,RSTTYPE) for_B1(clk,RSTB,CEB,B,b_out1);
registered_or_not_mux #(CREG,48,RSTTYPE) for_C(clk,RSTC,CEC,C,c_out);
registered_or_not_mux #(DREG,18,RSTTYPE) for_D(clk,RSTD,CED,D,d_out);
registered_or_not_mux #(A1REG,18,RSTTYPE) for_A2(clk,RSTA,CEA,a_out1,a_out2);
registered_or_not_mux #(B1REG,18,RSTTYPE) for_B2(clk,RSTB,CEB,mux1_out,b_out2);
registered_or_not_mux #(MREG,36,RSTTYPE) for_M(clk,RSTM,CEM,mult_result,mult_result_out);
registered_or_not_mux #(PREG,48,RSTTYPE) for_P(clk,RSTP,CEP,P,p_out);
registered_or_not_mux #(CARRYINREG,1,RSTTYPE) CYI(clk,RSTCARRYIN,CECARRYIN,carry_choice,carryin_out);
registered_or_not_mux #(CARRYOUTREG,1,RSTTYPE) CYO(clk,RSTCARRYIN,CECARRYIN,carryout,carryout_out);


//B_mux
always @(*) begin
    case (B_INPUT)
    "DIRECT": b_choice = B;
    "CASCADE": b_choice = BCIN;
        default: b_choice = 0;
    endcase
end

//internal mux
always @(*) begin
    case(opmode_out[4]) 
    1'b1: mux1_out = pre_op_result;
    1'b0: mux1_out = b_out1;
    default: mux1_out = 0;
endcase 
end

//carry_in mux
always @(*) begin
    case(CARRYINSEL) 
    "CARRYIN": carry_choice = carryin;
    "OPMODE5": carry_choice = opmode_out[5];
    default: carry_choice = 0;
    endcase
end

//mux_x
always @(*) begin
    case(opmode_out[1:0]) 
    2'b00: X_out = 0;
    2'b01: X_out = {12'h0,mult_result_out};
    2'b10: X_out = PCOUT;
    2'b11: X_out = concat;
    default: X_out = 0;
    endcase
end

//mux_z
always @(*) begin
    case(opmode_out[3:2]) 
    2'b00: Z_out = 0;
    2'b01: Z_out = PCIN;
    2'b10: Z_out = p_out;
    2'b11: Z_out = c_out;
    default: Z_out = 0;
    endcase
end


//pre_op
always @(*) begin
    case(opmode_out[6]) 
    1'b1: pre_op_result = d_out - b_out1 ;
    1'b0: pre_op_result = d_out + b_out1 ;
    default: pre_op_result = 0;
endcase 
end

//post op
always @(*) begin
    case(opmode_out[7]) 
    1'b0: {carryout, P} = Z_out + X_out + carryin_out;
    1'b1: {carryout, P} = Z_out - X_out - carryin_out;
    default: {carryout, P} = 0;
    endcase
end
 

//Assign Statements
assign BCOUT = b_out2;
assign concat = {d_out[11:0],a_out2,b_out2};
assign mult_result = a_out2 * b_out2;
assign M = mult_result_out;
assign PCOUT = p_out;
assign carryoutf = carryout_out;

endmodule