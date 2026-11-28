`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/15/2026 05:54:25 PM
// Design Name: 
// Module Name: N_Bit_Register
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


module N_Bit_Register #(parameter N = 32)(
    input clk, 
    input rst,
    input load,
    input [N-1: 0] D,
    output reg [N-1: 0] Q
    );
    
    always @(posedge clk or posedge rst) begin 
        if(rst) 
            Q <= {N{1'b0}};
        else if (load)
            Q <= D;
    end
endmodule
