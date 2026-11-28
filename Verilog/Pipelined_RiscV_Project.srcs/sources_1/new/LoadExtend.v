`timescale 1ns / 1ps

// LoadExtend
// The memory always returns the whole 32-bit word (4 bytes) that contains
// the load address. This module turns that word into the value the load
// instruction should write into the register


module LoadExtend(
    input [31:0] word,          // word read from the memory
    input [1:0] byteOffset,     // addr[1:0]: which byte inside the word
    input [1:0] size,           // from loadstoreunit: 0 = byte, 1 = half, 2 = word
    input unsignedLoad,         // from loadstoreunit: 1 for LBU / LHU
    output reg [31:0] data      // value to write back to the register
);

reg [7:0] selectedByte;
reg [15:0] selectedHalf;

always @(*) begin
    case (byteOffset)
        2'd0: selectedByte = word[7:0];
        2'd1: selectedByte = word[15:8];
        2'd2: selectedByte = word[23:16];
        2'd3: selectedByte = word[31:24];
    endcase

    if (byteOffset[1] == 1'b0)
        selectedHalf = word[15:0];
    else
        selectedHalf = word[31:16];
end

always @(*) begin
    case (size)
        2'd0: begin // LB / LBU
            if (unsignedLoad)
                data = {24'd0, selectedByte};
            else
                data = {{24{selectedByte[7]}}, selectedByte};
        end

        2'd1: begin // LH / LHU
            if (unsignedLoad)
                data = {16'd0, selectedHalf};
            else
                data = {{16{selectedHalf[15]}}, selectedHalf};
        end

        default: begin // LW
            data = word;
        end
    endcase
end

endmodule