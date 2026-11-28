`timescale 1ns / 1ps

module mux2x1(
    input [31:0] in0,
    input [31:0] in1,
    input sel,
    output [31:0] out
);

assign out = sel ? in1 : in0;

endmodule



//------------------------------------------------------------------------------------------//
// 3-stage pipeline, one instruction issued every slwClk period (2 clk cycles).


module FullDatapath(
        input clk,
        input rst,
        input [1:0] ledSel,
        input [3:0] ssdSel,
        output reg [15:0] leds,
        output reg [12:0] SSD
        );

wire slwClk;

// IF
wire [31:0] PC, NextPC;
wire [31:0] MemAddr, MemWord, MemData_out;

// ID
wire [31:0] IF_ID_PC, IF_ID_Inst;                       // from the IF/ID register (the IR)
wire [31:0] Inst;                                       // instruction coming out of the NOP mux
wire ebreak, Branch, AUIPC, LUI, JAL, JALR, nop;
wire MemRead, MemWrite, RegWrite;
wire ALUSrc1, ALUSrc2;
wire [1:0] wbSrc;
wire [1:0] ALUOp;
wire [31:0] gen_out;
wire [31:0] rs1, rs2;                                   // register values read in ID
wire flush;                                             // cancel the instruction in [IF ID]
wire [12:0] ID_Controls;                                // control signals going into Pipe reg 1

// EX / MEM
wire [31:0] PR1_PC, PR1_RegR1, PR1_RegR2, PR1_Imm, PR1_Inst;
wire PR1_Branch, PR1_JAL, PR1_JALR, PR1_EBREAK, PR1_RegWrite,
     PR1_MemRead, PR1_MemWrite, PR1_ALUSrc1, PR1_ALUSrc2;
wire [1:0] PR1_ALUOp, PR1_wbSrc;
wire [31:0] PR1_PC4;
wire ForwardA, ForwardB;                                // from the ForwardingUnit
wire [31:0] FWD_RegR1, FWD_RegR2;                       // rs1 / rs2 values after forwarding
wire [31:0] ALUOperand1, ALUOperand2;
wire [4:0] ALUSel;
wire [31:0] ALU_out;
wire zeroFlag, overflowFlag, carryFlag, signFlag;
wire branching;
wire [1:0] size;
wire unsignedLoad;

// WB
wire [31:0] PR2_ALU, PR2_MemData, PR2_Imm, PR2_PC4;
wire [4:0] PR2_Rd;
wire PR2_RegWrite;
wire [1:0] PR2_wbSrc;
wire [31:0] rd;                                         // data written back to the register file

// Next PC
wire [31:0] PC_normal, PC_branch, PC_JALR, PC_hold;
wire [1:0] PC_selector;
reg halted;                                             // set once EBREAK reaches [EX M]


// 1. CLOCK DIVIDER
ClockDivider Divider (
    .clk(clk),
    .rst(rst),
    .slwClk(slwClk)
);



// IF Stage ================================================================================

// 2. PROGRAM COUNTER (updates at the end of C1)
PC PCRegister (
    .clk(slwClk),
    .rst(rst),
    .NextPC(NextPC),
    .PC(PC)
);


// 3. SINGLE MEMORY
reg fetchPhase;

always @(negedge clk or posedge rst) begin
    if (rst)
        fetchPhase <= 1'b0;
    else
        fetchPhase <= slwClk;
end

mux2x1 MemAddrMux (
    .in0(ALU_out),
    .in1(PC),
    .sel(fetchPhase),
    .out(MemAddr)
);

Memory UnifiedMemory (
    .clk(slwClk),                           // stores written at the end of C1
    .MemWrite(PR1_MemWrite & ~fetchPhase),  // store belongs to the [EX M] instruction
    .size(size),                            // 0 = byte, 1 = halfword, 2 = word
    .addr(MemAddr),                         // full byte address
    .data_in(FWD_RegR2),                    // rs2 value of the [EX M] instruction (forwarded)
    .data_out(MemWord)
);


// 4. IF/ID REGISTER (the IR)

N_Bit_Register #(.N(64)) IF_ID (
    .clk(clk),
    .rst(rst),
    .load(slwClk),
    .D({PC, MemWord}),
    .Q({IF_ID_PC, IF_ID_Inst})
);



// ID Stage ================================================================================

// 5. CONTROL UNIT (reads the raw instruction, so it can detect NOPs)
ControlUnit Control_Unit (
    .opcode(IF_ID_Inst[6:0]),
    .bit20(IF_ID_Inst[20]),
    .ebreak(ebreak),
    .branch(Branch),
    .auipc(AUIPC),
    .lui(LUI),
    .jal(JAL),
    .jalr(JALR),
    .nop(nop),
    .ALUOp(ALUOp),
    .RegWrite(RegWrite),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .ALUSrc1(ALUSrc1),
    .ALUSrc2(ALUSrc2),
    .wbSrc(wbSrc)
);


// 6. NOP MUX 
mux2x1 NOPMux (
    .in0(IF_ID_Inst),
    .in1(32'h00000013),
    .sel(nop),
    .out(Inst)
);


// 7. REGISTER FILE
RegisterFile Registers (
    .clk(~slwClk),
    .rst(rst),
    .rs1(Inst[19:15]),
    .rs2(Inst[24:20]),
    .rd(PR2_Rd),                  // destination of the [WB] instruction
    .WriteData(rd),
    .RegWrite(PR2_RegWrite),
    .ReadData1(rs1),
    .ReadData2(rs2)
);


// 8. IMMEDIATE GENERATOR
ImmGen ImmediateGenerator (
    .instruction(Inst),
    .immediate(gen_out)
);


// 9. FLUSH
assign flush = branching | PR1_JAL | PR1_JALR | PR1_EBREAK | halted;

assign ID_Controls = flush ? 13'd0 :
                     {Branch, JAL, JALR, ebreak, ALUOp, RegWrite, MemRead, MemWrite, ALUSrc1, ALUSrc2, wbSrc};


// 10. PIPELINE REGISTER 1
N_Bit_Register #(.N(173)) PipelineReg1 (
    .clk(slwClk),
    .rst(rst),
    .load(1'b1),
    .D({ID_Controls,
        IF_ID_PC, rs1, rs2, gen_out, Inst}),
    .Q({PR1_Branch, PR1_JAL, PR1_JALR, PR1_EBREAK, PR1_ALUOp, PR1_RegWrite,
        PR1_MemRead, PR1_MemWrite, PR1_ALUSrc1, PR1_ALUSrc2, PR1_wbSrc,
        PR1_PC, PR1_RegR1, PR1_RegR2, PR1_Imm, PR1_Inst})
);



// EX Stage ================================================================================

// 11. FORWARDING UNIT

ForwardingUnit FwdUnit (
    .rs1(PR1_Inst[19:15]),
    .rs2(PR1_Inst[24:20]),
    .PR2_Rd(PR2_Rd),
    .PR2_RegWrite(PR2_RegWrite),
    .ForwardA(ForwardA),
    .ForwardB(ForwardB)
);


// 12. FORWARDING MUXES (0 = value read in ID, 1 = result in [WB])
mux2x1 ForwardMuxA (
    .in0(PR1_RegR1),
    .in1(rd),
    .sel(ForwardA),
    .out(FWD_RegR1)
);

mux2x1 ForwardMuxB (
    .in0(PR1_RegR2),
    .in1(rd),
    .sel(ForwardB),
    .out(FWD_RegR2)          // also the store data (memory data_in)
);


// 13. ALU FIRST OPERAND MUX
mux2x1 ALUSrcSelector1 (
    .in0(FWD_RegR1),
    .in1(PR1_PC),
    .sel(PR1_ALUSrc1),
    .out(ALUOperand1)
);


// 14. ALU SECOND OPERAND MUX
mux2x1 ALUSrcSelector2 (
    .in0(FWD_RegR2),
    .in1(PR1_Imm),
    .sel(PR1_ALUSrc2),
    .out(ALUOperand2)
);


// 15. ALU CONTROL
ALUControl ALU_Control (
    .ALUOp(PR1_ALUOp),
    .func3(PR1_Inst[14:12]),
    .func7(PR1_Inst[31:25]),
    .opcode(PR1_Inst[6:0]),
    .ALUSel(ALUSel)
);


// 16. ALU
ALU myAlu (
    .in1(ALUOperand1),
    .in2(ALUOperand2),
    .ALUSel(ALUSel),
    .ALUResult(ALU_out),
    .zero(zeroFlag),
    .sign(signFlag),
    .overflow(overflowFlag),
    .carry(carryFlag)
);


// 17. BRANCH UNIT
BranchUnit Branch_Unit (
    .func3(PR1_Inst[14:12]),
    .branch(PR1_Branch),
    .overflow(overflowFlag),
    .zero(zeroFlag),
    .sign(signFlag),
    .carry(carryFlag),
    .BranchResult(branching)
);


// 18. RETURN ADDRESS for JAL / JALR (written back in WB)
assign PR1_PC4 = PR1_PC + 32'd4;



// MEM Stage ===============================================================================

// 19. LOAD / STORE UNIT + LOAD EXTEND
LoadStoreUnit Load_Store_Control (
    .MemRead(PR1_MemRead),
    .MemWrite(PR1_MemWrite),
    .func3(PR1_Inst[14:12]),
    .size(size),
    .unsignedLoad(unsignedLoad)
);

LoadExtend Extender (
    .word(MemWord),
    .byteOffset(ALU_out[1:0]),
    .size(size),
    .unsignedLoad(unsignedLoad),
    .data(MemData_out)
);


// 20. PIPELINE REGISTER 2: [EX M] -> [WB], loads at the end of C1
N_Bit_Register #(.N(136)) PipelineReg2 (
    .clk(slwClk),
    .rst(rst),
    .load(1'b1),
    .D({PR1_RegWrite, PR1_wbSrc, PR1_Inst[11:7], ALU_out, MemData_out, PR1_Imm, PR1_PC4}),
    .Q({PR2_RegWrite, PR2_wbSrc, PR2_Rd, PR2_ALU, PR2_MemData, PR2_Imm, PR2_PC4})
);



// WB Stage ================================================================================

// 21. REGISTER WRITEBACK (goes to the register file, section 7)
mux4x1 WritebackMux (
    .in0(PR2_ALU),
    .in1(PR2_PC4),
    .in2(PR2_MemData),
    .in3(PR2_Imm),
    .sel(PR2_wbSrc),
    .out(rd)
);



// NEXT PC =================================================================================

// 22. PC ADDERS
assign PC_normal = PC + 32'd4;                  // next sequential fetch
assign PC_branch = PR1_PC + PR1_Imm;            // branch / JAL target of the [EX M] instruction
assign PC_JALR = ALU_out & ~(32'd1);


// 23. NEXT PC SELECTOR
always @(posedge slwClk or posedge rst) begin
    if (rst)
        halted <= 1'b0;
    else if (PR1_EBREAK)
        halted <= 1'b1;
end

assign PC_hold = halted ? PC : PR1_PC;

assign PC_selector = (PR1_EBREAK | halted) ? 2'd3 :
                     PR1_JALR ? 2'd1 :
                     (branching || PR1_JAL) ? 2'd2 :
                     2'd0;

mux4x1 PCMux (
    .in0(PC_normal),
    .in1(PC_JALR),
    .in2(PC_branch),
    .in3(PC_hold),
    .sel(PC_selector),
    .out(NextPC)
);


//---------------------------------------------------------------------------------------------------------------------------------//

//SEVEN SEGMENT LOGIC(INPUT:SWITCHES   OUTPUT:LEDS + SSD)
// 24. LED DISPLAY
always @(*) begin
    case (ledSel)
        //Instruction being decoded
        2'b00: leds = Inst[15:0];
        2'b01: leds = Inst[31:16];
        
        //signals used in the IF/ID stage
        2'b10: leds = {
            Branch,
            ebreak,
            AUIPC,
            LUI, 
            JAL, 
            JALR, 
            nop,
            MemRead,
            MemWrite,
            ALUSrc1,
            ALUSrc2,
            RegWrite,
            ALUOp,
            wbSrc,
            flush
           };
        // signals used in the EX/MEM stage
        2'b11: leds = {
            PR1_Branch, 
            PR1_JAL, 
            PR1_JALR, 
            PR1_EBREAK,
            PR1_RegWrite,
            PR1_MemRead, 
            PR1_MemWrite, 
            PR1_ALUSrc1, 
            PR1_ALUSrc2,
            ForwardA, 
            ForwardB,
            branching,
            PR1_ALUOp,
            PR1_wbSrc
           };

        default: leds = 16'd0;
    endcase
end


//25. SEVEN SEGMENT SELECTION
always @(*) begin
    case (ssdSel)
    
        4'b0000: SSD = PC[12:0];
        4'b0001: SSD = PC_normal[12:0];
        4'b0010: SSD = PC_branch[12:0];
        4'b0011: SSD = NextPC[12:0];
        4'b0100: SSD = PR1_RegR1[12:0];
        4'b0101: SSD = PR1_RegR2[12:0];
        4'b0110: SSD = rd[12:0];
        4'b0111: SSD = PR1_Imm[12:0];
        4'b1000: SSD = ALUOperand1[12:0];
        4'b1001: SSD = ALUOperand2[12:0];
        4'b1010: SSD = ALU_out[12:0];
        4'b1011: SSD = MemData_out[12:0]; // Memory word to be loaded
        4'b1100: SSD = Inst[12:0]; // Instruction to be decoded and passed to the EX MEM stage

        default: SSD = 13'd0;
    endcase
end

endmodule