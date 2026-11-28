`timescale 1ns / 1ps

module ALU(
    input [31:0] in1,
    input [31:0] in2,
    input [4:0] ALUSel,
    output reg [31:0] ALUResult,
    output zero,
    output sign,
    output reg overflow,
    output reg carry
);

wire signed [63:0] mul_ss;
wire signed [63:0] mul_su;
wire [63:0] mul_uu;

reg [32:0] temp;

assign mul_ss = $signed(in1) * $signed(in2);
assign mul_su = $signed(in1) * $signed({1'b0, in2});
assign mul_uu = in1 * in2;

// ALU flags
assign zero = (ALUResult == 32'd0);
assign sign = ALUResult[31];

always @(*) begin
    ALUResult = 32'd0;
    overflow = 0;
    carry = 0;
    temp = 33'd0;

    case(ALUSel)
        5'd0: begin // ADD
            temp = {1'b0, in1} + {1'b0, in2};
            ALUResult = temp[31:0];
            carry = temp[32];
            overflow = (~(in1[31] ^ in2[31])) &
                       (in1[31] ^ ALUResult[31]);
        end

        5'd1: begin // SUB
            temp = {1'b0, in1} + {1'b0, ~in2} + 33'd1;
            ALUResult = temp[31:0];
            carry = temp[32];
            overflow = (in1[31] ^ in2[31]) &
                       (in1[31] ^ ALUResult[31]);
        end

        5'd2: ALUResult = in1 << in2[4:0]; 
        5'd3: ALUResult = ($signed(in1) < $signed(in2));
        5'd4: ALUResult = (in1 < in2);
        5'd5: ALUResult = in1 ^ in2;
        5'd6: ALUResult = in1 >> in2[4:0];
        5'd7: ALUResult = $signed(in1) >>> in2[4:0];
        5'd8: ALUResult = in1 | in2;
        5'd9: ALUResult = in1 & in2;

        // RV32M multiplication
        5'd10: ALUResult = mul_ss[31:0];
        5'd11: ALUResult = mul_ss[63:32];
        5'd12: ALUResult = mul_su[63:32];
        5'd13: ALUResult = mul_uu[63:32];

        // RV32M division
        5'd14: begin
            if (in2 == 0)
                ALUResult = 32'hFFFFFFFF;
            else if (in1 == 32'h80000000 && in2 == 32'hFFFFFFFF)
                ALUResult = 32'h80000000;
            else
                ALUResult = $signed(in1) / $signed(in2);
        end

        5'd15: ALUResult = (in2 == 0) ?
                           32'hFFFFFFFF : in1 / in2;

        5'd16: begin
            if (in2 == 0)
                ALUResult = in1;
            else if (in1 == 32'h80000000 && in2 == 32'hFFFFFFFF)
                ALUResult = 32'd0;
            else
                ALUResult = $signed(in1) % $signed(in2);
        end

        5'd17: ALUResult = (in2 == 0) ?
                           in1 : in1 % in2;

        default: ALUResult = 32'd0;
    endcase
end

endmodule
