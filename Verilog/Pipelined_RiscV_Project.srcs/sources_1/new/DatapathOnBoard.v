`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2026 03:58:15 PM
// Design Name: 
// Module Name: DatapathOnBoard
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


module DataPathOnBoardP (
    input wire clk,  // 100 MHz clock from pin E3 (SSD driver)
    input wire rclk, // Manual clock for the processor
    input wire rst,  // Processor reset switch
    input wire [1:0] ledSel, // LED selection switches
    input wire [3:0] ssdSel, // SSD selection switches

    output wire [15:0] leds, // 16 board LEDs
    output wire [3:0] Anode, // SSD digit enables
    output wire [6:0] LED_out // SSD segment outputs
);

    wire [12:0] ssd_data;

    FullDatapath pipelined_riscv (
        .clk(rclk),
        .rst(rst),
        .ledSel(ledSel),
        .ssdSel(ssdSel),
        .leds(leds),
        .SSD(ssd_data)
    );
    
    Four_Digit_Seven_Segment_Driver_Optimized ssd_driver (
        .clk(clk),
        .num(ssd_data),
        .Anode(Anode),
        .LED_out(LED_out)
    );

endmodule