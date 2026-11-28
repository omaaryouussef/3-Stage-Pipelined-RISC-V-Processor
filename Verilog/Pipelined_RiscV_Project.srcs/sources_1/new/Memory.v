`timescale 1ns / 1ps

// Single-ported, byte-addressable memory shared by instructions and data.

module Memory #(
    parameter ADDR_BITS = 12,        // 2^12 bytes = 4 KB
    parameter INIT_FILE = "C:/Users/omaarmohaamed/Desktop/Pipelined_RiscV_Project/Tests/program.mem"        // optional hex file, one 32-bit word per line
)(
    input clk,
    input MemWrite,
    input [1:0] size,                // 0 = byte, 1 = halfword, 2 = word
    input [31:0] addr,               // byte address
    input [31:0] data_in,
    output [31:0] data_out
);

localparam WORDS = 1 << (ADDR_BITS - 2); //

reg [31:0] mem [0:WORDS-1];

wire [ADDR_BITS-3:0] wordAddr;
wire [1:0] byteOffset;

assign wordAddr = addr[ADDR_BITS-1:2];
assign byteOffset = addr[1:0];

// Read
assign data_out = mem[wordAddr];

reg [3:0] byteEnable;
reg [31:0] writeData;

always @(*) begin
    case (size)
        2'd0: begin // SB
            byteEnable = 4'b0001 << byteOffset;
            writeData = {4{data_in[7:0]}};
        end
        2'd1: begin // SH
            byteEnable = byteOffset[1] ? 4'b1100 : 4'b0011;
            writeData = {2{data_in[15:0]}};
        end
        default: begin // SW
            byteEnable = 4'b1111;
            writeData = data_in;
        end
    endcase
end

// Write
integer i;

always @(posedge clk) begin
    if (MemWrite) begin
        if (byteEnable[0]) mem[wordAddr][7:0]   <= writeData[7:0];
        if (byteEnable[1]) mem[wordAddr][15:8]  <= writeData[15:8];
        if (byteEnable[2]) mem[wordAddr][23:16] <= writeData[23:16];
        if (byteEnable[3]) mem[wordAddr][31:24] <= writeData[31:24];
    end
end

// Initial contents
integer k;

initial begin
    for (k = 0; k < WORDS; k = k + 1)
        mem[k] = 32'd0;

    if (INIT_FILE != "")
        $readmemh(INIT_FILE, mem);

end

endmodule