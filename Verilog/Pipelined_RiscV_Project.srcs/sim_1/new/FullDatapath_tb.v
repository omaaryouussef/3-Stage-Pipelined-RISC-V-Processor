`timescale 1ns / 1ps


// Runs program.mem and prints the registers and the stored word at 0x20C.
module FullDatapath_tb();
    reg clk; 
    reg rst;
    
    FullDatapath dut (.clk(clk), .rst(rst));
    
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end
    
initial begin
    rst = 0;
    #1  rst = 1;
    #30 rst = 0;
    #2000 $finish;
end
endmodule
