
`timescale 1ns / 1ps

module ControlUnit(
input [6:0] opcode,
input bit20,
output reg ebreak,
output reg branch,
output reg auipc,
output reg lui,
output reg jal,
output reg jalr,
output reg nop,
output reg [1:0]ALUOp,
output reg RegWrite,
output reg MemRead,
output reg MemWrite,
output reg ALUSrc1,
output reg ALUSrc2,
output reg [1:0] wbSrc

    );
    
    always@(*) begin
        ALUOp=2'b10;
        MemRead=0;
        MemWrite=0;
        ALUSrc1=0;
        ALUSrc2=0;
        RegWrite=0;
        ebreak=0;
        branch=0;
        auipc=0;
        lui=0;
        jal=0;
        jalr=0;
        nop=0;

        case(opcode)
            7'd51 : begin  //rtype
            RegWrite=1;
            end 
            7'd19 : begin   //itype
            RegWrite=1;
            ALUSrc2=1;
            end
            7'd3 : begin     //load
            MemRead=1;
            RegWrite=1;
            ALUOp=2'b00;
            ALUSrc2=1;
            end
            7'd35 : begin   //sw
            MemWrite=1;
            ALUOp=2'b00;
            ALUSrc2=1;
            end
            7'd99 : begin  //branch signal!
            branch=1;
            ALUOp=2'b01;
            end
            7'd111: begin  //jal
            ALUOp = 2'b00;
            jal=1;
            RegWrite=1;
            end
            7'd103: begin //jalr
            ALUSrc1 = 0;
            ALUOp = 2'b00;
            jalr=1;
            RegWrite=1;
            ALUSrc2=1;
            end
            7'd55: begin  //lui
            lui=1;
            RegWrite=1;
            end
            7'd23: begin //auipc
            auipc=1;
            RegWrite=1;
            ALUSrc2=1;
            ALUSrc1 = 1;
            ALUOp = 2'b00;
            end
            7'd15: begin  //e instructions
            nop=1;
            RegWrite=1;
            ALUSrc2=1;
            ALUOp=2'b10;
            end
            7'd115: begin
            if(bit20 == 1)begin
                ebreak=1;
                nop=0;
                RegWrite=0;
                ALUSrc2=0;
                end
            end
            default: begin
            nop=1;
            RegWrite=1;
            ALUSrc2=1;
            ALUOp=2'b10;
            end
        endcase 

        // assign ALUSrc1 = auipc;
        wbSrc = { MemRead | lui, jal | jalr | lui};
    end 
 
endmodule
