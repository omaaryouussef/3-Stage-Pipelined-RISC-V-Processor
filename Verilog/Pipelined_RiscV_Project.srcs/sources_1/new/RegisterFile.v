`timescale 1ns / 1ps

module RegisterFile(
    input clk,
    input rst,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] WriteData,
    input RegWrite,
    output [31:0] ReadData1,
    output [31:0] ReadData2
);

reg [31:0] rf [0:31];
integer i;

// Synchronous write and rst
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < 32; i = i + 1)
            rf[i] <= 32'd0;
    end
    else if (RegWrite && rd != 5'd0) begin
        rf[rd] <= WriteData;
    end
end


// Combinational read
assign ReadData1 = (rs1 == 5'd0) ? 32'd0 : rf[rs1];
assign ReadData2 = (rs2 == 5'd0) ? 32'd0 : rf[rs2];

endmodule
