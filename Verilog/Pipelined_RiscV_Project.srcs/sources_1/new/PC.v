`timescale 1ns / 1ps

module PC(
    input clk,
    input rst,
    input [31:0] NextPC,
    output reg [31:0] PC
);

reg started;
always @(posedge clk or posedge rst) begin
    if (rst) begin
        PC <= 32'd0;
        started <= 1'b0;
    end
    else if (!started)
        started <= 1'b1;        // skip the first edge after reset
    else
        PC <= NextPC;
end


endmodule
