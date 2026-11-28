`timescale 1ns / 1ps

module LoadStoreUnit(
    input MemRead,
    input MemWrite,
    input [2:0] func3,

    output reg [1:0] size,
    output reg unsignedLoad
);

always @(*) begin
    size = 2'd2;       // Default word
    unsignedLoad = 0;

    if (MemRead || MemWrite) begin
        case(func3)
            3'd0: size = 2'd0; // LB / SB
            3'd1: size = 2'd1; // LH / SH
            3'd2: size = 2'd2; // LW / SW

            3'd4: begin
                if(MemRead) begin
                    size = 2'd0;       // LBU
                    unsignedLoad = 1;
                end
            end

            3'd5: begin
                if(MemRead) begin
                    size = 2'd1;       // LHU
                    unsignedLoad = 1;
                end
            end

            default: size = 2'd2;
        endcase
    end
end

endmodule
