
`timescale 1ns / 1ps

module BranchUnit(
    input [2:0] func3,
    input branch,
    input overflow,
    input zero,
    input sign,
    input carry,
    output reg BranchResult
);

always @(*) begin
    BranchResult = 0;

    if (branch) begin
        case (func3)
            3'd0: BranchResult = zero;               // BEQ
            3'd1: BranchResult = ~zero;              // BNE
            3'd4: BranchResult = sign ^ overflow;    // BLT
            3'd5: BranchResult = ~(sign ^ overflow); // BGE
            3'd6: BranchResult = ~carry;             // BLTU
            3'd7: BranchResult = carry;              // BGEU
            default: BranchResult = 0;
        endcase
    end
end

endmodule
