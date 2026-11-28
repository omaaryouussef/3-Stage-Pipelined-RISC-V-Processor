`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 02:23:01 PM
// Design Name: 
// Module Name: ClockDivider
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ClockDivider(
    input clk,
    input rst,
    output reg slwClk
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            slwClk <= 1'b0;
        else
            slwClk <= ~slwClk;
    end

endmodule

