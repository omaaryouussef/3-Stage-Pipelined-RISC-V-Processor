`timescale 1ns / 1ps


module ForwardingUnit(
    input [4:0] rs1,            // source register numbers of the [EX M] instruction
    input [4:0] rs2,
    input [4:0] PR2_Rd,         // destination register of the [WB] instruction
    input PR2_RegWrite,         // does the [WB] instruction write a register?
    output ForwardA,            // forward into the rs1 value
    output ForwardB             // forward into the rs2 value (ALU and store data)
);

assign ForwardA = PR2_RegWrite && (PR2_Rd != 5'd0) && (PR2_Rd == rs1);
assign ForwardB = PR2_RegWrite && (PR2_Rd != 5'd0) && (PR2_Rd == rs2);

endmodule